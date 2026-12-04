namespace CampusConnect.API.DTOs.Recruiter;

public sealed class RecruiterDashboardStatsDto
{
    public int ActiveJobPosts { get; init; }
    public int TotalApplicants { get; init; }
    public int ShortlistedCandidates { get; init; }
    public int InterviewsScheduled { get; init; }
    public int SelectedCandidates { get; init; }
}

public sealed class RecruiterCompanyProfileDto
{
    public ulong RecruiterId { get; init; }
    public ulong UserId { get; init; }
    public string RecruiterName { get; init; } = string.Empty;
    public string OfficialEmail { get; init; } = string.Empty;
    public string? PhoneNumber { get; init; }
    public string Designation { get; init; } = string.Empty;
    public string ApprovalStatus { get; init; } = string.Empty;
    public ulong CompanyId { get; init; }
    public string CompanyName { get; init; } = string.Empty;
    public string? RegistrationNumber { get; init; }
    public string? Website { get; init; }
    public string? Industry { get; init; }
    public string? Location { get; init; }
    public string? Description { get; init; }
    public string VerificationStatus { get; init; } = string.Empty;
    public string? VerificationNotes { get; init; }
    public DateTime UpdatedAtUtc { get; init; }
}

public sealed record UpdateRecruiterCompanyProfileRequest(
    string RecruiterName,
    string? PhoneNumber,
    string Designation,
    string CompanyName,
    string? RegistrationNumber,
    string? Website,
    string? Industry,
    string? Location,
    string? Description
);
