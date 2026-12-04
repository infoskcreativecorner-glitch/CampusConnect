using System.Data.Common;
using CampusConnect.API.DTOs.Student;
using CampusConnect.API.Interfaces;
using MySqlConnector;

namespace CampusConnect.API.Repositories;

public sealed class StudentSpRepository(ISpReader spReader) : IStudentSpRepository
{
    public async Task<StudentDashboardStatsDto> GetDashboardStatsAsync(
        ulong userId,
        CancellationToken cancellationToken = default)
    {
        var result = await spReader.QuerySingleOrDefaultAsync(
            "sp_Student_GetDashboardStats",
            [new MySqlParameter("p_UserId", userId)],
            reader => new StudentDashboardStatsDto
            {
                AvailableJobs = Convert.ToInt32(reader["AvailableJobs"]),
                TotalApplications = Convert.ToInt32(reader["TotalApplications"]),
                ShortlistedApplications = Convert.ToInt32(reader["ShortlistedApplications"]),
                UpcomingInterviews = Convert.ToInt32(reader["UpcomingInterviews"]),
                PlacementStatus = Convert.ToString(reader["PlacementStatus"]) ?? "Unplaced"
            },
            cancellationToken);

        return result ?? throw new KeyNotFoundException("Student profile not found.");
    }

    public async Task<StudentProfileDto> GetProfileAsync(
        ulong userId,
        CancellationToken cancellationToken = default)
    {
        var result = await spReader.QuerySingleOrDefaultAsync(
            "sp_Student_GetProfile",
            [new MySqlParameter("p_UserId", userId)],
            MapProfile,
            cancellationToken);

        return result ?? throw new KeyNotFoundException("Student profile not found.");
    }

    public async Task<StudentProfileDto> UpdateProfileAsync(
        ulong userId,
        UpdateStudentProfileRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var result = await spReader.QuerySingleOrDefaultAsync(
            "sp_Student_UpdateProfile",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_FullName", request.FullName),
                new MySqlParameter("p_PhoneNumber", (object?)request.PhoneNumber ?? DBNull.Value),
                new MySqlParameter("p_RegisterNumber", (object?)request.RegisterNumber ?? DBNull.Value),
                new MySqlParameter("p_Gender", (object?)request.Gender ?? DBNull.Value),
                new MySqlParameter("p_DateOfBirth", request.DateOfBirth.HasValue ? request.DateOfBirth.Value.Date : DBNull.Value),
                new MySqlParameter("p_Address", (object?)request.Address ?? DBNull.Value),
                new MySqlParameter("p_LinkedInUrl", (object?)request.LinkedInUrl ?? DBNull.Value),
                new MySqlParameter("p_GitHubUrl", (object?)request.GitHubUrl ?? DBNull.Value),
                new MySqlParameter("p_PortfolioUrl", (object?)request.PortfolioUrl ?? DBNull.Value),
                new MySqlParameter("p_ExperienceMonths", request.ExperienceMonths),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapProfile,
            cancellationToken);

        return result ?? throw new KeyNotFoundException("Student profile not found.");
    }

    public async Task<(string? PreviousPhotoUrl, StudentProfileDto Profile)> UpdateProfilePhotoAsync(
        ulong userId,
        string? profilePhotoUrl,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        return await spReader.QueryMultipleAsync(
            "sp_Student_UpdateProfilePhoto",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_ProfilePhotoUrl", (object?)profilePhotoUrl ?? DBNull.Value),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            async (reader, ct) =>
            {
                string? previousPhotoUrl = null;
                if (await reader.ReadAsync(ct))
                {
                    previousPhotoUrl = reader["PreviousProfilePhotoUrl"] is DBNull
                        ? null
                        : Convert.ToString(reader["PreviousProfilePhotoUrl"]);
                }

                StudentProfileDto? profile = null;
                if (await reader.NextResultAsync(ct) && await reader.ReadAsync(ct))
                {
                    profile = MapProfile(reader);
                }

                return (previousPhotoUrl, profile ?? throw new KeyNotFoundException("Student profile not found."));
            },
            cancellationToken);
    }

    public Task<IReadOnlyList<AcademicRecordDto>> GetAcademicRecordsAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryAsync(
            "sp_Student_GetAcademicRecords",
            [new MySqlParameter("p_UserId", userId)],
            MapAcademicRecord,
            cancellationToken);

    public async Task<AcademicRecordDto> SaveAcademicRecordAsync(
        ulong userId,
        SaveAcademicRecordRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var saved = await spReader.QuerySingleOrDefaultAsync(
            "sp_Student_SaveAcademicRecord",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_QualificationLevel", request.QualificationLevel),
                new MySqlParameter("p_InstitutionName", request.InstitutionName),
                new MySqlParameter("p_BoardOrUniversity", (object?)request.BoardOrUniversity ?? DBNull.Value),
                new MySqlParameter("p_CGPA", (object?)request.Cgpa ?? DBNull.Value),
                new MySqlParameter("p_Percentage", (object?)request.Percentage ?? DBNull.Value),
                new MySqlParameter("p_ActiveArrears", request.ActiveArrears),
                new MySqlParameter("p_TotalBacklogsHistory", request.TotalBacklogsHistory),
                new MySqlParameter("p_PassingYear", (object?)request.PassingYear ?? DBNull.Value),
                new MySqlParameter("p_IsCurrent", request.IsCurrent ? 1 : 0),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapAcademicRecord,
            cancellationToken);

        return saved ?? throw new InvalidOperationException("Failed to save academic record.");
    }

