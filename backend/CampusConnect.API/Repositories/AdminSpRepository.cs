using System.Data.Common;
using CampusConnect.API.DTOs.Admin;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Student;
using CampusConnect.API.Interfaces;
using MySqlConnector;

namespace CampusConnect.API.Repositories;

/// <summary>
/// Stored Procedure data-access repository for Admin operations.
/// </summary>
public sealed class AdminSpRepository(ISpReader spReader) : IAdminSpRepository
{
    public async Task<AdminDashboardStatsDto> GetDashboardStatsAsync(CancellationToken cancellationToken = default)
    {
        var result = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_GetDashboardStats",
            null,
            reader => new AdminDashboardStatsDto
            {
                TotalStudents = Convert.ToInt32(reader["TotalStudents"]),
                RegisteredCompanies = Convert.ToInt32(reader["RegisteredCompanies"]),
                PendingRecruiterApprovals = Convert.ToInt32(reader["PendingRecruiterApprovals"]),
                ActiveJobPostings = Convert.ToInt32(reader["ActiveJobPostings"]),
                TotalApplications = Convert.ToInt32(reader["TotalApplications"]),
                TotalPlacedStudents = Convert.ToInt32(reader["TotalPlacedStudents"]),
                UnplacedStudents = Convert.ToInt32(reader["UnplacedStudents"])
            },
            cancellationToken);

