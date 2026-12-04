namespace CampusConnect.API.Entities;

public enum UserRole
{
    Student,
    Recruiter,
    Admin
}

public enum VerificationStatus
{
    Pending,
    Verified,
    Rejected
}

public enum ApprovalStatus
{
    Pending,
    Approved,
    Rejected
}

public enum JobStatus
{
    Draft,
    PendingApproval,
    Active,
    Closed,
    Rejected
}

public enum ApplicationStatus
{
    Applied,
    UnderReview,
    Shortlisted,
    InterviewScheduled,
    Selected,
    Rejected
}

public enum InterviewMode
{
    Online,
    Offline
}

public enum InterviewStatus
{
    Scheduled,
    Completed,
    Cancelled,
    Rescheduled
}

public enum InterviewResult
{
    Pending,
    Passed,
    Failed
}

public enum StudentPlacementStatus
{
    Unplaced,
    Placed,
    OptedOut
}
