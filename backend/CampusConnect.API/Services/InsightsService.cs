using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Insights;
using CampusConnect.API.Interfaces;

namespace CampusConnect.API.Services;

public sealed class InsightsService(
    IInsightsSpRepository insightsRepository,
    IAppLogger appLogger) : IInsightsService
{
    public Task<NotificationPageDto> GetMyNotificationsAsync(
        ulong userId,
        PaginationParams pagination,
        CancellationToken cancellationToken = default) =>
        insightsRepository.GetMyNotificationsAsync(userId, pagination, cancellationToken);

    public Task MarkNotificationReadAsync(ulong userId, ulong notificationId, CancellationToken cancellationToken = default) =>
        insightsRepository.MarkNotificationReadAsync(userId, notificationId, cancellationToken);

    public Task MarkAllNotificationsReadAsync(ulong userId, CancellationToken cancellationToken = default) =>
        insightsRepository.MarkAllNotificationsReadAsync(userId, cancellationToken);

    public Task<PlacementAnalyticsDto> GetPlacementAnalyticsAsync(CancellationToken cancellationToken = default) =>
        insightsRepository.GetPlacementAnalyticsAsync(cancellationToken);

    public Task<IReadOnlyList<SystemSettingDto>> GetSystemSettingsAsync(CancellationToken cancellationToken = default) =>
        insightsRepository.GetSystemSettingsAsync(cancellationToken);

    public async Task<SystemSettingDto> UpdateSystemSettingAsync(
        string settingKey,
        string settingValue,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await insightsRepository.UpdateSystemSettingAsync(
            settingKey, settingValue, actorUserId, ipAddress, cancellationToken);
        appLogger.LogInfo("InsightsService", $"SystemSetting '{settingKey}' updated by Admin={actorUserId}.");
        return updated;
    }
}
