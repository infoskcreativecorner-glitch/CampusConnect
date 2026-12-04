import type { PagedResult } from './api.types';

export interface NotificationItem {
  id: number;
  title: string;
  message: string;
  type: 'Application' | 'Interview' | 'Approval' | 'Placement' | 'System' | string;
  referenceType?: string | null;
  referenceId?: number | null;
  isRead: boolean;
  readAtUtc?: string | null;
  createdAtUtc: string;
}

export interface NotificationPage {
  unreadCount: number;
  page: PagedResult<NotificationItem>;
}

export interface DepartmentPlacementStat {
  departmentId: number;
  departmentName: string;
  departmentCode: string;
  totalStudents: number;
  placedStudents: number;
  averagePackage: number;
  highestPackage: number;
}

export interface CoursePlacementStat {
  courseId: number;
  courseName: string;
  courseCode: string;
  departmentName: string;
  totalStudents: number;
  placedStudents: number;
}

export interface CompanyRecruitmentStat {
  companyId: number;
  companyName: string;
  totalJobs: number;
  totalApplications: number;
  selectedCount: number;
  highestPackage: number;
}

export interface MonthlyApplicationStat {
  monthKey: string;
  totalApplications: number;
  shortlistedCount: number;
  selectedCount: number;
  rejectedCount: number;
}

export interface YearlyTrendStat {
  graduationYear: number;
  totalStudents: number;
  placedStudents: number;
  totalOffers: number;
}

export interface SelectionBreakdownStat {
  status: string;
  count: number;
}

export interface JobApplicationStat {
  jobId: number;
  jobTitle: string;
  companyName: string;
  jobStatus: string;
  openingsCount: number;
  applicantCount: number;
  shortlistedCount: number;
  selectedCount: number;
  rejectedCount: number;
}

export interface PlacementAnalytics {
  departmentPlacements: DepartmentPlacementStat[];
  coursePlacements: CoursePlacementStat[];
  companyRecruitment: CompanyRecruitmentStat[];
  monthlyApplications: MonthlyApplicationStat[];
  yearlyTrends: YearlyTrendStat[];
  selectionBreakdown: SelectionBreakdownStat[];
  jobApplicationStats: JobApplicationStat[];
}

export interface SystemSettingItem {
  id: number;
  settingKey: string;
  settingValue: string;
  valueType: 'String' | 'Integer' | 'Boolean' | 'Json' | string;
  description?: string | null;
  updatedAtUtc: string;
}
