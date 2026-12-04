namespace CampusConnect.API.DTOs.Student;

public sealed class StudentDashboardStatsDto
{
    public int AvailableJobs { get; init; }
    public int TotalApplications { get; init; }
    public int ShortlistedApplications { get; init; }
    public int UpcomingInterviews { get; init; }
    public string PlacementStatus { get; init; } = "Unplaced";
}

public sealed class StudentProfileDto
{
    public ulong StudentId { get; init; }
    public ulong UserId { get; init; }
    public string FullName { get; init; } = string.Empty;
    public string Email { get; init; } = string.Empty;
    public string? PhoneNumber { get; init; }
    public ulong CollegeId { get; init; }
    public string CollegeName { get; init; } = string.Empty;
    public ulong DepartmentId { get; init; }
    public string DepartmentName { get; init; } = string.Empty;
    public ulong CourseId { get; init; }
    public string CourseName { get; init; } = string.Empty;
    public string? RegisterNumber { get; init; }
    public ushort GraduationYear { get; init; }
    public string? Gender { get; init; }
    public DateTime? DateOfBirth { get; init; }
    public string? Address { get; init; }
    public string? LinkedInUrl { get; init; }
    public string? GitHubUrl { get; init; }
    public string? PortfolioUrl { get; init; }
    public string? ProfilePhotoUrl { get; init; }
    public ushort ExperienceMonths { get; init; }
    public string PlacementStatus { get; init; } = "Unplaced";
}

public sealed record UpdateStudentProfileRequest(
    string FullName,
    string? PhoneNumber,
    string? RegisterNumber,
    string? Gender,
    DateTime? DateOfBirth,
    string? Address,
    string? LinkedInUrl,
    string? GitHubUrl,
    string? PortfolioUrl,
    ushort ExperienceMonths
);

public sealed class AcademicRecordDto
{
    public ulong Id { get; init; }
    public ulong StudentId { get; init; }
    public string QualificationLevel { get; init; } = string.Empty;
    public string InstitutionName { get; init; } = string.Empty;
    public string? BoardOrUniversity { get; init; }
    public decimal? Cgpa { get; init; }
    public decimal? Percentage { get; init; }
    public ushort ActiveArrears { get; init; }
    public ushort TotalBacklogsHistory { get; init; }
    public ushort? PassingYear { get; init; }
    public bool IsCurrent { get; init; }
    public bool IsVerified { get; init; }
    public DateTime? VerifiedAtUtc { get; init; }
    public DateTime UpdatedAtUtc { get; init; }
}

public sealed record SaveAcademicRecordRequest(
    string QualificationLevel,
    string InstitutionName,
    string? BoardOrUniversity,
    decimal? Cgpa,
    decimal? Percentage,
    ushort ActiveArrears,
    ushort TotalBacklogsHistory,
    ushort? PassingYear,
    bool IsCurrent
);

public sealed class StudentSkillDto
{
    public ulong Id { get; init; }
    public ulong SkillId { get; init; }
    public string SkillName { get; init; } = string.Empty;
    public string Category { get; init; } = string.Empty;
    public string ProficiencyLevel { get; init; } = string.Empty;
}

public sealed class AvailableSkillDto
{
    public ulong Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public string Category { get; init; } = string.Empty;
}

public sealed class StudentSkillsBundleDto
{
    public IReadOnlyList<StudentSkillDto> MySkills { get; init; } = [];
    public IReadOnlyList<AvailableSkillDto> AvailableSkills { get; init; } = [];
}

public sealed record AddStudentSkillRequest(ulong SkillId, string ProficiencyLevel);

public sealed class ResumeDto
{
    public ulong Id { get; init; }
    public ulong StudentId { get; init; }
    public string Title { get; init; } = string.Empty;
    public string OriginalFileName { get; init; } = string.Empty;
    public string ContentType { get; init; } = "application/pdf";
    public ulong FileSizeBytes { get; init; }
    public uint VersionNumber { get; init; }
    public bool IsDefault { get; init; }
    public DateTime UploadedAtUtc { get; init; }
}

public sealed class ResumeFileDownloadDto
{
    public ulong Id { get; init; }
    public ulong OwnerUserId { get; init; }
    public string OriginalFileName { get; init; } = string.Empty;
    public string StoragePath { get; init; } = string.Empty;
    public string ContentType { get; init; } = "application/pdf";
}

public sealed record VerifyAcademicRecordRequest(bool IsVerified);
