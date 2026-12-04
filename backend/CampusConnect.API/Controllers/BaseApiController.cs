using System.Security.Claims;
using CampusConnect.API.DTOs.Common;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
public abstract class BaseApiController : ControllerBase
{
    protected ulong? CurrentUserId
    {
        get
        {
            var raw = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? User.FindFirstValue("sub");
            return ulong.TryParse(raw, out var id) ? id : null;
        }
    }

    protected string? CurrentUserRole => User.FindFirstValue(ClaimTypes.Role);

    protected ActionResult<ApiResponse<T>> OkResponse<T>(T data, string message = "Request succeeded.") =>
        Ok(ApiResponse<T>.Ok(data, message));
}
