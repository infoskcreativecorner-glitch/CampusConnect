using CampusConnect.API.DTOs.Admin;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;

namespace CampusConnect.API.DTOs.Insights;

public sealed class NotificationDto
{
    public ulong Id { get; init; }
    public string Title { get; init; } = string.Empty;
    public string Message { get; init; } = string.Empty;
    public string Type { get; init; } = "System";
    public string? ReferenceType { get; init; }
    public ulong? ReferenceId { get; init; }
    public bool IsRead { get; init; }
    public DateTime? ReadAtUtc { get; init; }
    public DateTime CreatedAtUtc { get; init; }
}

public sealed class NotificationPageDto
{
    public int UnreadCount { get; init; }
    public PagedResult<NotificationDto> Page { get; init; } = new();
}

public sealed class DepartmentPlacementStatDto
{
    public ulong DepartmentId { get; init; }
    public string DepartmentName { get; init; } = string.Empty;
    public string DepartmentCode { get; init; } = string.Empty;
    public int TotalStudents { get; init; }
    public int PlacedStudents { get; init; }
    public decimal AveragePackage { get; init; }
    public decimal HighestPackage { get; init; }
}

public sealed class CoursePlacementStatDto
{
    public ulong CourseId { get; init; }
    public string CourseName { get; init; } = string.Empty;
    public string CourseCode { get; init; } = string.Empty;
    public string DepartmentName { get; init; } = string.Empty;
    public int TotalStudents { get; init; }
    public int PlacedStudents { get; init; }
}

public sealed class CompanyRecruitmentStatDto
{
    public ulong CompanyId { get; init; }
    public string CompanyName { get; init; } = string.Empty;
    public int TotalJobs { get; init; }
    public int TotalApplications { get; init; }
    public int SelectedCount { get; init; }
    public decimal HighestPackage { get; init; }
}

public sealed class MonthlyApplicationStatDto
{
    public string MonthKey { get; init; } = string.Empty;
    public int TotalApplications { get; init; }
    public int ShortlistedCount { get; init; }
    public int SelectedCount { get; init; }
    public int RejectedCount { get; init; }
}

public sealed class YearlyTrendStatDto
{
    public ushort GraduationYear { get; init; }
    public int TotalStudents { get; init; }
    public int PlacedStudents { get; init; }
    public int TotalOffers { get; init; }
}

public sealed class SelectionBreakdownStatDto
{
    public string Status { get; init; } = string.Empty;
    public int Count { get; init; }
}

public sealed class JobApplicationStatDto
{
    public ulong JobId { get; init; }
    public string JobTitle { get; init; } = string.Empty;
    public string CompanyName { get; init; } = string.Empty;
    public string JobStatus { get; init; } = string.Empty;
    public uint OpeningsCount { get; init; }
    public int ApplicantCount { get; init; }
    public int ShortlistedCount { get; init; }
    public int SelectedCount { get; init; }
    public int RejectedCount { get; init; }
}

public sealed class PlacementAnalyticsDto
{
    public IReadOnlyList<DepartmentPlacementStatDto> DepartmentPlacements { get; init; } = [];
    public IReadOnlyList<CoursePlacementStatDto> CoursePlacements { get; init; } = [];
    public IReadOnlyList<CompanyRecruitmentStatDto> CompanyRecruitment { get; init; } = [];
    public IReadOnlyList<MonthlyApplicationStatDto> MonthlyApplications { get; init; } = [];
    public IReadOnlyList<YearlyTrendStatDto> YearlyTrends { get; init; } = [];
    public IReadOnlyList<SelectionBreakdownStatDto> SelectionBreakdown { get; init; } = [];
    public IReadOnlyList<JobApplicationStatDto> JobApplicationStats { get; init; } = [];
}

public sealed class PlacementExportBundleDto
{
    public AdminDashboardStatsDto Summary { get; init; } = new();
    public IReadOnlyList<DepartmentPlacementStatDto> Departments { get; init; } = [];
    public IReadOnlyList<PlacementRecordDto> Placements { get; init; } = [];
}

public sealed class SystemSettingDto
{
    public ulong Id { get; init; }
    public string SettingKey { get; init; } = string.Empty;
    public string SettingValue { get; init; } = string.Empty;
    public string ValueType { get; init; } = "String";
    public string? Description { get; init; }
    public DateTime UpdatedAtUtc { get; init; }
}

public sealed record UpdateSystemSettingRequest(string SettingValue);