    public Task<StudentSkillsBundleDto> GetSkillsAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync(
            "sp_Student_GetSkills",
            [new MySqlParameter("p_UserId", userId)],
            async (reader, ct) =>
            {
                var mySkills = new List<StudentSkillDto>();
                while (await reader.ReadAsync(ct))
                {
                    mySkills.Add(MapStudentSkill(reader));
                }

                var available = new List<AvailableSkillDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        available.Add(new AvailableSkillDto
                        {
                            Id = Convert.ToUInt64(reader["Id"]),
                            Name = Convert.ToString(reader["Name"]) ?? string.Empty,
                            Category = Convert.ToString(reader["Category"]) ?? "Technical"
                        });
                    }
                }

                return new StudentSkillsBundleDto
                {
                    MySkills = mySkills,
                    AvailableSkills = available
                };
            },
            cancellationToken);

    public async Task<StudentSkillDto> AddSkillAsync(
        ulong userId,
        AddStudentSkillRequest request,
        CancellationToken cancellationToken = default)
    {
        var added = await spReader.QuerySingleOrDefaultAsync(
            "sp_Student_AddSkill",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_SkillId", request.SkillId),
                new MySqlParameter("p_ProficiencyLevel", request.ProficiencyLevel)
            ],
            MapStudentSkill,
            cancellationToken);

        return added ?? throw new InvalidOperationException("Failed to add skill.");
    }

    public Task RemoveSkillAsync(ulong userId, ulong skillId, CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Student_RemoveSkill",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_SkillId", skillId)
            ],
            cancellationToken);

    public Task<IReadOnlyList<ResumeDto>> GetResumesAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryAsync(
            "sp_Student_GetResumes",
            [new MySqlParameter("p_UserId", userId)],
            MapResume,
            cancellationToken);

    public async Task<ResumeDto> AddResumeAsync(
        ulong userId,
        string title,
        string originalFileName,
        string storedFileName,
        string storagePath,
        string contentType,
        long fileSizeBytes,
        bool isDefault,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var added = await spReader.QuerySingleOrDefaultAsync(
            "sp_Student_AddResume",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_Title", title),
                new MySqlParameter("p_OriginalFileName", originalFileName),
                new MySqlParameter("p_StoredFileName", storedFileName),
                new MySqlParameter("p_StoragePath", storagePath),
                new MySqlParameter("p_ContentType", contentType),
                new MySqlParameter("p_FileSizeBytes", fileSizeBytes),
                new MySqlParameter("p_IsDefault", isDefault ? 1 : 0),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapResume,
            cancellationToken);

        return added ?? throw new InvalidOperationException("Failed to save resume metadata.");
    }

    public Task SetDefaultResumeAsync(ulong userId, ulong resumeId, CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Student_SetDefaultResume",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_ResumeId", resumeId)
            ],
            cancellationToken);

    public async Task<string> DeleteResumeAsync(
        ulong userId,
        ulong resumeId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var path = await spReader.QuerySingleOrDefaultAsync(
            "sp_Student_DeleteResume",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_ResumeId", resumeId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            reader => Convert.ToString(reader["DeletedStoragePath"]) ?? string.Empty,
            cancellationToken);

        return path ?? string.Empty;
    }

    public Task<ResumeFileDownloadDto?> GetResumeForDownloadAsync(
        ulong resumeId,
        CancellationToken cancellationToken = default) =>
        spReader.QuerySingleOrDefaultAsync(
            "sp_Student_GetResumeForDownload",
            [new MySqlParameter("p_ResumeId", resumeId)],
            reader => new ResumeFileDownloadDto
            {
                Id = Convert.ToUInt64(reader["Id"]),
                OwnerUserId = Convert.ToUInt64(reader["UserId"]),
                OriginalFileName = Convert.ToString(reader["OriginalFileName"]) ?? "resume.pdf",
                StoragePath = Convert.ToString(reader["StoragePath"]) ?? string.Empty,
                ContentType = Convert.ToString(reader["ContentType"]) ?? "application/pdf"
            },
            cancellationToken);

    private static StudentProfileDto MapProfile(DbDataReader r) => new()
    {
        StudentId = Convert.ToUInt64(r["StudentId"]),
        UserId = Convert.ToUInt64(r["UserId"]),
        FullName = Convert.ToString(r["FullName"]) ?? string.Empty,
        Email = Convert.ToString(r["Email"]) ?? string.Empty,
        PhoneNumber = r["PhoneNumber"] is DBNull ? null : Convert.ToString(r["PhoneNumber"]),
        CollegeId = Convert.ToUInt64(r["CollegeId"]),
        CollegeName = Convert.ToString(r["CollegeName"]) ?? string.Empty,
        DepartmentId = Convert.ToUInt64(r["DepartmentId"]),
        DepartmentName = Convert.ToString(r["DepartmentName"]) ?? string.Empty,
        CourseId = Convert.ToUInt64(r["CourseId"]),
        CourseName = Convert.ToString(r["CourseName"]) ?? string.Empty,
        RegisterNumber = r["RegisterNumber"] is DBNull ? null : Convert.ToString(r["RegisterNumber"]),
        GraduationYear = Convert.ToUInt16(r["GraduationYear"]),
        Gender = r["Gender"] is DBNull ? null : Convert.ToString(r["Gender"]),
        DateOfBirth = r["DateOfBirth"] is DBNull ? null : Convert.ToDateTime(r["DateOfBirth"]),
        Address = r["Address"] is DBNull ? null : Convert.ToString(r["Address"]),
        LinkedInUrl = r["LinkedInUrl"] is DBNull ? null : Convert.ToString(r["LinkedInUrl"]),
        GitHubUrl = r["GitHubUrl"] is DBNull ? null : Convert.ToString(r["GitHubUrl"]),
        PortfolioUrl = r["PortfolioUrl"] is DBNull ? null : Convert.ToString(r["PortfolioUrl"]),
        ProfilePhotoUrl = HasColumn(r, "ProfilePhotoUrl") && r["ProfilePhotoUrl"] is not DBNull
            ? Convert.ToString(r["ProfilePhotoUrl"])
            : null,
        ExperienceMonths = Convert.ToUInt16(r["ExperienceMonths"]),
        PlacementStatus = Convert.ToString(r["PlacementStatus"]) ?? "Unplaced"
    };

    private static bool HasColumn(DbDataReader reader, string columnName)
    {
        for (var i = 0; i < reader.FieldCount; i++)
        {
            if (string.Equals(reader.GetName(i), columnName, StringComparison.OrdinalIgnoreCase))
            {
                return true;
            }
        }
        return false;
    }

    public static AcademicRecordDto MapAcademicRecord(DbDataReader r) => new()
    {
        Id = Convert.ToUInt64(r["Id"]),
        StudentId = Convert.ToUInt64(r["StudentId"]),
        QualificationLevel = Convert.ToString(r["QualificationLevel"]) ?? string.Empty,
        InstitutionName = Convert.ToString(r["InstitutionName"]) ?? string.Empty,
        BoardOrUniversity = r["BoardOrUniversity"] is DBNull ? null : Convert.ToString(r["BoardOrUniversity"]),
        Cgpa = r["CGPA"] is DBNull ? null : Convert.ToDecimal(r["CGPA"]),
        Percentage = r["Percentage"] is DBNull ? null : Convert.ToDecimal(r["Percentage"]),
        ActiveArrears = Convert.ToUInt16(r["ActiveArrears"]),
        TotalBacklogsHistory = Convert.ToUInt16(r["TotalBacklogsHistory"]),
        PassingYear = r["PassingYear"] is DBNull ? null : Convert.ToUInt16(r["PassingYear"]),
        IsCurrent = Convert.ToBoolean(r["IsCurrent"]),
        IsVerified = Convert.ToBoolean(r["IsVerified"]),
        VerifiedAtUtc = r["VerifiedAtUtc"] is DBNull ? null : Convert.ToDateTime(r["VerifiedAtUtc"]),
        UpdatedAtUtc = Convert.ToDateTime(r["UpdatedAtUtc"])
    };

    private static StudentSkillDto MapStudentSkill(DbDataReader r) => new()
    {
        Id = Convert.ToUInt64(r["Id"]),
        SkillId = Convert.ToUInt64(r["SkillId"]),
        SkillName = Convert.ToString(r["SkillName"]) ?? string.Empty,
        Category = Convert.ToString(r["Category"]) ?? "Technical",
        ProficiencyLevel = Convert.ToString(r["ProficiencyLevel"]) ?? "Intermediate"
    };

    private static ResumeDto MapResume(DbDataReader r) => new()
    {
        Id = Convert.ToUInt64(r["Id"]),
        StudentId = Convert.ToUInt64(r["StudentId"]),
        Title = Convert.ToString(r["Title"]) ?? string.Empty,
        OriginalFileName = Convert.ToString(r["OriginalFileName"]) ?? string.Empty,
        ContentType = Convert.ToString(r["ContentType"]) ?? "application/pdf",
        FileSizeBytes = Convert.ToUInt64(r["FileSizeBytes"]),
        VersionNumber = Convert.ToUInt32(r["VersionNumber"]),
        IsDefault = Convert.ToBoolean(r["IsDefault"]),
        UploadedAtUtc = Convert.ToDateTime(r["UploadedAtUtc"])
    };
}
