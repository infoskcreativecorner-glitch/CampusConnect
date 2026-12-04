using CampusConnect.API.DTOs.Common;

namespace CampusConnect.API.DTOs.Pipeline;

public sealed record ProgramRuleDto(
    ulong? DepartmentId,
    string? DepartmentName,
    ulong? CourseId,
    string? CourseName,
    bool IsMandatory
);

public sealed record SkillRuleDto(
    ulong SkillId,
    string? SkillName,
    string? Category,
    bool IsMandatory
);

public sealed record SaveJobProgramRuleRequest(ulong? DepartmentId, ulong? CourseId, bool IsMandatory = true);
public sealed record SaveJobSkillRuleRequest(ulong SkillId, bool IsMandatory = true);

public sealed record SaveJobRequest(
    string Title,
    string Description,
    string JobType,
    string WorkMode,
    string Location,
    decimal? SalaryMin,
    decimal? SalaryMax,
    string Currency,
    uint OpeningsCount,
    DateTime ApplicationDeadlineUtc,
    bool SaveAsDraft,
    decimal? MinCgpa,
    bool IsCgpaMandatory,
    ushort? MaxActiveArrears,
    bool IsArrearsMandatory,
    ushort? TargetGraduationYear,
    bool IsGraduationYearMandatory,
    ushort MinExperienceMonths,
    bool IsExperienceMandatory,
    bool EnforceStrictEligibility,
    IReadOnlyList<SaveJobProgramRuleRequest> ProgramRules,
    IReadOnlyList<SaveJobSkillRuleRequest> SkillRules
);

public class JobSummaryDto
{
    public ulong JobId { get; init; }
    public ulong CompanyId { get; init; }
    public string CompanyName { get; init; } = string.Empty;
    public string? CompanyWebsite { get; init; }
    public string? CompanyIndustry { get; init; }
    public string Title { get; init; } = string.Empty;
    public string Description { get; init; } = string.Empty;
    public string JobType { get; init; } = string.Empty;
    public string WorkMode { get; init; } = string.Empty;
    public string Location { get; init; } = string.Empty;
    public decimal? SalaryMin { get; init; }
    public decimal? SalaryMax { get; init; }
    public string Currency { get; init; } = "INR";
    public uint OpeningsCount { get; init; }
    public DateTime ApplicationDeadlineUtc { get; init; }
    public string Status { get; init; } = string.Empty;
    public string? ModerationNotes { get; init; }
    public decimal? MinCgpa { get; init; }
    public bool IsCgpaMandatory { get; init; }
    public ushort? MaxActiveArrears { get; init; }
    public bool IsArrearsMandatory { get; init; }
    public ushort? TargetGraduationYear { get; init; }
    public bool IsGraduationYearMandatory { get; init; }
    public ushort? MinExperienceMonths { get; init; }
    public bool IsExperienceMandatory { get; init; }
    public bool EnforceStrictEligibility { get; init; }
    public int ApplicantCount { get; init; }
    public bool HasApplied { get; init; }
    public int MatchedSkillCount { get; init; }
    public int TotalRequiredSkills { get; init; }
    public DateTime CreatedAtUtc { get; init; }
}

public sealed class JobDetailDto
{
    public JobSummaryDto Job { get; init; } = new();
    public IReadOnlyList<ProgramRuleDto> EligiblePrograms { get; init; } = [];
    public IReadOnlyList<SkillRuleDto> RequiredSkills { get; init; } = [];
}

public sealed class EligibilityEvaluationDto
{
    public ulong JobId { get; init; }
    public string JobTitle { get; init; } = string.Empty;
    public bool IsEligible { get; init; }
    public bool CanApply { get; init; }
    public bool EnforceStrictEligibility { get; init; }
    public int SkillMatchPercentage { get; init; }
    public IReadOnlyList<string> SatisfiedConditions { get; init; } = [];
    public IReadOnlyList<string> UnsatisfiedMandatoryConditions { get; init; } = [];
    public IReadOnlyList<string> UnmetPreferredConditions { get; init; } = [];
}

public sealed class JobBrowseFilterDto : PaginationParams
{
    public string? JobType { get; set; }
    public string? WorkMode { get; set; }
}

public sealed class RecruiterJobFilterDto : PaginationParams
{
    public string? Status { get; set; }
}

public sealed class AdminJobFilterDto : PaginationParams
{
    public string? Status { get; set; }
}

public sealed record ModerateJobRequest(string Decision, string? Notes);

public sealed record ApplyJobRequest(ulong JobId, ulong ResumeId, string? CoverNote);

