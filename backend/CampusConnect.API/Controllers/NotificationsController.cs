using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Insights;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CampusConnect.API.Controllers;

[Authorize]
public sealed class NotificationsController(IInsightsService insightsService) : BaseApiController
{
    [HttpGet("my")]
    public async Task<ActionResult<ApiResponse<NotificationPageDto>>> GetMy(
        [FromQuery] PaginationParams pagination,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        var page = await insightsService.GetMyNotificationsAsync(userId, pagination, cancellationToken);
        return OkResponse(page, "Notifications loaded.");
    }

    [HttpPatch("{id:long}/read")]
    public async Task<ActionResult<ApiResponse<object>>> MarkRead(
        ulong id,
        CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        await insightsService.MarkNotificationReadAsync(userId, id, cancellationToken);
        return OkResponse<object>(new { id, isRead = true }, "Notification marked as read.");
    }

    [HttpPatch("read-all")]
    public async Task<ActionResult<ApiResponse<object>>> MarkAllRead(CancellationToken cancellationToken)
    {
        var userId = CurrentUserId ?? throw new UnauthorizedAccessException();
        await insightsService.MarkAllNotificationsReadAsync(userId, cancellationToken);
        return OkResponse<object>(new { markedAll = true }, "All notifications marked as read.");
    }
}
