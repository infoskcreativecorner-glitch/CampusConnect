import type { ApiResponse } from '../types/api.types';
import type {
  AcademicRecord,
  StudentDashboardStats,
  StudentProfile,
  StudentResume,
  StudentSkill,
  StudentSkillsBundle,
} from '../types/student.types';
import type { AcademicRecordFormValues, StudentProfileFormValues } from '../validations/student.schema';
import { apiClient } from './apiClient';

/**
 * Separate UI data reader for Student endpoints.
 */
export const studentReader = {
  async getDashboardStats(signal?: AbortSignal): Promise<StudentDashboardStats> {
    const { data } = await apiClient.get<ApiResponse<StudentDashboardStats>>('/students/dashboard', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getProfile(signal?: AbortSignal): Promise<StudentProfile> {
    const { data } = await apiClient.get<ApiResponse<StudentProfile>>('/students/profile', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async updateProfile(values: StudentProfileFormValues): Promise<StudentProfile> {
    const payload = {
      fullName: values.fullName,
      phoneNumber: values.phoneNumber || null,
      registerNumber: values.registerNumber || null,
      gender: values.gender || null,
      dateOfBirth: values.dateOfBirth || null,
      address: values.address || null,
      linkedInUrl: values.linkedInUrl || null,
      gitHubUrl: values.gitHubUrl || null,
      portfolioUrl: values.portfolioUrl || null,
      experienceMonths: values.experienceMonths,
    };
    const { data } = await apiClient.put<ApiResponse<StudentProfile>>('/students/profile', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async uploadProfilePhoto(file: File): Promise<StudentProfile> {
    const formData = new FormData();
    formData.append('file', file);
    const { data } = await apiClient.post<ApiResponse<StudentProfile>>('/students/profile/photo', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async removeProfilePhoto(): Promise<StudentProfile> {
    const { data } = await apiClient.delete<ApiResponse<StudentProfile>>('/students/profile/photo');
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getAcademicRecords(signal?: AbortSignal): Promise<AcademicRecord[]> {
    const { data } = await apiClient.get<ApiResponse<AcademicRecord[]>>('/students/academic-records', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async saveAcademicRecord(values: AcademicRecordFormValues): Promise<AcademicRecord> {
    const payload = {
      qualificationLevel: values.qualificationLevel,
      institutionName: values.institutionName,
      boardOrUniversity: values.boardOrUniversity || null,
      cgpa: values.cgpa === '' || values.cgpa === undefined ? null : Number(values.cgpa),
      percentage: values.percentage === '' || values.percentage === undefined ? null : Number(values.percentage),
      activeArrears: values.activeArrears,
      totalBacklogsHistory: values.totalBacklogsHistory,
      passingYear: values.passingYear === '' || values.passingYear === undefined ? null : Number(values.passingYear),
      isCurrent: values.isCurrent,
    };
    const { data } = await apiClient.post<ApiResponse<AcademicRecord>>('/students/academic-records', payload);
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async getSkills(signal?: AbortSignal): Promise<StudentSkillsBundle> {
    const { data } = await apiClient.get<ApiResponse<StudentSkillsBundle>>('/students/skills', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async addSkill(skillId: number, proficiencyLevel: 'Beginner' | 'Intermediate' | 'Advanced'): Promise<StudentSkill> {
    const { data } = await apiClient.post<ApiResponse<StudentSkill>>('/students/skills', {
      skillId,
      proficiencyLevel,
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async removeSkill(skillId: number): Promise<void> {
    const { data } = await apiClient.delete<ApiResponse<unknown>>(`/students/skills/${skillId}`);
    if (!data.success) throw new Error(data.message);
  },

  async getResumes(signal?: AbortSignal): Promise<StudentResume[]> {
    const { data } = await apiClient.get<ApiResponse<StudentResume[]>>('/students/resumes', { signal });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async uploadResume(title: string, isDefault: boolean, file: File): Promise<StudentResume> {
    const formData = new FormData();
    formData.append('title', title);
    formData.append('isDefault', String(isDefault));
    formData.append('file', file);

    const { data } = await apiClient.post<ApiResponse<StudentResume>>('/students/resumes', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });
    if (!data.success || !data.data) throw new Error(data.message);
    return data.data;
  },

  async setDefaultResume(resumeId: number): Promise<void> {
    const { data } = await apiClient.patch<ApiResponse<unknown>>(`/students/resumes/${resumeId}/default`);
    if (!data.success) throw new Error(data.message);
  },

  async deleteResume(resumeId: number): Promise<void> {
    const { data } = await apiClient.delete<ApiResponse<unknown>>(`/students/resumes/${resumeId}`);
    if (!data.success) throw new Error(data.message);
  },

  async downloadResumeBlob(resumeId: number): Promise<Blob> {
    const { data } = await apiClient.get<Blob>(`/students/resumes/${resumeId}/download`, {
      responseType: 'blob',
    });
    return data;
  },
};
