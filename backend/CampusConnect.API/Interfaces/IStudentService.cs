using CampusConnect.API.DTOs.Student;

namespace CampusConnect.API.Interfaces;

public interface IStudentService
{
    Task<StudentDashboardStatsDto> GetDashboardStatsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<StudentProfileDto> GetProfileAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<StudentProfileDto> UpdateProfileAsync(ulong userId, UpdateStudentProfileRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<StudentProfileDto> UploadProfilePhotoAsync(ulong userId, IFormFile file, string? ipAddress, CancellationToken cancellationToken = default);
    Task<StudentProfileDto> RemoveProfilePhotoAsync(ulong userId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<(Stream FileStream, string ContentType)> OpenProfilePhotoStreamAsync(string fileName, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<AcademicRecordDto>> GetAcademicRecordsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<AcademicRecordDto> SaveAcademicRecordAsync(ulong userId, SaveAcademicRecordRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<StudentSkillsBundleDto> GetSkillsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<StudentSkillDto> AddSkillAsync(ulong userId, AddStudentSkillRequest request, CancellationToken cancellationToken = default);
    Task RemoveSkillAsync(ulong userId, ulong skillId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ResumeDto>> GetResumesAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<ResumeDto> UploadResumeAsync(ulong userId, string title, IFormFile file, bool isDefault, string? ipAddress, CancellationToken cancellationToken = default);
    Task SetDefaultResumeAsync(ulong userId, ulong resumeId, CancellationToken cancellationToken = default);
    Task DeleteResumeAsync(ulong userId, ulong resumeId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<(Stream FileStream, string FileName, string ContentType)> OpenOwnedResumeStreamAsync(ulong userId, ulong resumeId, CancellationToken cancellationToken = default);
}
