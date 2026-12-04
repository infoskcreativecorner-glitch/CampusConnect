export type UserRole = 'Student' | 'Recruiter' | 'Admin';

export interface AuthUser {
  id: number;
  fullName: string;
  email: string;
  role: UserRole;
  studentId?: number | null;
  recruiterId?: number | null;
  companyId?: number | null;
  companyName?: string | null;
  recruiterApprovalStatus?: string | null;
  profilePhotoUrl?: string | null;
}

export interface AuthSession {
  accessToken: string;
  refreshToken: string;
  accessTokenExpiresAtUtc: string;
  user: AuthUser;
}

export interface RegistrationResult {
  user: AuthUser;
  requiresAdminApproval: boolean;
}

export interface LoginRequest {
  email: string;
  password: string;
}

export interface RegisterStudentRequest {
  fullName: string;
  email: string;
  password: string;
  phoneNumber: string;
  collegeId: number;
  departmentId: number;
  courseId: number;
  graduationYear: number;
}

export interface RegisterRecruiterRequest {
  recruiterName: string;
  officialEmail: string;
  password: string;
  phone: string;
  companyName: string;
  designation: string;
  companyWebsite: string;
}

export interface ForgotPasswordResponse {
  message: string;
  devResetToken?: string | null;
}

export interface CollegeOption {
  id: number;
  name: string;
  code: string;
  city?: string | null;
  state?: string | null;
}

export interface DepartmentOption {
  id: number;
  name: string;
  code: string;
}

export interface CourseOption {
  id: number;
  departmentId: number;
  name: string;
  code: string;
  degreeLevel: string;
  durationYears: number;
}

export interface RegistrationOptions {
  colleges: CollegeOption[];
  departments: DepartmentOption[];
  courses: CourseOption[];
}
