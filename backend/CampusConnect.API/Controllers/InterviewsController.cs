using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[Authorize]
public sealed class InterviewsController(IPipelineService pipelineService) : BaseApiController
{
    [Authorize(Policy = Policies.RecruiterOnly)]
    [HttpPost]
    public async Task<ActionResult<ApiResponse<InterviewDto>>> Schedule(
        [FromBody] ScheduleInterviewRequest request,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var created = await pipelineService.ScheduleInterviewAsync(
            userId, request, HttpContext.Connection.RemoteIpAddress?.ToString(), cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<InterviewDto>.Ok(created, "Interview scheduled."));
    }

    [Authorize(Policy = Policies.StudentOnly)]
    [HttpGet("my")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<InterviewDto>>>> GetMyInterviews(
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var list = await pipelineService.GetStudentInterviewsAsync(userId, cancellationToken);
        return OkResponse(list, "Interviews loaded.");
    }

    [Authorize(Policy = Policies.RecruiterOnly)]
    [HttpGet("recruiter")]
    public async Task<ActionResult<ApiResponse<IReadOnlyList<InterviewDto>>>> GetRecruiterInterviews(
        [FromQuery] ulong? jobId,
        [FromQuery] string? status,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var list = await pipelineService.GetRecruiterInterviewsAsync(userId, jobId, status, cancellationToken);
        return OkResponse(list, "Recruiter interviews loaded.");
    }

    [Authorize(Policy = Policies.RecruiterOnly)]
    [HttpPut("{id:long}")]
    public async Task<ActionResult<ApiResponse<InterviewDto>>> Update(
        ulong id,
        [FromBody] UpdateInterviewRequest request,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var updated = await pipelineService.UpdateInterviewAsync(
            userId, id, request, HttpContext.Connection.RemoteIpAddress?.ToString(), cancellationToken);
        return OkResponse(updated, "Interview updated.");
    }
}
