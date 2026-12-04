import axios, { type InternalAxiosRequestConfig } from 'axios';
import type { ApiResponse } from '../types/api.types';
import type { AuthSession } from '../types/auth.types';
import { clientLogger } from '../utils/clientLogger';

const API_BASE_URL =
  import.meta.env.VITE_API_BASE_URL ?? 'https://localhost:7001/api/v1';

interface RetryableRequestConfig extends InternalAxiosRequestConfig {
  _retry?: boolean;
}

/**
 * Centralized Axios connection client for all CampusConnect UI reader files.
 */
export const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
  withCredentials: true,
});

let refreshPromise: Promise<string | null> | null = null;

async function attemptTokenRefresh(): Promise<string | null> {
  const refreshToken = localStorage.getItem('cc_refresh_token');
  if (!refreshToken) return null;

  try {
    const { data } = await axios.post<ApiResponse<AuthSession>>(
      `${API_BASE_URL}/auth/refresh`,
      { refreshToken },
      { headers: { 'Content-Type': 'application/json' } },
    );

    if (data.success && data.data) {
      localStorage.setItem('cc_access_token', data.data.accessToken);
      localStorage.setItem('cc_refresh_token', data.data.refreshToken);
      localStorage.setItem('cc_user', JSON.stringify(data.data.user));
      return data.data.accessToken;
    }
  } catch (err) {
    clientLogger.warn('apiClient', 'Refresh token renewal failed', err);
  }

  localStorage.removeItem('cc_access_token');
  localStorage.removeItem('cc_refresh_token');
  localStorage.removeItem('cc_user');
  return null;
}

apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('cc_access_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

apiClient.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config as RetryableRequestConfig | undefined;

    if (
      error.response?.status === 401 &&
      originalRequest &&
      !originalRequest._retry &&
      !originalRequest.url?.includes('/auth/login') &&
      !originalRequest.url?.includes('/auth/refresh')
    ) {
      originalRequest._retry = true;
      refreshPromise ??= attemptTokenRefresh().finally(() => {
        refreshPromise = null;
      });

      const nextToken = await refreshPromise;
      if (nextToken) {
        originalRequest.headers.Authorization = `Bearer ${nextToken}`;
        return apiClient(originalRequest);
      }
    }

    return Promise.reject(error);
  },
);
