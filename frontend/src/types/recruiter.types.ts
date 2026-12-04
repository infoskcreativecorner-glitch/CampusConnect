export interface RecruiterDashboardStats {
  activeJobPosts: number;
  totalApplicants: number;
  shortlistedCandidates: number;
  interviewsScheduled: number;
  selectedCandidates: number;
}

export interface RecruiterCompanyProfile {
  recruiterId: number;
  userId: number;
  recruiterName: string;
  officialEmail: string;
  phoneNumber?: string | null;
  designation: string;
  approvalStatus: string;
  companyId: number;
  companyName: string;
  registrationNumber?: string | null;
  website?: string | null;
  industry?: string | null;
  location?: string | null;
  description?: string | null;
  verificationStatus: 'Pending' | 'Verified' | 'Rejected' | string;
  verificationNotes?: string | null;
  updatedAtUtc: string;
}
