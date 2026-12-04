using CampusConnect.API.DTOs.Admin;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Student;
using CampusConnect.API.Interfaces;

namespace CampusConnect.API.Services;

public sealed class AdminService(
    IAdminSpRepository adminRepository,
    IAppLogger appLogger) : IAdminService
{
    public Task<AdminDashboardStatsDto> GetDashboardStatsAsync(CancellationToken cancellationToken = default) =>
        adminRepository.GetDashboardStatsAsync(cancellationToken);

    public Task<PagedResult<AdminStudentDto>> GetStudentsAsync(
        AdminStudentFilterDto filter,
        CancellationToken cancellationToken = default) =>
        adminRepository.GetStudentsAsync(filter, cancellationToken);

    public async Task ToggleUserActiveAsync(
        ulong targetUserId,
        bool isActive,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        await adminRepository.ToggleUserActiveAsync(targetUserId, isActive, actorUserId, ipAddress, cancellationToken);
        appLogger.LogInfo("AdminService", $"UserId={targetUserId} IsActive set to {isActive} by Admin={actorUserId}.");
    }

    public Task<IReadOnlyList<AcademicRecordDto>> GetStudentAcademicRecordsAsync(
        ulong studentId,
        CancellationToken cancellationToken = default) =>
        adminRepository.GetStudentAcademicRecordsAsync(studentId, cancellationToken);

    public async Task<AcademicRecordDto> VerifyAcademicRecordAsync(
        ulong academicRecordId,
        bool isVerified,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await adminRepository.VerifyAcademicRecordAsync(
            academicRecordId, isVerified, actorUserId, ipAddress, cancellationToken);
        appLogger.LogInfo("AdminService", $"AcademicRecordId={academicRecordId} IsVerified={isVerified} by Admin={actorUserId}.");
        return updated;
    }

    public Task<PagedResult<AdminRecruiterDto>> GetRecruitersAsync(
        AdminRecruiterFilterDto filter,
        CancellationToken cancellationToken = default) =>
        adminRepository.GetRecruitersAsync(filter, cancellationToken);

    public async Task<AdminRecruiterDto> UpdateRecruiterApprovalAsync(
        ulong recruiterId,
        UpdateRecruiterApprovalRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await adminRepository.UpdateRecruiterApprovalAsync(
            recruiterId, request, actorUserId, ipAddress, cancellationToken);
        appLogger.LogInfo("AdminService", $"RecruiterId={recruiterId} set to {request.ApprovalStatus} by Admin={actorUserId}.");
        return updated;
    }

    public Task<PagedResult<AdminCompanyDto>> GetCompaniesAsync(
        AdminCompanyFilterDto filter,
        CancellationToken cancellationToken = default) =>
        adminRepository.GetCompaniesAsync(filter, cancellationToken);

    public async Task<AdminCompanyDto> UpdateCompanyVerificationAsync(
        ulong companyId,
        UpdateCompanyVerificationRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await adminRepository.UpdateCompanyVerificationAsync(
            companyId, request, actorUserId, ipAddress, cancellationToken);
        appLogger.LogInfo("AdminService", $"CompanyId={companyId} set to {request.VerificationStatus} by Admin={actorUserId}.");
        return updated;
    }

    public Task<IReadOnlyList<AdminDepartmentDto>> GetDepartmentsAsync(CancellationToken cancellationToken = default) =>
        adminRepository.GetDepartmentsAsync(cancellationToken);

    public Task<AdminDepartmentDto> SaveDepartmentAsync(
        ulong? id,
        SaveDepartmentRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        adminRepository.SaveDepartmentAsync(id, request, actorUserId, ipAddress, cancellationToken);

    public Task<IReadOnlyList<AdminCourseDto>> GetCoursesAsync(CancellationToken cancellationToken = default) =>
        adminRepository.GetCoursesAsync(cancellationToken);

    public Task<AdminCourseDto> SaveCourseAsync(
        ulong? id,
        SaveCourseRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        adminRepository.SaveCourseAsync(id, request, actorUserId, ipAddress, cancellationToken);

    public Task<IReadOnlyList<AdminSkillDto>> GetSkillsAsync(CancellationToken cancellationToken = default) =>
        adminRepository.GetSkillsAsync(cancellationToken);

    public Task<AdminSkillDto> SaveSkillAsync(
        ulong? id,
        SaveSkillRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        adminRepository.SaveSkillAsync(id, request, actorUserId, ipAddress, cancellationToken);
}
