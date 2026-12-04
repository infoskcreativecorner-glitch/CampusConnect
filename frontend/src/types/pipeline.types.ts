export interface ProgramRule {
  departmentId?: number | null;
  departmentName?: string | null;
  courseId?: number | null;
  courseName?: string | null;
  isMandatory: boolean;
}

export interface SkillRule {
  skillId: number;
  skillName?: string | null;
  category?: string | null;
  isMandatory: boolean;
}

export interface JobSummary {
  jobId: number;
  companyId: number;
  companyName: string;
  companyWebsite?: string | null;
  companyIndustry?: string | null;
  title: string;
  description: string;
  jobType: 'FullTime' | 'Internship' | 'PartTime' | 'Contract' | string;
  workMode: 'OnSite' | 'Hybrid' | 'Remote' | string;
  location: string;
  salaryMin?: number | null;
  salaryMax?: number | null;
  currency: string;
  openingsCount: number;
  applicationDeadlineUtc: string;
  status: string;
  moderationNotes?: string | null;
  minCgpa?: number | null;
  isCgpaMandatory: boolean;
  maxActiveArrears?: number | null;
  isArrearsMandatory: boolean;
  targetGraduationYear?: number | null;
  isGraduationYearMandatory: boolean;
  minExperienceMonths?: number | null;
  isExperienceMandatory: boolean;
  enforceStrictEligibility: boolean;
  applicantCount: number;
  hasApplied: boolean;
  matchedSkillCount: number;
  totalRequiredSkills: number;
  createdAtUtc: string;
}

export interface JobDetail {
  job: JobSummary;
  eligiblePrograms: ProgramRule[];
  requiredSkills: SkillRule[];
}

export interface EligibilityEvaluation {
  jobId: number;
  jobTitle: string;
  isEligible: boolean;
  canApply: boolean;
  enforceStrictEligibility: boolean;
  skillMatchPercentage: number;
  satisfiedConditions: string[];
  unsatisfiedMandatoryConditions: string[];
  unmetPreferredConditions: string[];
}

export interface SaveJobPayload {
  title: string;
  description: string;
  jobType: string;
  workMode: string;
  location: string;
  salaryMin?: number | null;
  salaryMax?: number | null;
  currency: string;
  openingsCount: number;
  applicationDeadlineUtc: string;
  saveAsDraft: boolean;
  minCgpa?: number | null;
  isCgpaMandatory: boolean;
  maxActiveArrears?: number | null;
  isArrearsMandatory: boolean;
  targetGraduationYear?: number | null;
  isGraduationYearMandatory: boolean;
  minExperienceMonths: number;
  isExperienceMandatory: boolean;
  enforceStrictEligibility: boolean;
  programRules: Array<{ departmentId?: number | null; courseId?: number | null; isMandatory: boolean }>;
  skillRules: Array<{ skillId: number; isMandatory: boolean }>;
}

export interface JobApplication {
  applicationId: number;
  jobId: number;
  jobTitle: string;
  jobType: string;
  jobLocation: string;
  salaryMax?: number | null;
  currency: string;
  companyId: number;
  companyName: string;
  studentId: number;
  studentUserId: number;
  studentName: string;
  studentEmail: string;
  studentPhone?: string | null;
  registerNumber?: string | null;
  graduationYear: number;
  departmentName: string;
  courseName: string;
  currentCgpa?: number | null;
  currentArrears?: number | null;
  academicsVerified: boolean;
  resumeId: number;
  resumeTitle: string;
  resumeFileName: string;
  resumeVersion: number;
  currentStatus: string;
  isEligibleAtApply: boolean;
  coverNote?: string | null;
  rejectionReason?: string | null;
  appliedAtUtc: string;
  updatedAtUtc: string;
}

export interface ApplicationStatusHistory {
  id: number;
  fromStatus?: string | null;
  toStatus: string;
  changedByName: string;
  remarks?: string | null;
  changedAtUtc: string;
}

export interface InterviewItem {
  interviewId: number;
  applicationId: number;
  jobId: number;
  jobTitle: string;
  companyId: number;
  companyName: string;
  studentId: number;
  studentUserId: number;
  studentName: string;
  studentEmail: string;
  roundNumber: number;
  roundName: string;
  scheduledAtUtc: string;
  durationMinutes: number;
  mode: 'Online' | 'Offline' | string;
  meetingLinkOrVenue: string;
  instructions?: string | null;
  status: string;
  feedback?: string | null;
  result: string;
}

export interface ApplicationDetail {
  application: JobApplication;
  history: ApplicationStatusHistory[];
  interviews: InterviewItem[];
}

export interface PlacementRecord {
  placementId: number;
  applicationId: number;
  studentId: number;
  studentName: string;
  studentEmail: string;
  departmentName: string;
  courseName: string;
  graduationYear: number;
  companyId: number;
  companyName: string;
  jobId: number;
  jobTitle: string;
  packageOffered?: number | null;
  currency: string;
  offerDate: string;
  joiningDate?: string | null;
  offerStatus: string;
}

export interface JobMetadataLookups {
  departments: Array<{ id: number; name: string; code: string }>;
  courses: Array<{ id: number; departmentId: number; name: string; code: string }>;
  skills: Array<{ id: number; name: string; category: string }>;
}
