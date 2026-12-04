using System.Data.Common;
using CampusConnect.API.DTOs.Admin;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Insights;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;
using MySqlConnector;

namespace CampusConnect.API.Repositories;

public sealed class InsightsSpRepository(ISpReader spReader) : IInsightsSpRepository
{
    public Task<NotificationPageDto> GetMyNotificationsAsync(
        ulong userId,
        PaginationParams pagination,
        CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync(
            "sp_Notifications_GetMy",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_PageNumber", pagination.PageNumber),
                new MySqlParameter("p_PageSize", pagination.PageSize)
            ],
            async (reader, ct) =>
            {
                var totalCount = 0;
                var unreadCount = 0;
                if (await reader.ReadAsync(ct))
                {
                    totalCount = Convert.ToInt32(reader["TotalCount"]);
                    unreadCount = reader["UnreadCount"] is DBNull ? 0 : Convert.ToInt32(reader["UnreadCount"]);
                }

                var items = new List<NotificationDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        items.Add(new NotificationDto
                        {
                            Id = Convert.ToUInt64(reader["Id"]),
                            Title = Convert.ToString(reader["Title"]) ?? string.Empty,
                            Message = Convert.ToString(reader["Message"]) ?? string.Empty,
                            Type = Convert.ToString(reader["Type"]) ?? "System",
                            ReferenceType = reader["ReferenceType"] is DBNull ? null : Convert.ToString(reader["ReferenceType"]),
                            ReferenceId = reader["ReferenceId"] is DBNull ? null : Convert.ToUInt64(reader["ReferenceId"]),
                            IsRead = Convert.ToBoolean(reader["IsRead"]),
                            ReadAtUtc = reader["ReadAtUtc"] is DBNull ? null : Convert.ToDateTime(reader["ReadAtUtc"]),
                            CreatedAtUtc = Convert.ToDateTime(reader["CreatedAtUtc"])
                        });
                    }
                }

