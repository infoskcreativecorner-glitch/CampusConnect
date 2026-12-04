using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[Authorize]
public sealed class JobsController(
    IPipelineService pipelineService,
    IEligibilityService eligibilityService) : BaseApiController
{
    [HttpGet("lookups")]
    public async Task<ActionResult<ApiResponse<JobMetadataLookupsDto>>> GetLookups(
        CancellationToken cancellationToken)
    {
        var lookups = await pipelineService.GetJobMetadataLookupsAsync(cancellationToken);
        return OkResponse(lookups, "Job metadata lookups loaded.");
    }

    [Authorize(Policy = Policies.StudentOnly)]
    [HttpGet]
    public async Task<ActionResult<ApiResponse<PagedResult<JobSummaryDto>>>> BrowseJobs(
        [FromQuery] JobBrowseFilterDto filter,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var result = await pipelineService.BrowseJobsAsync(userId, filter, cancellationToken);
        return OkResponse(result, "Jobs loaded.");
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<ApiResponse<JobDetailDto>>> GetById(
        ulong id,
        CancellationToken cancellationToken)
    {
        var detail = await pipelineService.GetJobDetailAsync(id, CurrentUserId, cancellationToken);
        return OkResponse(detail, "Job details loaded.");
    }

    [Authorize(Policy = Policies.StudentOnly)]
    [HttpGet("{id:long}/eligibility")]
    public async Task<ActionResult<ApiResponse<EligibilityEvaluationDto>>> CheckEligibility(
        ulong id,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var evaluation = await eligibilityService.EvaluateStudentForJobAsync(userId, id, cancellationToken);
        return OkResponse(evaluation, "Eligibility check completed.");
    }
}
