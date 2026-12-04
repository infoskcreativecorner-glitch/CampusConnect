using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Insights;

namespace CampusConnect.API.Interfaces;

public interface IInsightsSpRepository
{
    Task<NotificationPageDto> GetMyNotificationsAsync(ulong userId, PaginationParams pagination, CancellationToken cancellationToken = default);
    Task MarkNotificationReadAsync(ulong userId, ulong notificationId, CancellationToken cancellationToken = default);
    Task MarkAllNotificationsReadAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<PlacementAnalyticsDto> GetPlacementAnalyticsAsync(CancellationToken cancellationToken = default);
    Task<PlacementExportBundleDto> GetPlacementExportBundleAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<SystemSettingDto>> GetSystemSettingsAsync(CancellationToken cancellationToken = default);
    Task<SystemSettingDto> UpdateSystemSettingAsync(string settingKey, string settingValue, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
}
