using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.DTOs.Student;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[Authorize(Policy = Policies.StudentOnly)]
public sealed class StudentsController(
    IStudentService studentService,
    IPipelineService pipelineService) : BaseApiController
{
    [HttpGet("dashboard")]
    public async Task<ActionResult<ApiResponse<StudentDashboardStatsDto>>> GetDashboard(
        CancellationToken cancellationToken)
    {
        var stats = await studentService.GetDashboardStatsAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(stats, "Student dashboard loaded.");
    }

    [HttpGet("profile")]
    public async Task<ActionResult<ApiResponse<StudentProfileDto>>> GetProfile(
        CancellationToken cancellationToken)
    {
        var profile = await studentService.GetProfileAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(profile, "Student profile loaded.");
    }

    [HttpPut("profile")]
    public async Task<ActionResult<ApiResponse<StudentProfileDto>>> UpdateProfile(
        [FromBody] UpdateStudentProfileRequest request,
        CancellationToken cancellationToken)
    {
        var updated = await studentService.UpdateProfileAsync(
            RequireCurrentUserId(), request, ClientIp, cancellationToken);
        return OkResponse(updated, "Student profile updated.");
    }

    [HttpPost("profile/photo")]
    [RequestSizeLimit(3 * 1024 * 1024)]
    public async Task<ActionResult<ApiResponse<StudentProfileDto>>> UploadProfilePhoto(
        IFormFile file,
        CancellationToken cancellationToken)
    {
        var updated = await studentService.UploadProfilePhotoAsync(
            RequireCurrentUserId(), file, ClientIp, cancellationToken);
        return OkResponse(updated, "Profile photo updated.");
    }

    [HttpDelete("profile/photo")]
    public async Task<ActionResult<ApiResponse<StudentProfileDto>>> RemoveProfilePhoto(
        CancellationToken cancellationToken)
    {
        var updated = await studentService.RemoveProfilePhotoAsync(
            RequireCurrentUserId(), ClientIp, cancellationToken);
        return OkResponse(updated, "Profile photo removed.");
    }

    [AllowAnonymous]
    [HttpGet("photos/{fileName}")]
    [ResponseCache(Duration = 86400, Location = ResponseCacheLocation.Any)]
    public async Task<IActionResult> GetProfilePhoto(
        string fileName,
        CancellationToken cancellationToken)
    {
        var (stream, contentType) = await studentService.OpenProfilePhotoStreamAsync(fileName, cancellationToken);
        return File(stream, contentType);
    }

    [HttpGet("academic-records")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<AcademicRecordDto>>>> GetAcademicRecords(
        CancellationToken cancellationToken)
    {
        var records = await studentService.GetAcademicRecordsAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(records, "Academic records loaded.");
    }

    [HttpPost("academic-records")]
    public async Task<ActionResult<ApiResponse<AcademicRecordDto>>> SaveAcademicRecord(
        [FromBody] SaveAcademicRecordRequest request,
        CancellationToken cancellationToken)
    {
        var saved = await studentService.SaveAcademicRecordAsync(
            RequireCurrentUserId(), request, ClientIp, cancellationToken);
        return OkResponse(saved, "Academic record saved.");
    }

    [HttpGet("skills")]
    public async Task<ActionResult<ApiResponse<StudentSkillsBundleDto>>> GetSkills(
        CancellationToken cancellationToken)
    {
        var bundle = await studentService.GetSkillsAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(bundle, "Skills loaded.");
    }

    [HttpPost("skills")]
    public async Task<ActionResult<ApiResponse<StudentSkillDto>>> AddSkill(
        [FromBody] AddStudentSkillRequest request,
        CancellationToken cancellationToken)
    {
        var added = await studentService.AddSkillAsync(RequireCurrentUserId(), request, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<StudentSkillDto>.Ok(added, "Skill added."));
    }

    [HttpDelete("skills/{skillId:long}")]
    public async Task<ActionResult<ApiResponse<object>>> RemoveSkill(
        ulong skillId,
        CancellationToken cancellationToken)
    {
        await studentService.RemoveSkillAsync(RequireCurrentUserId(), skillId, cancellationToken);
        return OkResponse<object>(new { skillId }, "Skill removed.");
    }

    [HttpGet("resumes")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<ResumeDto>>>> GetResumes(
        CancellationToken cancellationToken)
    {
        var resumes = await studentService.GetResumesAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(resumes, "Resumes loaded.");
    }

    [HttpPost("resumes")]
    [RequestSizeLimit(6 * 1024 * 1024)]
    public async Task<ActionResult<ApiResponse<ResumeDto>>> UploadResume(
        [FromForm] string title,
        [FromForm] bool isDefault,
        IFormFile file,
        CancellationToken cancellationToken)
    {
        var uploaded = await studentService.UploadResumeAsync(
            RequireCurrentUserId(), title, file, isDefault, ClientIp, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<ResumeDto>.Ok(uploaded, "Resume uploaded."));
    }

    [HttpPatch("resumes/{resumeId:long}/default")]
    public async Task<ActionResult<ApiResponse<object>>> SetDefaultResume(
        ulong resumeId,
        CancellationToken cancellationToken)
    {
        await studentService.SetDefaultResumeAsync(RequireCurrentUserId(), resumeId, cancellationToken);
        return OkResponse<object>(new { resumeId }, "Default resume updated.");
    }

    [HttpDelete("resumes/{resumeId:long}")]
    public async Task<ActionResult<ApiResponse<object>>> DeleteResume(
        ulong resumeId,
        CancellationToken cancellationToken)
    {
        await studentService.DeleteResumeAsync(RequireCurrentUserId(), resumeId, ClientIp, cancellationToken);
        return OkResponse<object>(new { resumeId }, "Resume deleted.");
    }

    [HttpGet("resumes/{resumeId:long}/download")]
    public async Task<IActionResult> DownloadResume(
        ulong resumeId,
        CancellationToken cancellationToken)
    {
        var (stream, fileName, contentType) = await studentService.OpenOwnedResumeStreamAsync(
            RequireCurrentUserId(), resumeId, cancellationToken);
        return File(stream, contentType, fileName);
    }

    [HttpGet("placements")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<PlacementRecordDto>>>> GetPlacements(
        CancellationToken cancellationToken)
    {
        var list = await pipelineService.GetStudentPlacementsAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(list, "Placement history loaded.");
    }

    private ulong RequireCurrentUserId() =>
        CurrentUserId ?? throw new UnauthorizedAccessException("Authenticated user identity is missing.");

    private string? ClientIp => HttpContext.Connection.RemoteIpAddress?.ToString();
}
