export interface AdminDashboardStats {
  totalStudents: number;
  registeredCompanies: number;
  pendingRecruiterApprovals: number;
  activeJobPostings: number;
  totalApplications: number;
  totalPlacedStudents: number;
  unplacedStudents: number;
  placementPercentage: number;
}

export interface AdminStudent {
  studentId: number;
  userId: number;
  fullName: string;
  email: string;
  phoneNumber?: string | null;
  isActive: boolean;
  registerNumber?: string | null;
  graduationYear: number;
  placementStatus: string;
  collegeId: number;
  collegeName: string;
  departmentId: number;
  departmentName: string;
  courseId: number;
  courseName: string;
  cgpa?: number | null;
  activeArrears?: number | null;
  academicsVerified: boolean;
  createdAtUtc: string;
}

export interface AdminRecruiter {
  recruiterId: number;
  userId: number;
  fullName: string;
  officialEmail: string;
  phoneNumber?: string | null;
  isActive: boolean;
  designation: string;
  approvalStatus: 'Pending' | 'Approved' | 'Rejected' | string;
  approvalNotes?: string | null;
  approvedAtUtc?: string | null;
  companyId: number;
  companyName: string;
  companyWebsite?: string | null;
  companyVerificationStatus: string;
  createdAtUtc: string;
}

export interface AdminCompany {
  companyId: number;
  name: string;
  registrationNumber?: string | null;
  website?: string | null;
  industry?: string | null;
  location?: string | null;
  verificationStatus: 'Pending' | 'Verified' | 'Rejected' | string;
  verificationNotes?: string | null;
  verifiedAtUtc?: string | null;
  recruiterCount: number;
  jobCount: number;
  createdAtUtc: string;
}

export interface AdminDepartment {
  id: number;
  name: string;
  code: string;
  isActive: boolean;
  courseCount: number;
  studentCount: number;
}

export interface AdminCourse {
  id: number;
  departmentId: number;
  departmentName: string;
  name: string;
  code: string;
  degreeLevel: 'Diploma' | 'UG' | 'PG' | 'PhD';
  durationYears: number;
  isActive: boolean;
}

export interface AdminSkill {
  id: number;
  name: string;
  category: 'Technical' | 'Soft';
  isActive: boolean;
  studentUsageCount: number;
}
