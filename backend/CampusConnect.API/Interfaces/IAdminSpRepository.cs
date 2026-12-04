using CampusConnect.API.DTOs.Admin;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Student;

namespace CampusConnect.API.Interfaces;

public interface IAdminSpRepository
{
    Task<AdminDashboardStatsDto> GetDashboardStatsAsync(CancellationToken cancellationToken = default);
    Task<PagedResult<AdminStudentDto>> GetStudentsAsync(AdminStudentFilterDto filter, CancellationToken cancellationToken = default);
    Task ToggleUserActiveAsync(ulong targetUserId, bool isActive, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<AcademicRecordDto>> GetStudentAcademicRecordsAsync(ulong studentId, CancellationToken cancellationToken = default);
    Task<AcademicRecordDto> VerifyAcademicRecordAsync(ulong academicRecordId, bool isVerified, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<AdminRecruiterDto>> GetRecruitersAsync(AdminRecruiterFilterDto filter, CancellationToken cancellationToken = default);
    Task<AdminRecruiterDto> UpdateRecruiterApprovalAsync(ulong recruiterId, UpdateRecruiterApprovalRequest request, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<AdminCompanyDto>> GetCompaniesAsync(AdminCompanyFilterDto filter, CancellationToken cancellationToken = default);
    Task<AdminCompanyDto> UpdateCompanyVerificationAsync(ulong companyId, UpdateCompanyVerificationRequest request, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<AdminDepartmentDto>> GetDepartmentsAsync(CancellationToken cancellationToken = default);
    Task<AdminDepartmentDto> SaveDepartmentAsync(ulong? id, SaveDepartmentRequest request, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<AdminCourseDto>> GetCoursesAsync(CancellationToken cancellationToken = default);
    Task<AdminCourseDto> SaveCourseAsync(ulong? id, SaveCourseRequest request, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<AdminSkillDto>> GetSkillsAsync(CancellationToken cancellationToken = default);
    Task<AdminSkillDto> SaveSkillAsync(ulong? id, SaveSkillRequest request, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
}
