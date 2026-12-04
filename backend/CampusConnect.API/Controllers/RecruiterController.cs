using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.DTOs.Recruiter;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[Authorize(Policy = Policies.RecruiterOnly)]
public sealed class RecruiterController(
    IRecruiterService recruiterService,
    IPipelineService pipelineService) : BaseApiController
{
    [HttpGet("dashboard")]
    public async Task<ActionResult<ApiResponse<RecruiterDashboardStatsDto>>> GetDashboard(
        CancellationToken cancellationToken)
    {
        var stats = await recruiterService.GetDashboardStatsAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(stats, "Recruiter dashboard loaded.");
    }

    [HttpGet("company")]
    public async Task<ActionResult<ApiResponse<RecruiterCompanyProfileDto>>> GetCompanyProfile(
        CancellationToken cancellationToken)
    {
        var profile = await recruiterService.GetCompanyProfileAsync(RequireCurrentUserId(), cancellationToken);
        return OkResponse(profile, "Company profile loaded.");
    }

    [HttpPut("company")]
    public async Task<ActionResult<ApiResponse<RecruiterCompanyProfileDto>>> UpdateCompanyProfile(
        [FromBody] UpdateRecruiterCompanyProfileRequest request,
        CancellationToken cancellationToken)
    {
        var updated = await recruiterService.UpdateCompanyProfileAsync(
            RequireCurrentUserId(), request, ClientIp, cancellationToken);
        return OkResponse(updated, "Company profile updated.");
    }

    [HttpGet("jobs")]
    public async Task<ActionResult<ApiResponse<PagedResult<JobSummaryDto>>>> GetJobs(
        [FromQuery] RecruiterJobFilterDto filter,
        CancellationToken cancellationToken)
    {
        var result = await pipelineService.GetRecruiterJobsAsync(RequireCurrentUserId(), filter, cancellationToken);
        return OkResponse(result, "Recruiter jobs loaded.");
    }

    [HttpPost("jobs")]
    public async Task<ActionResult<ApiResponse<JobSummaryDto>>> CreateJob(
        [FromBody] SaveJobRequest request,
        CancellationToken cancellationToken)
    {
        var created = await pipelineService.SaveJobAsync(
            RequireCurrentUserId(), null, request, ClientIp, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<JobSummaryDto>.Ok(created, "Job posting saved."));
    }

    [HttpPut("jobs/{jobId:long}")]
    public async Task<ActionResult<ApiResponse<JobSummaryDto>>> UpdateJob(
        ulong jobId,
        [FromBody] SaveJobRequest request,
        CancellationToken cancellationToken)
    {
        var updated = await pipelineService.SaveJobAsync(
            RequireCurrentUserId(), jobId, request, ClientIp, cancellationToken);
        return OkResponse(updated, "Job posting updated.");
    }

    [HttpPatch("jobs/{jobId:long}/close")]
    public async Task<ActionResult<ApiResponse<object>>> CloseJob(
        ulong jobId,
        CancellationToken cancellationToken)
    {
        await pipelineService.CloseJobAsync(RequireCurrentUserId(), jobId, ClientIp, cancellationToken);
        return OkResponse<object>(new { jobId, closed = true }, "Job posting closed.");
    }

    [HttpGet("applications")]
    public async Task<ActionResult<ApiResponse<PagedResult<ApplicationDto>>>> GetApplications(
        [FromQuery] ApplicationFilterDto filter,
        CancellationToken cancellationToken)
    {
        var result = await pipelineService.GetRecruiterApplicationsAsync(RequireCurrentUserId(), filter, cancellationToken);
        return OkResponse(result, "Applications loaded.");
    }

    [HttpPut("applications/{applicationId:long}/status")]
    public async Task<ActionResult<ApiResponse<ApplicationDto>>> UpdateApplicationStatus(
        ulong applicationId,
        [FromBody] UpdateApplicationStatusRequest request,
        CancellationToken cancellationToken)
    {
        var updated = await pipelineService.UpdateApplicationStatusAsync(
            RequireCurrentUserId(), applicationId, request, ClientIp, cancellationToken);
        return OkResponse(updated, $"Application status updated to {updated.CurrentStatus}.");
    }

    [HttpGet("resumes/{resumeId:long}/download")]
    public async Task<IActionResult> DownloadApplicantResume(
        ulong resumeId,
        CancellationToken cancellationToken)
    {
        var (stream, fileName, contentType) = await pipelineService.OpenRecruiterAuthorizedResumeAsync(
            RequireCurrentUserId(), resumeId, cancellationToken);
        return File(stream, contentType, fileName);
    }

    private ulong RequireCurrentUserId() =>
        CurrentUserId ?? throw new UnauthorizedAccessException("Authenticated user identity is missing.");

    private string? ClientIp => HttpContext.Connection.RemoteIpAddress?.ToString();
}
