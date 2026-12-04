using System.Text.RegularExpressions;
using CampusConnect.API.DTOs.Student;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;
using Microsoft.Extensions.Options;

namespace CampusConnect.API.Services;

public sealed partial class StudentService(
    IStudentSpRepository studentRepository,
    IOptions<FileStorageSettings> storageOptions,
    IHostEnvironment environment,
    IAppLogger appLogger) : IStudentService
{
    private static readonly byte[] PdfMagicHeader = "%PDF-"u8.ToArray();
    private static readonly byte[] PngMagicHeader = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    private readonly FileStorageSettings _storage = storageOptions.Value;

    [GeneratedRegex("^[a-f0-9]{32}\\.(jpg|jpeg|png|webp)$", RegexOptions.IgnoreCase | RegexOptions.Compiled)]
    private static partial Regex SafePhotoFileNameRegex();

    public Task<StudentDashboardStatsDto> GetDashboardStatsAsync(ulong userId, CancellationToken cancellationToken = default) =>
        studentRepository.GetDashboardStatsAsync(userId, cancellationToken);

    public Task<StudentProfileDto> GetProfileAsync(ulong userId, CancellationToken cancellationToken = default) =>
        studentRepository.GetProfileAsync(userId, cancellationToken);

    public Task<StudentProfileDto> UpdateProfileAsync(
        ulong userId,
        UpdateStudentProfileRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        studentRepository.UpdateProfileAsync(userId, request, ipAddress, cancellationToken);

    public async Task<StudentProfileDto> UploadProfilePhotoAsync(
        ulong userId,
        IFormFile file,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        if (file is null || file.Length <= 0)
        {
            throw new DomainBusinessException("Please select a valid image file.");
        }

        if (file.Length > _storage.MaxPhotoSizeBytes)
        {
            throw new DomainBusinessException(
                $"Profile photo exceeds the maximum size limit of {_storage.MaxPhotoSizeBytes / (1024 * 1024)} MB.");
        }

        var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
        if (!_storage.AllowedPhotoExtensions.Contains(ext, StringComparer.OrdinalIgnoreCase))
        {
            throw new DomainBusinessException("Only .jpg, .jpeg, .png, and .webp profile photos are allowed.");
        }

        await using var uploadStream = file.OpenReadStream();
        if (!await HasValidImageSignatureAsync(uploadStream, ext, cancellationToken))
        {
            throw new DomainBusinessException("Invalid image file content. Upload a genuine JPG, PNG, or WEBP image.");
        }

        uploadStream.Position = 0;

        var photoRoot = ResolvePhotoRootDirectory();
        Directory.CreateDirectory(photoRoot);

        var storedFileName = $"{Guid.NewGuid():N}{ext}";
        var fullPath = Path.Combine(photoRoot, storedFileName);
        var relativePhotoUrl = $"/api/v1/students/photos/{storedFileName}";

        await using (var target = new FileStream(fullPath, FileMode.CreateNew, FileAccess.Write, FileShare.None))
        {
            await uploadStream.CopyToAsync(target, cancellationToken);
        }

        try
        {
            var (previousPhotoUrl, updatedProfile) = await studentRepository.UpdateProfilePhotoAsync(
                userId, relativePhotoUrl, ipAddress, cancellationToken);

            DeleteOldPhotoFile(photoRoot, previousPhotoUrl);
            appLogger.LogInfo("StudentService", $"Profile photo updated (UserId={userId}).");
            return updatedProfile;
        }
        catch
        {
            if (File.Exists(fullPath)) File.Delete(fullPath);
            throw;
        }
    }

    public async Task<StudentProfileDto> RemoveProfilePhotoAsync(
        ulong userId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var photoRoot = ResolvePhotoRootDirectory();
        var (previousPhotoUrl, updatedProfile) = await studentRepository.UpdateProfilePhotoAsync(
            userId, null, ipAddress, cancellationToken);

        DeleteOldPhotoFile(photoRoot, previousPhotoUrl);
        appLogger.LogInfo("StudentService", $"Profile photo removed (UserId={userId}).");
        return updatedProfile;
    }

    public Task<(Stream FileStream, string ContentType)> OpenProfilePhotoStreamAsync(
        string fileName,
        CancellationToken cancellationToken = default)
    {
        var safeName = Path.GetFileName(fileName);
        if (string.IsNullOrWhiteSpace(safeName) || !SafePhotoFileNameRegex().IsMatch(safeName))
        {
            throw new KeyNotFoundException("Profile photo not found.");
        }

        var photoRoot = ResolvePhotoRootDirectory();
        var fullPath = Path.GetFullPath(Path.Combine(photoRoot, safeName));
        var normalizedRoot = Path.GetFullPath(photoRoot);

        if (!fullPath.StartsWith(normalizedRoot, StringComparison.OrdinalIgnoreCase) || !File.Exists(fullPath))
        {
            throw new KeyNotFoundException("Profile photo not found.");
        }

        var contentType = Path.GetExtension(safeName).ToLowerInvariant() switch
        {
            ".png" => "image/png",
            ".webp" => "image/webp",
            _ => "image/jpeg"
        };

        Stream stream = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.Read);
        return Task.FromResult((stream, contentType));
    }

    private string ResolvePhotoRootDirectory() =>
        Path.IsPathRooted(_storage.PhotoRootPath)
            ? _storage.PhotoRootPath
            : Path.Combine(environment.ContentRootPath, _storage.PhotoRootPath);

    private static void DeleteOldPhotoFile(string photoRoot, string? previousPhotoUrl)
    {
        if (string.IsNullOrWhiteSpace(previousPhotoUrl)) return;

        var oldFileName = Path.GetFileName(previousPhotoUrl);
        if (!SafePhotoFileNameRegex().IsMatch(oldFileName)) return;

        var oldPath = Path.Combine(photoRoot, oldFileName);
        if (File.Exists(oldPath))
        {
            File.Delete(oldPath);
        }
    }

    private static async Task<bool> HasValidImageSignatureAsync(
        Stream stream,
        string ext,
        CancellationToken cancellationToken)
    {
        var header = new byte[12];
        var bytesRead = await stream.ReadAsync(header.AsMemory(0, header.Length), cancellationToken);

        return ext switch
        {
            ".jpg" or ".jpeg" => bytesRead >= 3 && header[0] == 0xFF && header[1] == 0xD8 && header[2] == 0xFF,
            ".png" => bytesRead >= PngMagicHeader.Length && header.AsSpan(0, PngMagicHeader.Length).SequenceEqual(PngMagicHeader),
            ".webp" => bytesRead >= 12
                && header[0] == 'R' && header[1] == 'I' && header[2] == 'F' && header[3] == 'F'
                && header[8] == 'W' && header[9] == 'E' && header[10] == 'B' && header[11] == 'P',
            _ => false
        };
    }

    public Task<IReadOnlyList<AcademicRecordDto>> GetAcademicRecordsAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        studentRepository.GetAcademicRecordsAsync(userId, cancellationToken);

    public Task<AcademicRecordDto> SaveAcademicRecordAsync(
        ulong userId,
        SaveAcademicRecordRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        studentRepository.SaveAcademicRecordAsync(userId, request, ipAddress, cancellationToken);

    public Task<StudentSkillsBundleDto> GetSkillsAsync(ulong userId, CancellationToken cancellationToken = default) =>
        studentRepository.GetSkillsAsync(userId, cancellationToken);

    public Task<StudentSkillDto> AddSkillAsync(
        ulong userId,
        AddStudentSkillRequest request,
        CancellationToken cancellationToken = default) =>
        studentRepository.AddSkillAsync(userId, request, cancellationToken);

    public Task RemoveSkillAsync(ulong userId, ulong skillId, CancellationToken cancellationToken = default) =>
        studentRepository.RemoveSkillAsync(userId, skillId, cancellationToken);

    public Task<IReadOnlyList<ResumeDto>> GetResumesAsync(ulong userId, CancellationToken cancellationToken = default) =>
        studentRepository.GetResumesAsync(userId, cancellationToken);

    public async Task<ResumeDto> UploadResumeAsync(
        ulong userId,
        string title,
        IFormFile file,
        bool isDefault,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(title))
        {
            throw new DomainBusinessException("Resume title is required.");
        }

        if (file is null || file.Length <= 0)
        {
            throw new DomainBusinessException("Please select a valid PDF file.");
        }

        if (file.Length > _storage.MaxResumeSizeBytes)
        {
            throw new DomainBusinessException($"Resume file exceeds the maximum size limit of {_storage.MaxResumeSizeBytes / (1024 * 1024)} MB.");
        }

        var ext = Path.GetExtension(file.FileName);
        if (!_storage.AllowedExtensions.Contains(ext, StringComparer.OrdinalIgnoreCase))
        {
            throw new DomainBusinessException("Only .pdf resume files are allowed.");
        }

        await using var uploadStream = file.OpenReadStream();
        var header = new byte[PdfMagicHeader.Length];
        var bytesRead = await uploadStream.ReadAsync(header.AsMemory(0, PdfMagicHeader.Length), cancellationToken);
        if (bytesRead < PdfMagicHeader.Length || !header.SequenceEqual(PdfMagicHeader))
        {
            throw new DomainBusinessException("Invalid PDF file content. Upload a genuine PDF document.");
        }

        uploadStream.Position = 0;

        var rootDir = Path.IsPathRooted(_storage.ResumeRootPath)
            ? _storage.ResumeRootPath
            : Path.Combine(environment.ContentRootPath, _storage.ResumeRootPath);
        Directory.CreateDirectory(rootDir);

        var storedFileName = $"{Guid.NewGuid():N}.pdf";
        var fullPath = Path.Combine(rootDir, storedFileName);

        await using (var target = new FileStream(fullPath, FileMode.CreateNew, FileAccess.Write, FileShare.None))
        {
            await uploadStream.CopyToAsync(target, cancellationToken);
        }

        try
        {
            var safeOriginalName = Path.GetFileName(file.FileName);
            var resume = await studentRepository.AddResumeAsync(
                userId,
                title.Trim(),
                safeOriginalName,
                storedFileName,
                fullPath,
                "application/pdf",
                file.Length,
                isDefault,
                ipAddress,
                cancellationToken);

            appLogger.LogInfo("StudentService", $"Resume uploaded (UserId={userId}, ResumeId={resume.Id}).");
            return resume;
        }
        catch
        {
            if (File.Exists(fullPath)) File.Delete(fullPath);
            throw;
        }
    }

    public Task SetDefaultResumeAsync(ulong userId, ulong resumeId, CancellationToken cancellationToken = default) =>
        studentRepository.SetDefaultResumeAsync(userId, resumeId, cancellationToken);

    public async Task DeleteResumeAsync(
        ulong userId,
        ulong resumeId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var deletedPath = await studentRepository.DeleteResumeAsync(userId, resumeId, ipAddress, cancellationToken);
        if (!string.IsNullOrWhiteSpace(deletedPath) && File.Exists(deletedPath))
        {
            File.Delete(deletedPath);
        }
        appLogger.LogInfo("StudentService", $"Resume deleted (UserId={userId}, ResumeId={resumeId}).");
    }

    public async Task<(Stream FileStream, string FileName, string ContentType)> OpenOwnedResumeStreamAsync(
        ulong userId,
        ulong resumeId,
        CancellationToken cancellationToken = default)
    {
        var resume = await studentRepository.GetResumeForDownloadAsync(resumeId, cancellationToken)
            ?? throw new KeyNotFoundException("Resume not found.");

        if (resume.OwnerUserId != userId)
        {
            throw new ForbiddenAccessException(CommonErrors.ForbiddenAccess);
        }

        if (!File.Exists(resume.StoragePath))
        {
            throw new KeyNotFoundException("Resume file is missing from private storage.");
        }

        Stream stream = new FileStream(resume.StoragePath, FileMode.Open, FileAccess.Read, FileShare.Read);
        return (stream, resume.OriginalFileName, resume.ContentType);
    }
}
