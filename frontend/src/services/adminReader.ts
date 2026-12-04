import type { ApiResponse, PagedResult } from '../types/api.types';
import type { AcademicRecord } from '../types/student.types';
import type {
  AdminCompany,
  AdminCourse,
  AdminDashboardStats,
  AdminDepartment,
  AdminRecruiter,
  AdminSkill,
  AdminStudent,
} from '../types/admin.types';
import type {
  CourseFormValues,
  DepartmentFormValues,
  SkillFormValues,
} from '../validations/admin.schema';
import { apiClient } from './apiClient';

/**
 * Separate UI data reader for Admin endpoints.
 */
export const adminReader = {
  async getDashboardStats(signal?: AbortSignal): Promise<AdminDashboardStats> {
    const { data } = await apiClient.get<ApiResponse<AdminDashboardStats>>('/admin/dashboard', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getStudents(
    params: { search?: string; isActive?: boolean | ''; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<AdminStudent>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<AdminStudent>>>('/admin/students', {
      params: {
        search: params.search || undefined,
        isActive: params.isActive === '' ? undefined : params.isActive,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async toggleUserActive(userId: number, isActive: boolean): Promise<void> {
    const { data } = await apiClient.patch<ApiResponse<unknown>>(`/admin/users/${userId}/active`, { isActive });
    if (!data.success) throw new Error(data.message);
  },

  async getStudentAcademicRecords(studentId: number, signal?: AbortSignal): Promise<AcademicRecord[]> {
    const { data } = await apiClient.get<ApiResponse<AcademicRecord[]>>(
      `/admin/students/${studentId}/academic-records`,
      { signal },
    );
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async verifyAcademicRecord(recordId: number, isVerified: boolean): Promise<AcademicRecord> {
    const { data } = await apiClient.patch<ApiResponse<AcademicRecord>>(
      `/admin/academic-records/${recordId}/verify`,
      { isVerified },
    );
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getRecruiters(
    params: { search?: string; approvalStatus?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<AdminRecruiter>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<AdminRecruiter>>>('/admin/recruiters', {
      params: {
        search: params.search || undefined,
        approvalStatus: params.approvalStatus || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async updateRecruiterApproval(
    recruiterId: number,
    approvalStatus: 'Approved' | 'Rejected',
    notes?: string,
  ): Promise<AdminRecruiter> {
    const { data } = await apiClient.put<ApiResponse<AdminRecruiter>>(
      `/admin/recruiters/${recruiterId}/approval`,
      { approvalStatus, notes: notes || null },
    );
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getCompanies(
    params: { search?: string; verificationStatus?: string; pageNumber: number; pageSize: number },
    signal?: AbortSignal,
  ): Promise<PagedResult<AdminCompany>> {
    const { data } = await apiClient.get<ApiResponse<PagedResult<AdminCompany>>>('/admin/companies', {
      params: {
        search: params.search || undefined,
        verificationStatus: params.verificationStatus || undefined,
        pageNumber: params.pageNumber,
        pageSize: params.pageSize,
      },
      signal,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async updateCompanyVerification(
    companyId: number,
    verificationStatus: 'Verified' | 'Rejected',
    notes?: string,
  ): Promise<AdminCompany> {
    const { data } = await apiClient.put<ApiResponse<AdminCompany>>(
      `/admin/companies/${companyId}/verify`,
      { verificationStatus, notes: notes || null },
    );
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getDepartments(signal?: AbortSignal): Promise<AdminDepartment[]> {
    const { data } = await apiClient.get<ApiResponse<AdminDepartment[]>>('/admin/departments', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async saveDepartment(id: number | null, payload: DepartmentFormValues): Promise<AdminDepartment> {
    const { data } = id
      ? await apiClient.put<ApiResponse<AdminDepartment>>(`/admin/departments/${id}`, payload)
      : await apiClient.post<ApiResponse<AdminDepartment>>('/admin/departments', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getCourses(signal?: AbortSignal): Promise<AdminCourse[]> {
    const { data } = await apiClient.get<ApiResponse<AdminCourse[]>>('/admin/courses', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async saveCourse(id: number | null, payload: CourseFormValues): Promise<AdminCourse> {
    const { data } = id
      ? await apiClient.put<ApiResponse<AdminCourse>>(`/admin/courses/${id}`, payload)
      : await apiClient.post<ApiResponse<AdminCourse>>('/admin/courses', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getSkills(signal?: AbortSignal): Promise<AdminSkill[]> {
    const { data } = await apiClient.get<ApiResponse<AdminSkill[]>>('/admin/skills', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async saveSkill(id: number | null, payload: SkillFormValues): Promise<AdminSkill> {
    const { data } = id
      ? await apiClient.put<ApiResponse<AdminSkill>>(`/admin/skills/${id}`, payload)
      : await apiClient.post<ApiResponse<AdminSkill>>('/admin/skills', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },
};