public sealed class ApplicationDto
{
    public ulong ApplicationId { get; init; }
    public ulong JobId { get; init; }
    public string JobTitle { get; init; } = string.Empty;
    public string JobType { get; init; } = string.Empty;
    public string JobLocation { get; init; } = string.Empty;
    public decimal? SalaryMax { get; init; }
    public string Currency { get; init; } = "INR";
    public ulong CompanyId { get; init; }
    public string CompanyName { get; init; } = string.Empty;
    public ulong StudentId { get; init; }
    public ulong StudentUserId { get; init; }
    public string StudentName { get; init; } = string.Empty;
    public string StudentEmail { get; init; } = string.Empty;
    public string? StudentPhone { get; init; }
    public string? RegisterNumber { get; init; }
    public ushort GraduationYear { get; init; }
    public string DepartmentName { get; init; } = string.Empty;
    public string CourseName { get; init; } = string.Empty;
    public decimal? CurrentCgpa { get; init; }
    public ushort? CurrentArrears { get; init; }
    public bool AcademicsVerified { get; init; }
    public ulong ResumeId { get; init; }
    public string ResumeTitle { get; init; } = string.Empty;
    public string ResumeFileName { get; init; } = string.Empty;
    public uint ResumeVersion { get; init; }
    public string CurrentStatus { get; init; } = string.Empty;
    public bool IsEligibleAtApply { get; init; }
    public string? CoverNote { get; init; }
    public string? RejectionReason { get; init; }
    public DateTime AppliedAtUtc { get; init; }
    public DateTime UpdatedAtUtc { get; init; }
}

public sealed class ApplicationStatusHistoryDto
{
    public ulong Id { get; init; }
    public string? FromStatus { get; init; }
    public string ToStatus { get; init; } = string.Empty;
    public string ChangedByName { get; init; } = string.Empty;
    public string? Remarks { get; init; }
    public DateTime ChangedAtUtc { get; init; }
}

public sealed class InterviewDto
{
    public ulong InterviewId { get; init; }
    public ulong ApplicationId { get; init; }
    public ulong JobId { get; init; }
    public string JobTitle { get; init; } = string.Empty;
    public ulong CompanyId { get; init; }
    public string CompanyName { get; init; } = string.Empty;
    public ulong StudentId { get; init; }
    public ulong StudentUserId { get; init; }
    public string StudentName { get; init; } = string.Empty;
    public string StudentEmail { get; init; } = string.Empty;
    public byte RoundNumber { get; init; }
    public string RoundName { get; init; } = string.Empty;
    public DateTime ScheduledAtUtc { get; init; }
    public ushort DurationMinutes { get; init; }
    public string Mode { get; init; } = string.Empty;
    public string MeetingLinkOrVenue { get; init; } = string.Empty;
    public string? Instructions { get; init; }
    public string Status { get; init; } = string.Empty;
    public string? Feedback { get; init; }
    public string Result { get; init; } = string.Empty;
}

public sealed class ApplicationDetailDto
{
    public ApplicationDto Application { get; init; } = new();
    public IReadOnlyList<ApplicationStatusHistoryDto> History { get; init; } = [];
    public IReadOnlyList<InterviewDto> Interviews { get; init; } = [];
}

public sealed class ApplicationFilterDto : PaginationParams
{
    public ulong? JobId { get; set; }
    public string? Status { get; set; }
}

public sealed record UpdateApplicationStatusRequest(
    string NewStatus,
    string? Remarks,
    string? RejectionReason,
    decimal? PackageOffered,
    DateTime? OfferDate
);

public sealed record ScheduleInterviewRequest(
    ulong ApplicationId,
    string RoundName,
    DateTime ScheduledAtUtc,
    ushort DurationMinutes,
    string Mode,
    string MeetingLinkOrVenue,
    string? Instructions
);

public sealed record UpdateInterviewRequest(
    DateTime? ScheduledAtUtc,
    ushort? DurationMinutes,
    string? Mode,
    string? MeetingLinkOrVenue,
    string? Instructions,
    string? Status,
    string? Feedback,
    string? Result
);

public sealed class PlacementRecordDto
{
    public ulong PlacementId { get; init; }
    public ulong ApplicationId { get; init; }
    public ulong StudentId { get; init; }
    public string StudentName { get; init; } = string.Empty;
    public string StudentEmail { get; init; } = string.Empty;
    public string DepartmentName { get; init; } = string.Empty;
    public string CourseName { get; init; } = string.Empty;
    public ushort GraduationYear { get; init; }
    public ulong CompanyId { get; init; }
    public string CompanyName { get; init; } = string.Empty;
    public ulong JobId { get; init; }
    public string JobTitle { get; init; } = string.Empty;
    public decimal? PackageOffered { get; init; }
    public string Currency { get; init; } = "INR";
    public DateTime OfferDate { get; init; }
    public DateTime? JoiningDate { get; init; }
    public string OfferStatus { get; init; } = string.Empty;
}

public sealed class JobMetadataLookupsDto
{
    public IReadOnlyList<LookupItemDto> Departments { get; init; } = [];
    public IReadOnlyList<CourseLookupDto> Courses { get; init; } = [];
    public IReadOnlyList<SkillLookupDto> Skills { get; init; } = [];
}

public sealed record LookupItemDto(ulong Id, string Name, string Code);
public sealed record CourseLookupDto(ulong Id, ulong DepartmentId, string Name, string Code);
public sealed record SkillLookupDto(ulong Id, string Name, string Category);
