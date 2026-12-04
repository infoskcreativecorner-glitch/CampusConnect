using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Health;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[AllowAnonymous]
public sealed class HealthController(IHealthService healthService) : BaseApiController
{
    [HttpGet]
    public async Task<ActionResult<ApiResponse<HealthStatusDto>>> Get(CancellationToken cancellationToken)
    {
        var result = await healthService.CheckHealthAsync(cancellationToken);
        return OkResponse(result, "Health check completed.");
    }
}