        return result ?? new AdminDashboardStatsDto();
    }

    public Task<PagedResult<AdminStudentDto>> GetStudentsAsync(
        AdminStudentFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Admin_GetStudents",
            [
                new MySqlParameter("p_Search", (object?)filter.Search ?? DBNull.Value),
                new MySqlParameter("p_DepartmentId", (object?)filter.DepartmentId ?? DBNull.Value),
                new MySqlParameter("p_IsActive", filter.IsActive.HasValue ? (filter.IsActive.Value ? 1 : 0) : DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            MapStudent,
            cancellationToken);

    public Task ToggleUserActiveAsync(
        ulong targetUserId,
        bool isActive,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Admin_ToggleUserActive",
            [
                new MySqlParameter("p_TargetUserId", targetUserId),
                new MySqlParameter("p_IsActive", isActive ? 1 : 0),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            cancellationToken);

    public Task<IReadOnlyList<AcademicRecordDto>> GetStudentAcademicRecordsAsync(
        ulong studentId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryAsync(
            "sp_Admin_GetStudentAcademicRecords",
            [new MySqlParameter("p_StudentId", studentId)],
            StudentSpRepository.MapAcademicRecord,
            cancellationToken);

    public async Task<AcademicRecordDto> VerifyAcademicRecordAsync(
        ulong academicRecordId,
        bool isVerified,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_VerifyAcademicRecord",
            [
                new MySqlParameter("p_AcademicRecordId", academicRecordId),
                new MySqlParameter("p_IsVerified", isVerified ? 1 : 0),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            StudentSpRepository.MapAcademicRecord,
            cancellationToken);

        return updated ?? throw new KeyNotFoundException("Academic record not found.");
    }

    public Task<PagedResult<AdminRecruiterDto>> GetRecruitersAsync(
        AdminRecruiterFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Admin_GetRecruiters",
            [
                new MySqlParameter("p_Search", (object?)filter.Search ?? DBNull.Value),
                new MySqlParameter("p_ApprovalStatus", (object?)filter.ApprovalStatus ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            MapRecruiter,
            cancellationToken);

    public async Task<AdminRecruiterDto> UpdateRecruiterApprovalAsync(
        ulong recruiterId,
        UpdateRecruiterApprovalRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_UpdateRecruiterApproval",
            [
                new MySqlParameter("p_RecruiterId", recruiterId),
                new MySqlParameter("p_ApprovalStatus", request.ApprovalStatus),
                new MySqlParameter("p_Notes", (object?)request.Notes ?? DBNull.Value),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapRecruiter,
            cancellationToken);

        return updated ?? throw new KeyNotFoundException("Recruiter record not found.");
    }

    public Task<PagedResult<AdminCompanyDto>> GetCompaniesAsync(
        AdminCompanyFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Admin_GetCompanies",
            [
                new MySqlParameter("p_Search", (object?)filter.Search ?? DBNull.Value),
                new MySqlParameter("p_VerificationStatus", (object?)filter.VerificationStatus ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            MapCompany,
            cancellationToken);

    public async Task<AdminCompanyDto> UpdateCompanyVerificationAsync(
        ulong companyId,
        UpdateCompanyVerificationRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_UpdateCompanyVerification",
            [
                new MySqlParameter("p_CompanyId", companyId),
                new MySqlParameter("p_VerificationStatus", request.VerificationStatus),
                new MySqlParameter("p_Notes", (object?)request.Notes ?? DBNull.Value),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapCompany,
            cancellationToken);

        return updated ?? throw new KeyNotFoundException("Company record not found.");
    }

    public Task<IReadOnlyList<AdminDepartmentDto>> GetDepartmentsAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryAsync("sp_Admin_GetDepartments", null, MapDepartment, cancellationToken);

    public async Task<AdminDepartmentDto> SaveDepartmentAsync(
        ulong? id,
        SaveDepartmentRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var saved = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_SaveDepartment",
            [
                new MySqlParameter("p_Id", id ?? 0UL),
                new MySqlParameter("p_Name", request.Name),
                new MySqlParameter("p_Code", request.Code),
                new MySqlParameter("p_IsActive", request.IsActive ? 1 : 0),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapDepartment,
            cancellationToken);

        return saved ?? throw new InvalidOperationException("Failed to save department.");
    }

    public Task<IReadOnlyList<AdminCourseDto>> GetCoursesAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryAsync("sp_Admin_GetCourses", null, MapCourse, cancellationToken);

    public async Task<AdminCourseDto> SaveCourseAsync(
        ulong? id,
        SaveCourseRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var saved = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_SaveCourse",
            [
                new MySqlParameter("p_Id", id ?? 0UL),
                new MySqlParameter("p_DepartmentId", request.DepartmentId),
                new MySqlParameter("p_Name", request.Name),
                new MySqlParameter("p_Code", request.Code),
                new MySqlParameter("p_DegreeLevel", request.DegreeLevel),
                new MySqlParameter("p_DurationYears", request.DurationYears),
                new MySqlParameter("p_IsActive", request.IsActive ? 1 : 0),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapCourse,
            cancellationToken);

        return saved ?? throw new InvalidOperationException("Failed to save course.");
    }

    public Task<IReadOnlyList<AdminSkillDto>> GetSkillsAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryAsync("sp_Admin_GetSkills", null, MapSkill, cancellationToken);

    public async Task<AdminSkillDto> SaveSkillAsync(
        ulong? id,
        SaveSkillRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var saved = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_SaveSkill",
            [
                new MySqlParameter("p_Id", id ?? 0UL),
                new MySqlParameter("p_Name", request.Name),
                new MySqlParameter("p_Category", request.Category),
                new MySqlParameter("p_IsActive", request.IsActive ? 1 : 0),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapSkill,
            cancellationToken);

        return saved ?? throw new InvalidOperationException("Failed to save skill.");
    }

    private Task<PagedResult<T>> QueryPagedAsync<T>(
        string procedureName,
        IReadOnlyCollection<MySqlParameter> parameters,
        PaginationParams pagination,
        Func<DbDataReader, T> map,
        CancellationToken cancellationToken) =>
        spReader.QueryMultipleAsync(
            procedureName,
            parameters,
            async (reader, ct) =>
            {
                var totalCount = 0;
                if (await reader.ReadAsync(ct))
                {
                    totalCount = Convert.ToInt32(reader["TotalCount"]);
                }

                var items = new List<T>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        items.Add(map(reader));
                    }
                }

                return new PagedResult<T>
                {
                    Items = items,
                    PageNumber = Math.Max(pagination.PageNumber, 1),
                    PageSize = pagination.PageSize,
                    TotalCount = totalCount
                };
            },
            cancellationToken);

    private static AdminStudentDto MapStudent(DbDataReader r) => new()
    {
        StudentId = Convert.ToUInt64(r["StudentId"]),
        UserId = Convert.ToUInt64(r["UserId"]),
        FullName = Convert.ToString(r["FullName"]) ?? string.Empty,
        Email = Convert.ToString(r["Email"]) ?? string.Empty,
        PhoneNumber = r["PhoneNumber"] is DBNull ? null : Convert.ToString(r["PhoneNumber"]),
        IsActive = Convert.ToBoolean(r["IsActive"]),
        RegisterNumber = r["RegisterNumber"] is DBNull ? null : Convert.ToString(r["RegisterNumber"]),
        GraduationYear = Convert.ToUInt16(r["GraduationYear"]),
        PlacementStatus = Convert.ToString(r["PlacementStatus"]) ?? "Unplaced",
        CollegeId = Convert.ToUInt64(r["CollegeId"]),
        CollegeName = Convert.ToString(r["CollegeName"]) ?? string.Empty,
        DepartmentId = Convert.ToUInt64(r["DepartmentId"]),
        DepartmentName = Convert.ToString(r["DepartmentName"]) ?? string.Empty,
        CourseId = Convert.ToUInt64(r["CourseId"]),
        CourseName = Convert.ToString(r["CourseName"]) ?? string.Empty,
        Cgpa = r["CGPA"] is DBNull ? null : Convert.ToDecimal(r["CGPA"]),
        ActiveArrears = r["ActiveArrears"] is DBNull ? null : Convert.ToUInt16(r["ActiveArrears"]),
        AcademicsVerified = Convert.ToBoolean(r["AcademicsVerified"]),
        CreatedAtUtc = Convert.ToDateTime(r["CreatedAtUtc"])
    };

    private static AdminRecruiterDto MapRecruiter(DbDataReader r) => new()
    {
        RecruiterId = Convert.ToUInt64(r["RecruiterId"]),
        UserId = Convert.ToUInt64(r["UserId"]),
        FullName = Convert.ToString(r["FullName"]) ?? string.Empty,
        OfficialEmail = Convert.ToString(r["OfficialEmail"]) ?? string.Empty,
        PhoneNumber = r["PhoneNumber"] is DBNull ? null : Convert.ToString(r["PhoneNumber"]),
        IsActive = Convert.ToBoolean(r["IsActive"]),
        Designation = Convert.ToString(r["Designation"]) ?? string.Empty,
        ApprovalStatus = Convert.ToString(r["ApprovalStatus"]) ?? "Pending",
        ApprovalNotes = r["ApprovalNotes"] is DBNull ? null : Convert.ToString(r["ApprovalNotes"]),
        ApprovedAtUtc = r["ApprovedAtUtc"] is DBNull ? null : Convert.ToDateTime(r["ApprovedAtUtc"]),
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        CompanyWebsite = r["CompanyWebsite"] is DBNull ? null : Convert.ToString(r["CompanyWebsite"]),
        CompanyVerificationStatus = Convert.ToString(r["CompanyVerificationStatus"]) ?? "Pending",
        CreatedAtUtc = Convert.ToDateTime(r["CreatedAtUtc"])
    };

    private static AdminCompanyDto MapCompany(DbDataReader r) => new()
    {
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        Name = Convert.ToString(r["Name"]) ?? string.Empty,
        RegistrationNumber = r["RegistrationNumber"] is DBNull ? null : Convert.ToString(r["RegistrationNumber"]),
        Website = r["Website"] is DBNull ? null : Convert.ToString(r["Website"]),
        Industry = r["Industry"] is DBNull ? null : Convert.ToString(r["Industry"]),
        Location = r["Location"] is DBNull ? null : Convert.ToString(r["Location"]),
        VerificationStatus = Convert.ToString(r["VerificationStatus"]) ?? "Pending",
        VerificationNotes = r["VerificationNotes"] is DBNull ? null : Convert.ToString(r["VerificationNotes"]),
        VerifiedAtUtc = r["VerifiedAtUtc"] is DBNull ? null : Convert.ToDateTime(r["VerifiedAtUtc"]),
        RecruiterCount = Convert.ToInt32(r["RecruiterCount"]),
        JobCount = Convert.ToInt32(r["JobCount"]),
        CreatedAtUtc = Convert.ToDateTime(r["CreatedAtUtc"])
    };

    private static AdminDepartmentDto MapDepartment(DbDataReader r) => new()
    {
        Id = Convert.ToUInt64(r["Id"]),
        Name = Convert.ToString(r["Name"]) ?? string.Empty,
        Code = Convert.ToString(r["Code"]) ?? string.Empty,
        IsActive = Convert.ToBoolean(r["IsActive"]),
        CourseCount = Convert.ToInt32(r["CourseCount"]),
        StudentCount = Convert.ToInt32(r["StudentCount"])
    };

    private static AdminCourseDto MapCourse(DbDataReader r) => new()
    {
        Id = Convert.ToUInt64(r["Id"]),
        DepartmentId = Convert.ToUInt64(r["DepartmentId"]),
        DepartmentName = Convert.ToString(r["DepartmentName"]) ?? string.Empty,
        Name = Convert.ToString(r["Name"]) ?? string.Empty,
        Code = Convert.ToString(r["Code"]) ?? string.Empty,
        DegreeLevel = Convert.ToString(r["DegreeLevel"]) ?? "UG",
        DurationYears = Convert.ToByte(r["DurationYears"]),
        IsActive = Convert.ToBoolean(r["IsActive"])
    };

    private static AdminSkillDto MapSkill(DbDataReader r) => new()
    {
        Id = Convert.ToUInt64(r["Id"]),
        Name = Convert.ToString(r["Name"]) ?? string.Empty,
        Category = Convert.ToString(r["Category"]) ?? "Technical",
        IsActive = Convert.ToBoolean(r["IsActive"]),
        StudentUsageCount = Convert.ToInt32(r["StudentUsageCount"])
    };
}
