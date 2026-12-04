import type { ApiResponse, PagedResult } from '../types/api.types';
import type {
  ApplicationDetail,
  EligibilityEvaluation,
  InterviewItem,
  JobApplication,
  JobDetail,
  JobMetadataLookups,
  JobSummary,
  PlacementRecord,
  SaveJobPayload,
} from '../types/pipeline.types';
import { apiClient } from './apiClient';

/**
 * Separate UI data reader for Jobs, Eligibility, Applications, Interviews & Placements.
 */
export const pipelineReader = {
  async getJobLookups(signal?: AbortSignal): Promise<JobMetadataLookups> {
    const { data } = await apiClient.get<ApiResponse<JobMetadataLookups>>('/jobs/lookups', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async browseJobs(
    params: { search?: string; jobType?: string; workMode?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<JobSummary>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<JobSummary>>>('/jobs', {
      params: {
        search: params.search || undefined,
        jobType: params.jobType || undefined,
        workMode: params.workMode || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getJobDetail(jobId: number, signal?: AbortSignal): Promise<JobDetail> {
    const { data } = await apiClient.get<ApiResponse<JobDetail>>(`/jobs/${jobId}`, { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async checkEligibility(jobId: number, signal?: AbortSignal): Promise<EligibilityEvaluation> {
    const { data } = await apiClient.get<ApiResponse<EligibilityEvaluation>>(`/jobs/${jobId}/eligibility`, { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async applyForJob(payload: { jobId: number; resumeId: number; coverNote?: string }): Promise<JobApplication> {
    const { data } = await apiClient.post<ApiResponse<JobApplication>>('/applications', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getMyApplications(
    params: { status?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<JobApplication>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<JobApplication>>>('/applications/my', {
      params: {
        status: params.status || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getApplicationDetail(applicationId: number, signal?: AbortSignal): Promise<ApplicationDetail> {
    const { data } = await apiClient.get<ApiResponse<ApplicationDetail>>(`/applications/${applicationId}`, { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getMyInterviews(signal?: AbortSignal): Promise<InterviewItem[]> {
    const { data } = await apiClient.get<ApiResponse<InterviewItem[]>>('/interviews/my', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getStudentPlacements(signal?: AbortSignal): Promise<PlacementRecord[]> {
    const { data } = await apiClient.get<ApiResponse<PlacementRecord[]>>('/students/placements', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  // Recruiter
  async createJob(payload: SaveJobPayload): Promise<JobSummary> {
    const { data } = await apiClient.post<ApiResponse<JobSummary>>('/recruiter/jobs', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getRecruiterJobs(
    params: { status?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<JobSummary>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<JobSummary>>>('/recruiter/jobs', {
      params: {
        status: params.status || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async closeRecruiterJob(jobId: number): Promise<void> {
    const { data } = await apiClient.patch<ApiResponse<unknown>>(`/recruiter/jobs/${jobId}/close`);
    if (!data.success) throw new Error(data.message);
  },

  async getRecruiterApplications(
    params: { jobId?: number; status?: string; search?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<JobApplication>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<JobApplication>>>('/recruiter/applications', {
      params: {
        jobId: params.jobId || undefined,
        status: params.status || undefined,
        search: params.search || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async updateApplicationStatus(
    applicationId: number,
    payload: {
      newStatus: string;
      remarks?: string;
      rejectionReason?: string;
      packageOffered?: number | null;
      offerDate?: string | null;
    },
  ): Promise<JobApplication> {
    const { data } = await apiClient.put<ApiResponse<JobApplication>>(
      `/recruiter/applications/${applicationId}/status`,
      payload,
    );
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async downloadApplicantResumeBlob(resumeId: number): Promise<Blob> {
    const { data } = await apiClient.get<Blob>(`/recruiter/resumes/${resumeId}/download`, {
      responseType: 'blob',
    });
    return data;
  },

  async scheduleInterview(payload: {
    applicationId: number;
    roundName: string;
    scheduledAtUtc: string;
    durationMinutes: number;
    mode: string;
    meetingLinkOrVenue: string;
    instructions?: string;
  }): Promise<InterviewItem> {
    const { data } = await apiClient.post<ApiResponse<InterviewItem>>('/interviews', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getRecruiterInterviews(
    params: { jobId?: number; status?: string },
    signal?: AbortSignal,
  ): Promise<InterviewItem[]> {
    const { data } = await apiClient.get<ApiResponse<InterviewItem[]>>('/interviews/recruiter', {
      params: {
        jobId: params.jobId || undefined,
        status: params.status || undefined,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async updateInterview(
    interviewId: number,
    payload: {
      status?: string;
      feedback?: string;
      result?: string;
    },
  ): Promise<InterviewItem> {
    const { data } = await apiClient.put<ApiResponse<InterviewItem>>(`/interviews/${interviewId}`, payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  // Admin
  async getAdminJobs(
    params: { search?: string; status?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<JobSummary>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<JobSummary>>>('/admin/jobs', {
      params: {
        search: params.search || undefined,
        status: params.status || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async moderateJob(jobId: number, decision: 'Active' | 'Rejected' | 'Closed', notes?: string): Promise<JobSummary> {
    const { data } = await apiClient.put<ApiResponse<JobSummary>>(`/admin/jobs/${jobId}/moderate`, {
      decision,
      notes: notes || null,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getAdminApplications(
    params: { search?: string; status?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<JobApplication>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<JobApplication>>>('/admin/applications', {
      params: {
        search: params.search || undefined,
        status: params.status || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getAdminInterviews(
    params: { status?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<InterviewItem>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<InterviewItem>>>('/admin/interviews', {
      params: {
        status: params.status || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getAdminPlacements(
    params: { search?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<PlacementRecord>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<PlacementRecord>>>('/admin/placements', {
      params: {
        search: params.search || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },
};
