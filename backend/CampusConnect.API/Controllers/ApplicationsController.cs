using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[Authorize]
public sealed class ApplicationsController(IPipelineService pipelineService) : BaseApiController
{
    [Authorize(Policy = Policies.StudentOnly)]
    [HttpPost]
    public async Task<ActionResult<ApiResponse<ApplicationDto>>> Apply(
        [FromBody] ApplyJobRequest request,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var created = await pipelineService.ApplyForJobAsync(
            userId, request, HttpContext.Connection.RemoteIpAddress?.ToString(), cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<ApplicationDto>.Ok(created, "Application submitted."));
    }

    [Authorize(Policy = Policies.StudentOnly)]
    [HttpGet("my")]
    public async Task<ActionResult<ApiResponse<PagedResult<ApplicationDto>>>> GetMyApplications(
        [FromQuery] ApplicationFilterDto filter,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var list = await pipelineService.GetStudentApplicationsAsync(userId, filter, cancellationToken);
        return OkResponse(list, "Applications loaded.");
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<ApiResponse<ApplicationDetailDto>>> GetById(
        ulong id,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var role = CurrentUserRole ?? throw new UnauthorizedAccessException();
        var companyClaim = User.FindFirst("company_id")?.Value;
        ulong? companyId = ulong.TryParse(companyClaim, out var cid) ? cid : null;

        var detail = await pipelineService.GetApplicationDetailAsync(userId, role, companyId, id, cancellationToken);
        return OkResponse(detail, "Application detail loaded.");
    }
}
