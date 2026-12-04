export interface StudentDashboardStats {
  availableJobs: number;
  totalApplications: number;
  shortlistedApplications: number;
  upcomingInterviews: number;
  placementStatus: string;
}

export interface StudentProfile {
  studentId: number;
  userId: number;
  fullName: string;
  email: string;
  phoneNumber?: string | null;
  collegeId: number;
  collegeName: string;
  departmentId: number;
  departmentName: string;
  courseId: number;
  courseName: string;
  registerNumber?: string | null;
  graduationYear: number;
  gender?: 'Male' | 'Female' | 'Other' | 'PreferNotToSay' | null;
  dateOfBirth?: string | null;
  address?: string | null;
  linkedInUrl?: string | null;
  gitHubUrl?: string | null;
  portfolioUrl?: string | null;
  profilePhotoUrl?: string | null;
  experienceMonths: number;
  placementStatus: string;
}

export interface AcademicRecord {
  id: number;
  studentId: number;
  qualificationLevel: 'Class10' | 'Class12' | 'Diploma' | 'UG' | 'PG';
  institutionName: string;
  boardOrUniversity?: string | null;
  cgpa?: number | null;
  percentage?: number | null;
  activeArrears: number;
  totalBacklogsHistory: number;
  passingYear?: number | null;
  isCurrent: boolean;
  isVerified: boolean;
  verifiedAtUtc?: string | null;
  updatedAtUtc: string;
}

export interface StudentSkill {
  id: number;
  skillId: number;
  skillName: string;
  category: 'Technical' | 'Soft';
  proficiencyLevel: 'Beginner' | 'Intermediate' | 'Advanced';
}

export interface AvailableSkill {
  id: number;
  name: string;
  category: 'Technical' | 'Soft';
}

export interface StudentSkillsBundle {
  mySkills: StudentSkill[];
  availableSkills: AvailableSkill[];
}

export interface StudentResume {
  id: number;
  studentId: number;
  title: string;
  originalFileName: string;
  contentType: string;
  fileSizeBytes: number;
  versionNumber: number;
  isDefault: boolean;
  uploadedAtUtc: string;
}