                return new NotificationPageDto
                {
                    UnreadCount = unreadCount,
                    Page = new PagedResult<NotificationDto>
                    {
                        Items = items,
                        PageNumber = Math.Max(pagination.PageNumber, 1),
                        PageSize = pagination.PageSize,
                        TotalCount = totalCount
                    }
                };
            },
            cancellationToken);

    public Task MarkNotificationReadAsync(ulong userId, ulong notificationId, CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Notifications_MarkRead",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_NotificationId", notificationId)
            ],
            cancellationToken);

    public Task MarkAllNotificationsReadAsync(ulong userId, CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Notifications_MarkAllRead",
            [new MySqlParameter("p_UserId", userId)],
            cancellationToken);

    public Task<PlacementAnalyticsDto> GetPlacementAnalyticsAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync(
            "sp_Admin_GetPlacementAnalytics",
            null,
            async (reader, ct) =>
            {
                var depts = await ReadListAsync(reader, MapDepartmentStat, ct);
                var courses = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapCourseStat, ct) : [];
                var companies = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapCompanyStat, ct) : [];
                var monthly = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapMonthlyStat, ct) : [];
                var yearly = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapYearlyStat, ct) : [];
                var selection = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapSelectionStat, ct) : [];
                var jobs = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapJobStat, ct) : [];

                return new PlacementAnalyticsDto
                {
                    DepartmentPlacements = depts,
                    CoursePlacements = courses,
                    CompanyRecruitment = companies,
                    MonthlyApplications = monthly,
                    YearlyTrends = yearly,
                    SelectionBreakdown = selection,
                    JobApplicationStats = jobs
                };
            },
            cancellationToken);

    public Task<PlacementExportBundleDto> GetPlacementExportBundleAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync(
            "sp_Admin_GetPlacementExportData",
            null,
            async (reader, ct) =>
            {
                var summary = new AdminDashboardStatsDto();
                if (await reader.ReadAsync(ct))
                {
                    summary = new AdminDashboardStatsDto
                    {
                        TotalStudents = Convert.ToInt32(reader["TotalStudents"]),
                        RegisteredCompanies = Convert.ToInt32(reader["RegisteredCompanies"]),
                        PendingRecruiterApprovals = Convert.ToInt32(reader["PendingRecruiterApprovals"]),
                        ActiveJobPostings = Convert.ToInt32(reader["ActiveJobPostings"]),
                        TotalApplications = Convert.ToInt32(reader["TotalApplications"]),
                        TotalPlacedStudents = Convert.ToInt32(reader["TotalPlacedStudents"]),
                        UnplacedStudents = Convert.ToInt32(reader["UnplacedStudents"])
                    };
                }

                var depts = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapDepartmentStat, ct) : [];
                var placements = await reader.NextResultAsync(ct) ? await ReadListAsync(reader, MapPlacementExportRow, ct) : [];

                return new PlacementExportBundleDto
                {
                    Summary = summary,
                    Departments = depts,
                    Placements = placements
                };
            },
            cancellationToken);

    public Task<IReadOnlyList<SystemSettingDto>> GetSystemSettingsAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryAsync("sp_Admin_GetSystemSettings", null, MapSetting, cancellationToken);

    public async Task<SystemSettingDto> UpdateSystemSettingAsync(
        string settingKey,
        string settingValue,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_UpdateSystemSetting",
            [
                new MySqlParameter("p_SettingKey", settingKey),
                new MySqlParameter("p_SettingValue", settingValue),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapSetting,
            cancellationToken);

        return updated ?? throw new KeyNotFoundException("System setting key not found.");
    }

    private static async Task<IReadOnlyList<T>> ReadListAsync<T>(
        DbDataReader reader,
        Func<DbDataReader, T> map,
        CancellationToken ct)
    {
        var list = new List<T>();
        while (await reader.ReadAsync(ct))
        {
            list.Add(map(reader));
        }
        return list;
    }

    private static DepartmentPlacementStatDto MapDepartmentStat(DbDataReader r) => new()
    {
        DepartmentId = Convert.ToUInt64(r["DepartmentId"]),
        DepartmentName = Convert.ToString(r["DepartmentName"]) ?? string.Empty,
        DepartmentCode = Convert.ToString(r["DepartmentCode"]) ?? string.Empty,
        TotalStudents = Convert.ToInt32(r["TotalStudents"]),
        PlacedStudents = Convert.ToInt32(r["PlacedStudents"]),
        AveragePackage = Convert.ToDecimal(r["AveragePackage"]),
        HighestPackage = Convert.ToDecimal(r["HighestPackage"])
    };

    private static CoursePlacementStatDto MapCourseStat(DbDataReader r) => new()
    {
        CourseId = Convert.ToUInt64(r["CourseId"]),
        CourseName = Convert.ToString(r["CourseName"]) ?? string.Empty,
        CourseCode = Convert.ToString(r["CourseCode"]) ?? string.Empty,
        DepartmentName = Convert.ToString(r["DepartmentName"]) ?? string.Empty,
        TotalStudents = Convert.ToInt32(r["TotalStudents"]),
        PlacedStudents = Convert.ToInt32(r["PlacedStudents"])
    };

    private static CompanyRecruitmentStatDto MapCompanyStat(DbDataReader r) => new()
    {
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        TotalJobs = Convert.ToInt32(r["TotalJobs"]),
        TotalApplications = Convert.ToInt32(r["TotalApplications"]),
        SelectedCount = Convert.ToInt32(r["SelectedCount"]),
        HighestPackage = Convert.ToDecimal(r["HighestPackage"])
    };

    private static MonthlyApplicationStatDto MapMonthlyStat(DbDataReader r) => new()
    {
        MonthKey = Convert.ToString(r["MonthKey"]) ?? string.Empty,
        TotalApplications = Convert.ToInt32(r["TotalApplications"]),
        ShortlistedCount = Convert.ToInt32(r["ShortlistedCount"]),
        SelectedCount = Convert.ToInt32(r["SelectedCount"]),
        RejectedCount = Convert.ToInt32(r["RejectedCount"])
    };

    private static YearlyTrendStatDto MapYearlyStat(DbDataReader r) => new()
    {
        GraduationYear = Convert.ToUInt16(r["GraduationYear"]),
        TotalStudents = Convert.ToInt32(r["TotalStudents"]),
        PlacedStudents = Convert.ToInt32(r["PlacedStudents"]),
        TotalOffers = Convert.ToInt32(r["TotalOffers"])
    };

    private static SelectionBreakdownStatDto MapSelectionStat(DbDataReader r) => new()
    {
        Status = Convert.ToString(r["Status"]) ?? string.Empty,
        Count = Convert.ToInt32(r["Count"])
    };

    private static JobApplicationStatDto MapJobStat(DbDataReader r) => new()
    {
        JobId = Convert.ToUInt64(r["JobId"]),
        JobTitle = Convert.ToString(r["JobTitle"]) ?? string.Empty,
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        JobStatus = Convert.ToString(r["JobStatus"]) ?? string.Empty,
        OpeningsCount = Convert.ToUInt32(r["OpeningsCount"]),
        ApplicantCount = Convert.ToInt32(r["ApplicantCount"]),
        ShortlistedCount = Convert.ToInt32(r["ShortlistedCount"]),
        SelectedCount = Convert.ToInt32(r["SelectedCount"]),
        RejectedCount = Convert.ToInt32(r["RejectedCount"])
    };

    private static PlacementRecordDto MapPlacementExportRow(DbDataReader r) => new()
    {
        PlacementId = Convert.ToUInt64(r["PlacementId"]),
        ApplicationId = Convert.ToUInt64(r["ApplicationId"]),
        StudentId = Convert.ToUInt64(r["StudentId"]),
        StudentName = Convert.ToString(r["StudentName"]) ?? string.Empty,
        StudentEmail = Convert.ToString(r["StudentEmail"]) ?? string.Empty,
        DepartmentName = Convert.ToString(r["DepartmentName"]) ?? string.Empty,
        CourseName = Convert.ToString(r["CourseName"]) ?? string.Empty,
        GraduationYear = Convert.ToUInt16(r["GraduationYear"]),
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        JobId = Convert.ToUInt64(r["JobId"]),
        JobTitle = Convert.ToString(r["JobTitle"]) ?? string.Empty,
        PackageOffered = r["PackageOffered"] is DBNull ? null : Convert.ToDecimal(r["PackageOffered"]),
        Currency = Convert.ToString(r["Currency"]) ?? "INR",
        OfferDate = Convert.ToDateTime(r["OfferDate"]),
        JoiningDate = r["JoiningDate"] is DBNull ? null : Convert.ToDateTime(r["JoiningDate"]),
        OfferStatus = Convert.ToString(r["OfferStatus"]) ?? string.Empty
    };

    private static SystemSettingDto MapSetting(DbDataReader r) => new()
    {
        Id = Convert.ToUInt64(r["Id"]),
        SettingKey = Convert.ToString(r["SettingKey"]) ?? string.Empty,
        SettingValue = Convert.ToString(r["SettingValue"]) ?? string.Empty,
        ValueType = Convert.ToString(r["ValueType"]) ?? "String",
        Description = r["Description"] is DBNull ? null : Convert.ToString(r["Description"]),
        UpdatedAtUtc = Convert.ToDateTime(r["UpdatedAtUtc"])
    };
}
