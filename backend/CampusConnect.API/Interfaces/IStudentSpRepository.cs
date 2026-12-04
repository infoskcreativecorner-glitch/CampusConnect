using CampusConnect.API.DTOs.Student;

namespace CampusConnect.API.Interfaces;

public interface IStudentSpRepository
{
    Task<StudentDashboardStatsDto> GetDashboardStatsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<StudentProfileDto> GetProfileAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<StudentProfileDto> UpdateProfileAsync(ulong userId, UpdateStudentProfileRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<(string? PreviousPhotoUrl, StudentProfileDto Profile)> UpdateProfilePhotoAsync(ulong userId, string? profilePhotoUrl, string? ipAddress, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<AcademicRecordDto>> GetAcademicRecordsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<AcademicRecordDto> SaveAcademicRecordAsync(ulong userId, SaveAcademicRecordRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<StudentSkillsBundleDto> GetSkillsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<StudentSkillDto> AddSkillAsync(ulong userId, AddStudentSkillRequest request, CancellationToken cancellationToken = default);
    Task RemoveSkillAsync(ulong userId, ulong skillId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ResumeDto>> GetResumesAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<ResumeDto> AddResumeAsync(ulong userId, string title, string originalFileName, string storedFileName, string storagePath, string contentType, long fileSizeBytes, bool isDefault, string? ipAddress, CancellationToken cancellationToken = default);
    Task SetDefaultResumeAsync(ulong userId, ulong resumeId, CancellationToken cancellationToken = default);
    Task<string> DeleteResumeAsync(ulong userId, ulong resumeId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<ResumeFileDownloadDto?> GetResumeForDownloadAsync(ulong resumeId, CancellationToken cancellationToken = default);
}
