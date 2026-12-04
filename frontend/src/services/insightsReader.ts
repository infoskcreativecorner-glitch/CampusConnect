import type { ApiResponse } from '../types/api.types';
import type {
  NotificationPage,
  PlacementAnalytics,
  SystemSettingItem,
} from '../types/insights.types';
import { apiClient } from './apiClient';

/**
 * Separate UI data reader for Notifications, Reports/Exports, and System Settings.
 */
export const insightsReader = {
  async getMyNotifications(
    params: { pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<NotificationPage> {
    const { data } = await apiClient.get<ApiResponse<NotificationPage>>('/notifications/my', {
      params,
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async markNotificationRead(id: number): Promise<void> {
    const { data } = await apiClient.patch<ApiResponse<unknown>>(`/notifications/${id}/read`);
    if (!data.success) throw new Error(data.message);
  },

  async markAllNotificationsRead(): Promise<void> {
    const { data } = await apiClient.patch<ApiResponse<unknown>>('/notifications/read-all');
    if (!data.success) throw new Error(data.message);
  },

  async getPlacementAnalytics(signal?: AbortSignal): Promise<PlacementAnalytics> {
    const { data } = await apiClient.get<ApiResponse<PlacementAnalytics>>('/admin/reports/placements', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async exportPlacementsReport(format: 'excel' | 'pdf'): Promise<Blob> {
    const { data } = await apiClient.get<Blob>('/admin/reports/export', {
      params: { format },
      responseType: 'blob',
    });
    return data;
  },

  async getSystemSettings(signal?: AbortSignal): Promise<SystemSettingItem[]> {
    const { data } = await apiClient.get<ApiResponse<SystemSettingItem[]>>('/admin/settings', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async updateSystemSetting(settingKey: string, settingValue: string): Promise<SystemSettingItem> {
    const { data } = await apiClient.put<ApiResponse<SystemSettingItem>>(`/admin/settings/${settingKey}`, {
      settingValue,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },
};
