import axios from 'axios';
import type { ApiResponse } from '../types/api.types';

/**
 * Centralized frontend error parser for Axios and ASP.NET Core ApiResponse payloads.
 */
export function extractErrorMessage(error: unknown, fallback = 'Something went wrong. Please try again.'): string {
  if (axios.isAxiosError(error)) {
    const data = error.response?.data as Partial<ApiResponse<unknown>> & {
      errors?: Record<string, string[]> | string[] | null;
      title?: string;
    } | undefined;

    if (data?.message) {
      return data.message;
    }

    if (Array.isArray(data?.errors) && data.errors.length > 0) {
      return data.errors[0];
    }

    if (data?.errors && typeof data.errors === 'object' && !Array.isArray(data.errors)) {
      const firstList = Object.values(data.errors)[0];
      if (Array.isArray(firstList) && firstList.length > 0) {
        return firstList[0];
      }
    }

    if (data?.title) {
      return data.title;
    }

    if (error.response?.status === 429) {
      return 'Too many attempts. Please wait a minute and try again.';
    }

    if (!error.response) {
      return 'Unable to reach server. Verify the backend API is running.';
    }
  }

  if (error instanceof Error && error.message) {
    return error.message;
  }

  return fallback;
}
