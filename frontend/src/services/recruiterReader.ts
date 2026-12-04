import type { ApiResponse } from '../types/api.types';
import type { RecruiterCompanyProfile, RecruiterDashboardStats } from '../types/recruiter.types';
import type { RecruiterCompanyFormValues } from '../validations/recruiter.schema';
import { apiClient } from './apiClient';

/**
 * Separate UI data reader for Recruiter endpoints.
 */
export const recruiterReader = {
  async getDashboardStats(signal?: AbortSignal): Promise<RecruiterDashboardStats> {
    const { data } = await apiClient.get<ApiResponse<RecruiterDashboardStats>>('/recruiter/dashboard', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getCompanyProfile(signal?: AbortSignal): Promise<RecruiterCompanyProfile> {
    const { data } = await apiClient.get<ApiResponse<RecruiterCompanyProfile>>('/recruiter/company', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async updateCompanyProfile(values: RecruiterCompanyFormValues): Promise<RecruiterCompanyProfile> {
    const payload = {
      recruiterName: values.recruiterName,
      phoneNumber: values.phoneNumber || null,
      designation: values.designation,
      companyName: values.companyName,
      registrationNumber: values.registrationNumber || null,
      website: values.website || null,
      industry: values.industry || null,
      location: values.location || null,
      description: values.description || null,
    };
    const { data } = await apiClient.put<ApiResponse<RecruiterCompanyProfile>>('/recruiter/company', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },
};
