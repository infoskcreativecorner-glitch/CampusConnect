using CampusConnect.API.DTOs.Common;

namespace CampusConnect.API.DTOs.Admin;

public sealed class AdminDashboardStatsDto
{
    public int TotalStudents { get; init; }
    public int RegisteredCompanies { get; init; }
    public int PendingRecruiterApprovals { get; init; }
    public int ActiveJobPostings { get; init; }
    public int TotalApplications { get; init; }
    public int TotalPlacedStudents { get; init; }
    public int UnplacedStudents { get; init; }
    public decimal PlacementPercentage =>
        TotalStudents == 0 ? 0m : Math.Round((decimal)TotalPlacedStudents * 100m / TotalStudents, 2);
}

public sealed class AdminStudentFilterDto : PaginationParams
{
    public ulong? DepartmentId { get; set; }
    public bool? IsActive { get; set; }
}

public sealed class AdminStudentDto
{
    public ulong StudentId { get; init; }
    public ulong UserId { get; init; }
    public string FullName { get; init; } = string.Empty;
    public string Email { get; init; } = string.Empty;
    public string? PhoneNumber { get; init; }
    public bool IsActive { get; init; }
    public string? RegisterNumber { get; init; }
    public ushort GraduationYear { get; init; }
    public string PlacementStatus { get; init; } = string.Empty;
    public ulong CollegeId { get; init; }
    public string CollegeName { get; init; } = string.Empty;
    public ulong DepartmentId { get; init; }
    public string DepartmentName { get; init; } = string.Empty;
    public ulong CourseId { get; init; }
    public string CourseName { get; init; } = string.Empty;
    public decimal? Cgpa { get; init; }
    public ushort? ActiveArrears { get; init; }
    public bool AcademicsVerified { get; init; }
    public DateTime CreatedAtUtc { get; init; }
}

public sealed record ToggleUserActiveRequest(bool IsActive);

public sealed class AdminRecruiterFilterDto : PaginationParams
{
    public string? ApprovalStatus { get; set; }
}

public sealed class AdminRecruiterDto
{
    public ulong RecruiterId { get; init; }
    public ulong UserId { get; init; }
    public string FullName { get; init; } = string.Empty;
    public string OfficialEmail { get; init; } = string.Empty;
    public string? PhoneNumber { get; init; }
    public bool IsActive { get; init; }
    public string Designation { get; init; } = string.Empty;
    public string ApprovalStatus { get; init; } = string.Empty;
    public string? ApprovalNotes { get; init; }
    public DateTime? ApprovedAtUtc { get; init; }
    public ulong CompanyId { get; init; }
    public string CompanyName { get; init; } = string.Empty;
    public string? CompanyWebsite { get; init; }
    public string CompanyVerificationStatus { get; init; } = string.Empty;
    public DateTime CreatedAtUtc { get; init; }
}

public sealed record UpdateRecruiterApprovalRequest(string ApprovalStatus, string? Notes);

public sealed class AdminCompanyFilterDto : PaginationParams
{
    public string? VerificationStatus { get; set; }
}

public sealed class AdminCompanyDto
{
    public ulong CompanyId { get; init; }
    public string Name { get; init; } = string.Empty;
    public string? RegistrationNumber { get; init; }
    public string? Website { get; init; }
    public string? Industry { get; init; }
    public string? Location { get; init; }
    public string VerificationStatus { get; init; } = string.Empty;
    public string? VerificationNotes { get; init; }
    public DateTime? VerifiedAtUtc { get; init; }
    public int RecruiterCount { get; init; }
    public int JobCount { get; init; }
    public DateTime CreatedAtUtc { get; init; }
}

public sealed record UpdateCompanyVerificationRequest(string VerificationStatus, string? Notes);

public sealed class AdminDepartmentDto
{
    public ulong Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public string Code { get; init; } = string.Empty;
    public bool IsActive { get; init; }
    public int CourseCount { get; init; }
    public int StudentCount { get; init; }
}

public sealed record SaveDepartmentRequest(string Name, string Code, bool IsActive = true);

public sealed class AdminCourseDto
{
    public ulong Id { get; init; }
    public ulong DepartmentId { get; init; }
    public string DepartmentName { get; init; } = string.Empty;
    public string Name { get; init; } = string.Empty;
    public string Code { get; init; } = string.Empty;
    public string DegreeLevel { get; init; } = "UG";
    public byte DurationYears { get; init; }
    public bool IsActive { get; init; }
}

public sealed record SaveCourseRequest(
    ulong DepartmentId,
    string Name,
    string Code,
    string DegreeLevel,
    byte DurationYears,
    bool IsActive = true
);

public sealed class AdminSkillDto
{
    public ulong Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public string Category { get; init; } = "Technical";
    public bool IsActive { get; init; }
    public int StudentUsageCount { get; init; }
}

public sealed record SaveSkillRequest(string Name, string Category, bool IsActive = true);
