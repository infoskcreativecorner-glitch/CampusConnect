using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Admin;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Insights;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.DTOs.Student;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[Authorize(Policy = Policies.AdminOnly)]
public sealed class AdminController(
    IAdminService adminService,
    IPipelineService pipelineService,
    IInsightsService insightsService,
    IReportExportService reportExportService) : BaseApiController
{
    [HttpGet("dashboard")]
    public async Task<ActionResult<ApiResponse<AdminDashboardStatsDto>>> GetDashboard(
        CancellationToken cancellationToken)
    {
        var stats = await adminService.GetDashboardStatsAsync(cancellationToken);
        return OkResponse(stats, "Admin dashboard metrics loaded.");
    }

    [HttpGet("students")]
    public async Task<ActionResult<ApiResponse<PagedResult<AdminStudentDto>>>> GetStudents(
        [FromQuery] AdminStudentFilterDto filter,
        CancellationToken cancellationToken)
    {
        var result = await adminService.GetStudentsAsync(filter, cancellationToken);
        return OkResponse(result, "Students loaded.");
    }

    [HttpPatch("users/{userId:long}/active")]
    public async Task<ActionResult<ApiResponse<object>>> ToggleUserActive(
        ulong userId,
        [FromBody] ToggleUserActiveRequest request,
        CancellationToken cancellationToken)
    {
        var actorId = RequireCurrentUserId();
        await adminService.ToggleUserActiveAsync(userId, request.IsActive, actorId, ClientIp, cancellationToken);
        return OkResponse<object>(new { userId, request.IsActive }, "User status updated.");
    }

    [HttpGet("students/{studentId:long}/academic-records")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<AcademicRecordDto>>>> GetStudentAcademicRecords(
        ulong studentId,
        CancellationToken cancellationToken)
    {
        var records = await adminService.GetStudentAcademicRecordsAsync(studentId, cancellationToken);
        return OkResponse(records, "Student academic records loaded.");
    }

    [HttpPatch("academic-records/{recordId:long}/verify")]
    public async Task<ActionResult<ApiResponse<AcademicRecordDto>>> VerifyAcademicRecord(
        ulong recordId,
        [FromBody] VerifyAcademicRecordRequest request,
        CancellationToken cancellationToken)
    {
        var updated = await adminService.VerifyAcademicRecordAsync(
            recordId, request.IsVerified, RequireCurrentUserId(), ClientIp, cancellationToken);
        return OkResponse(updated, "Academic verification updated.");
    }

    [HttpGet("recruiters")]
    public async Task<ActionResult<ApiResponse<PagedResult<AdminRecruiterDto>>>> GetRecruiters(
        [FromQuery] AdminRecruiterFilterDto filter,
        CancellationToken cancellationToken)
    {
        var result = await adminService.GetRecruitersAsync(filter, cancellationToken);
        return OkResponse(result, "Recruiters loaded.");
    }

    [HttpPut("recruiters/{recruiterId:long}/approval")]
    public async Task<ActionResult<ApiResponse<AdminRecruiterDto>>> UpdateRecruiterApproval(
        ulong recruiterId,
        [FromBody] UpdateRecruiterApprovalRequest request,
        CancellationToken cancellationToken)
    {
        var actorId = RequireCurrentUserId();
        var updated = await adminService.UpdateRecruiterApprovalAsync(
            recruiterId, request, actorId, ClientIp, cancellationToken);
        return OkResponse(updated, $"Recruiter {request.ApprovalStatus.ToLowerInvariant()} successfully.");
    }

    [HttpGet("companies")]
    public async Task<ActionResult<ApiResponse<PagedResult<AdminCompanyDto>>>> GetCompanies(
        [FromQuery] AdminCompanyFilterDto filter,
        CancellationToken cancellationToken)
    {
        var result = await adminService.GetCompaniesAsync(filter, cancellationToken);
        return OkResponse(result, "Companies loaded.");
    }

    [HttpPut("companies/{companyId:long}/verify")]
    public async Task<ActionResult<ApiResponse<AdminCompanyDto>>> UpdateCompanyVerification(
        ulong companyId,
        [FromBody] UpdateCompanyVerificationRequest request,
        CancellationToken cancellationToken)
    {
        var actorId = RequireCurrentUserId();
        var updated = await adminService.UpdateCompanyVerificationAsync(
            companyId, request, actorId, ClientIp, cancellationToken);
        return OkResponse(updated, $"Company marked as {request.VerificationStatus.ToLowerInvariant()}.");
    }

    [HttpGet("departments")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<AdminDepartmentDto>>>> GetDepartments(
        CancellationToken cancellationToken)
    {
        var list = await adminService.GetDepartmentsAsync(cancellationToken);
        return OkResponse(list, "Departments loaded.");
    }

    [HttpPost("departments")]
    public async Task<ActionResult<ApiResponse<AdminDepartmentDto>>> CreateDepartment(
        [FromBody] SaveDepartmentRequest request,
        CancellationToken cancellationToken)
    {
        var saved = await adminService.SaveDepartmentAsync(null, request, RequireCurrentUserId(), ClientIp, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<AdminDepartmentDto>.Ok(saved, "Department created."));
    }

    [HttpPut("departments/{id:long}")]
    public async Task<ActionResult<ApiResponse<AdminDepartmentDto>>> UpdateDepartment(
        ulong id,
        [FromBody] SaveDepartmentRequest request,
        CancellationToken cancellationToken)
    {
        var saved = await adminService.SaveDepartmentAsync(id, request, RequireCurrentUserId(), ClientIp, cancellationToken);
        return OkResponse(saved, "Department updated.");
    }

    [HttpGet("courses")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<AdminCourseDto>>>> GetCourses(
        CancellationToken cancellationToken)
    {
        var list = await adminService.GetCoursesAsync(cancellationToken);
        return OkResponse(list, "Courses loaded.");
    }

    [HttpPost("courses")]
    public async Task<ActionResult<ApiResponse<AdminCourseDto>>> CreateCourse(
        [FromBody] SaveCourseRequest request,
        CancellationToken cancellationToken)
    {
        var saved = await adminService.SaveCourseAsync(null, request, RequireCurrentUserId(), ClientIp, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<AdminCourseDto>.Ok(saved, "Course created."));
    }

    [HttpPut("courses/{id:long}")]
    public async Task<ActionResult<ApiResponse<AdminCourseDto>>> UpdateCourse(
        ulong id,
        [FromBody] SaveCourseRequest request,
        CancellationToken cancellationToken)
    {
        var saved = await adminService.SaveCourseAsync(id, request, RequireCurrentUserId(), ClientIp, cancellationToken);
        return OkResponse(saved, "Course updated.");
    }

    [HttpGet("skills")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<AdminSkillDto>>>> GetSkills(
        CancellationToken cancellationToken)
    {
        var list = await adminService.GetSkillsAsync(cancellationToken);
        return OkResponse(list, "Skills loaded.");
    }

    [HttpPost("skills")]
    public async Task<ActionResult<ApiResponse<AdminSkillDto>>> CreateSkill(
        [FromBody] SaveSkillRequest request,
        CancellationToken cancellationToken)
    {
        var saved = await adminService.SaveSkillAsync(null, request, RequireCurrentUserId(), ClientIp, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<AdminSkillDto>.Ok(saved, "Skill created."));
    }

    [HttpPut("skills/{id:long}")]
    public async Task<ActionResult<ApiResponse<AdminSkillDto>>> UpdateSkill(
        ulong id,
        [FromBody] SaveSkillRequest request,
        CancellationToken cancellationToken)
    {
        var saved = await adminService.SaveSkillAsync(id, request, RequireCurrentUserId(), ClientIp, cancellationToken);
        return OkResponse(saved, "Skill updated.");
    }

    [HttpGet("jobs")]
    public async Task<ActionResult<ApiResponse<PagedResult<JobSummaryDto>>>> GetJobs(
        [FromQuery] AdminJobFilterDto filter,
        CancellationToken cancellationToken)
    {
        var list = await pipelineService.GetAdminJobsAsync(filter, cancellationToken);
        return OkResponse(list, "Job postings loaded.");
    }

    [HttpPut("jobs/{jobId:long}/moderate")]
    public async Task<ActionResult<ApiResponse<JobSummaryDto>>> ModerateJob(
        ulong jobId,
        [FromBody] ModerateJobRequest request,
        CancellationToken cancellationToken)
    {
        var updated = await pipelineService.ModerateJobAsync(
            jobId, request, RequireCurrentUserId(), ClientIp, cancellationToken);
        return OkResponse(updated, $"Job status updated to {updated.Status}.");
    }

    [HttpGet("applications")]
    public async Task<ActionResult<ApiResponse<PagedResult<ApplicationDto>>>> GetApplications(
        [FromQuery] ApplicationFilterDto filter,
        CancellationToken cancellationToken)
    {
        var list = await pipelineService.GetAdminApplicationsAsync(filter, cancellationToken);
        return OkResponse(list, "Applications loaded.");
    }

    [HttpGet("interviews")]
    public async Task<ActionResult<ApiResponse<PagedResult<InterviewDto>>>> GetInterviews(
        [FromQuery] string? status,
        [FromQuery] PaginationParams pagination,
        CancellationToken cancellationToken)
    {
        var list = await pipelineService.GetAdminInterviewsAsync(status, pagination, cancellationToken);
        return OkResponse(list, "Interviews loaded.");
    }

    [HttpGet("placements")]
    public async Task<ActionResult<ApiResponse<PagedResult<PlacementRecordDto>>>> GetPlacements(
        [FromQuery] PaginationParams pagination,
        CancellationToken cancellationToken)
    {
        var list = await pipelineService.GetAdminPlacementsAsync(pagination, cancellationToken);
        return OkResponse(list, "Placement records loaded.");
    }

    [HttpGet("reports/placements")]
    public async Task<ActionResult<ApiResponse<PlacementAnalyticsDto>>> GetPlacementAnalytics(
        CancellationToken cancellationToken)
    {
        var analytics = await insightsService.GetPlacementAnalyticsAsync(cancellationToken);
        return OkResponse(analytics, "Placement analytics loaded.");
    }

    [HttpGet("reports/export")]
    public async Task<IActionResult> ExportPlacementsReport(
        [FromQuery] string format = "excel",
        CancellationToken cancellationToken = default)
    {
        var (content, contentType, fileName) = await reportExportService.ExportPlacementsAsync(format, cancellationToken);
        return File(content, contentType, fileName);
    }

    [HttpGet("settings")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<SystemSettingDto>>>> GetSettings(
        CancellationToken cancellationToken)
    {
        var list = await insightsService.GetSystemSettingsAsync(cancellationToken);
        return OkResponse(list, "System settings loaded.");
    }

    [HttpPut("settings/{settingKey}")]
    public async Task<ActionResult<ApiResponse<SystemSettingDto>>> UpdateSetting(
        string settingKey,
        [FromBody] UpdateSystemSettingRequest request,
        CancellationToken cancellationToken)
    {
        var updated = await insightsService.UpdateSystemSettingAsync(
            settingKey, request.SettingValue, RequireCurrentUserId(), ClientIp, cancellationToken);
        return OkResponse(updated, "System setting updated.");
    }

    private ulong RequireCurrentUserId() =>
        CurrentUserId ?? throw new UnauthorizedAccessException("Authenticated user identity is missing.");

    private string? ClientIp => HttpContext.Connection.RemoteIpAddress?.ToString();
}
