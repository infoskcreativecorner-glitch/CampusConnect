import type { ApiResponse } from '../types/api.types';
import type {
  AuthSession,
  AuthUser,
  ForgotPasswordResponse,
  LoginRequest,
  RegisterRecruiterRequest,
  RegisterStudentRequest,
  RegistrationOptions,
  RegistrationResult,
} from '../types/auth.types';
import { apiClient } from './apiClient';

/**
 * Separate UI data reader for Authentication & Registration APIs.
 */
export const authReader = {
  async getRegistrationOptions(signal?: AbortSignal): Promise<RegistrationOptions> {
    const { data } = await apiClient.get<ApiResponse<RegistrationOptions>>(
      '/auth/registration-options',
      { signal },
    );
    if (!data.success || !data.data) {
      throw new Error(data.message || 'Unable to load registration options.');
    }
    return data.data;
  },

  async registerStudent(payload: RegisterStudentRequest): Promise<RegistrationResult> {
    const { data } = await apiClient.post<ApiResponse<RegistrationResult>>(
      '/auth/register/student',
      payload,
    );
    if (!data.success || !data.data) {
      throw new Error(data.message || 'Student registration failed.');
    }
    return data.data;
  },

  async registerRecruiter(payload: RegisterRecruiterRequest): Promise<RegistrationResult> {
    const { data } = await apiClient.post<ApiResponse<RegistrationResult>>(
      '/auth/register/recruiter',
      payload,
    );
    if (!data.success || !data.data) {
      throw new Error(data.message || 'Recruiter registration failed.');
    }
    return data.data;
  },

  async login(payload: LoginRequest): Promise<AuthSession> {
    const { data } = await apiClient.post<ApiResponse<AuthSession>>('/auth/login', payload);
    if (!data.success || !data.data) {
      throw new Error(data.message || 'Login failed.');
    }
    return data.data;
  },

  async logout(): Promise<void> {
    const refreshToken = localStorage.getItem('cc_refresh_token');
    try {
      await apiClient.post('/auth/logout', { refreshToken });
    } catch {
      // Clear local session even if token already expired.
    }
  },

  async forgotPassword(email: string): Promise<ForgotPasswordResponse> {
    const { data } = await apiClient.post<ApiResponse<ForgotPasswordResponse>>(
      '/auth/forgot-password',
      { email },
    );
    if (!data.success || !data.data) {
      throw new Error(data.message || 'Failed to request password reset.');
    }
    return data.data;
  },

  async resetPassword(token: string, newPassword: string): Promise<void> {
    const { data } = await apiClient.post<ApiResponse<unknown>>('/auth/reset-password', {
      token,
      newPassword,
    });
    if (!data.success) {
      throw new Error(data.message || 'Password reset failed.');
    }
  },

  async getCurrentUser(): Promise<AuthUser> {
    const { data } = await apiClient.get<ApiResponse<AuthUser>>('/auth/me');
    if (!data.success || !data.data) {
      throw new Error(data.message || 'Failed to load user.');
    }
    return data.data;
  },
};
