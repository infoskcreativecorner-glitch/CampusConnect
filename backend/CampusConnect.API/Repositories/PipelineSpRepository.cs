using System.Data.Common;
using System.Text.Json;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.DTOs.Student;
using CampusConnect.API.Interfaces;
using MySqlConnector;

namespace CampusConnect.API.Repositories;

/// <summary>
/// Stored Procedure repository for Jobs, Eligibility, Applications, Interviews & Placements.
/// </summary>
public sealed class PipelineSpRepository(ISpReader spReader) : IPipelineSpRepository
{
    private static readonly JsonSerializerOptions CamelJson = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase
    };

    public async Task<JobSummaryDto> SaveJobAsync(
        ulong userId,
        ulong? jobId,
        SaveJobRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var programRulesJson = JsonSerializer.Serialize(
            request.ProgramRules.Select(r => new
            {
                departmentId = r.DepartmentId,
                courseId = r.CourseId,
                isMandatory = r.IsMandatory ? 1 : 0
            }),
            CamelJson);

        var skillRulesJson = JsonSerializer.Serialize(
            request.SkillRules.Select(s => new
            {
                skillId = s.SkillId,
                isMandatory = s.IsMandatory ? 1 : 0
            }),
            CamelJson);

        var saved = await spReader.QuerySingleOrDefaultAsync(
            "sp_Recruiter_SaveJob",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_JobId", jobId ?? 0UL),
                new MySqlParameter("p_Title", request.Title),
                new MySqlParameter("p_Description", request.Description),
                new MySqlParameter("p_JobType", request.JobType),
                new MySqlParameter("p_WorkMode", request.WorkMode),
                new MySqlParameter("p_Location", request.Location),
                new MySqlParameter("p_SalaryMin", (object?)request.SalaryMin ?? DBNull.Value),
                new MySqlParameter("p_SalaryMax", (object?)request.SalaryMax ?? DBNull.Value),
                new MySqlParameter("p_Currency", request.Currency),
                new MySqlParameter("p_OpeningsCount", request.OpeningsCount),
                new MySqlParameter("p_ApplicationDeadlineUtc", request.ApplicationDeadlineUtc.ToUniversalTime()),
                new MySqlParameter("p_SaveAsDraft", request.SaveAsDraft ? 1 : 0),
                new MySqlParameter("p_MinCGPA", (object?)request.MinCgpa ?? DBNull.Value),
                new MySqlParameter("p_IsCgpaMandatory", request.IsCgpaMandatory ? 1 : 0),
                new MySqlParameter("p_MaxActiveArrears", (object?)request.MaxActiveArrears ?? DBNull.Value),
                new MySqlParameter("p_IsArrearsMandatory", request.IsArrearsMandatory ? 1 : 0),
                new MySqlParameter("p_TargetGraduationYear", (object?)request.TargetGraduationYear ?? DBNull.Value),
                new MySqlParameter("p_IsGraduationYearMandatory", request.IsGraduationYearMandatory ? 1 : 0),
                new MySqlParameter("p_MinExperienceMonths", request.MinExperienceMonths),
                new MySqlParameter("p_IsExperienceMandatory", request.IsExperienceMandatory ? 1 : 0),
                new MySqlParameter("p_EnforceStrictEligibility", request.EnforceStrictEligibility ? 1 : 0),
                new MySqlParameter("p_ProgramRulesJson", programRulesJson),
                new MySqlParameter("p_SkillRulesJson", skillRulesJson),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            r => MapJobSummary(r),
            cancellationToken);

        return saved ?? throw new InvalidOperationException("Failed to save job posting.");
    }

    public Task<PagedResult<JobSummaryDto>> GetRecruiterJobsAsync(
        ulong userId,
        RecruiterJobFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Recruiter_GetJobs",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_Status", (object?)filter.Status ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            r => MapJobSummary(r),
            cancellationToken);

    public Task CloseJobAsync(ulong userId, ulong jobId, string? ipAddress, CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Recruiter_CloseJob",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_JobId", jobId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            cancellationToken);

    public Task<PagedResult<JobSummaryDto>> GetAdminJobsAsync(
        AdminJobFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Admin_GetJobs",
            [
                new MySqlParameter("p_Search", (object?)filter.Search ?? DBNull.Value),
                new MySqlParameter("p_Status", (object?)filter.Status ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            r => MapJobSummary(r),
            cancellationToken);

    public async Task<JobSummaryDto> ModerateJobAsync(
        ulong jobId,
        ModerateJobRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await spReader.QuerySingleOrDefaultAsync(
            "sp_Admin_ModerateJob",
            [
                new MySqlParameter("p_JobId", jobId),
                new MySqlParameter("p_Decision", request.Decision),
                new MySqlParameter("p_Notes", (object?)request.Notes ?? DBNull.Value),
                new MySqlParameter("p_ActorUserId", actorUserId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            r => MapJobSummary(r),
            cancellationToken);

        return updated ?? throw new KeyNotFoundException("Job posting not found.");
    }

    public Task<PagedResult<JobSummaryDto>> BrowseJobsAsync(
        ulong userId,
        JobBrowseFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Student_BrowseJobs",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_Search", (object?)filter.Search ?? DBNull.Value),
                new MySqlParameter("p_JobType", (object?)filter.JobType ?? DBNull.Value),
                new MySqlParameter("p_WorkMode", (object?)filter.WorkMode ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            r => MapJobSummary(r, includeStudentMatch: true),
            cancellationToken);

    public Task<JobDetailDto?> GetJobDetailAsync(
        ulong jobId,
        ulong? userId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync<JobDetailDto?>(
            "sp_Jobs_GetDetail",
            [
                new MySqlParameter("p_JobId", jobId),
                new MySqlParameter("p_UserId", (object?)userId ?? DBNull.Value)
            ],
            async (reader, ct) =>
            {
                if (!await reader.ReadAsync(ct)) return null;
                var job = MapJobSummary(reader, includeHasApplied: true);

                var programs = new List<ProgramRuleDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        programs.Add(MapProgramRule(reader));
                    }
                }

                var skills = new List<SkillRuleDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        skills.Add(MapSkillRule(reader));
                    }
                }

                return new JobDetailDto
                {
                    Job = job,
                    EligiblePrograms = programs,
                    RequiredSkills = skills
                };
            },
            cancellationToken);

    public Task<EligibilityContextData> GetEligibilityContextAsync(
        ulong userId,
        ulong jobId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync(
            "sp_Eligibility_GetContext",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_JobId", jobId)
            ],
            async (reader, ct) =>
            {
                if (!await reader.ReadAsync(ct))
                    throw new KeyNotFoundException("Student profile not found.");

                var studentId = Convert.ToUInt64(reader["StudentId"]);
                var departmentId = Convert.ToUInt64(reader["DepartmentId"]);
                var departmentName = Convert.ToString(reader["DepartmentName"]) ?? string.Empty;
                var courseId = Convert.ToUInt64(reader["CourseId"]);
                var courseName = Convert.ToString(reader["CourseName"]) ?? string.Empty;
                var graduationYear = Convert.ToUInt16(reader["GraduationYear"]);
                var experienceMonths = Convert.ToUInt16(reader["ExperienceMonths"]);
                var placementStatus = Convert.ToString(reader["PlacementStatus"]) ?? "Unplaced";
                var academicRecordId = reader["AcademicRecordId"] is DBNull ? (ulong?)null : Convert.ToUInt64(reader["AcademicRecordId"]);
                var qualificationLevel = reader["QualificationLevel"] is DBNull ? null : Convert.ToString(reader["QualificationLevel"]);
                var currentCgpa = reader["CGPA"] is DBNull ? (decimal?)null : Convert.ToDecimal(reader["CGPA"]);
                var activeArrears = reader["ActiveArrears"] is DBNull ? (ushort?)null : Convert.ToUInt16(reader["ActiveArrears"]);
                var academicsVerified = Convert.ToBoolean(reader["AcademicsVerified"]);
                var requireVerified = string.Equals(Convert.ToString(reader["RequireVerifiedAcademics"]), "true", StringComparison.OrdinalIgnoreCase);
                var allowMultiple = string.Equals(Convert.ToString(reader["AllowMultipleOffers"]), "true", StringComparison.OrdinalIgnoreCase);

                var studentSkillIds = new List<ulong>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        studentSkillIds.Add(Convert.ToUInt64(reader["SkillId"]));
                    }
                }

                JobSummaryDto? job = null;
                if (await reader.NextResultAsync(ct) && await reader.ReadAsync(ct))
                {
                    job = MapJobSummary(reader);
                }

                var programRules = new List<ProgramRuleDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        programRules.Add(MapProgramRule(reader));
                    }
                }

                var skillRules = new List<SkillRuleDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        skillRules.Add(MapSkillRule(reader));
                    }
                }

                return new EligibilityContextData
                {
                    StudentId = studentId,
                    DepartmentId = departmentId,
                    DepartmentName = departmentName,
                    CourseId = courseId,
                    CourseName = courseName,
                    GraduationYear = graduationYear,
                    ExperienceMonths = experienceMonths,
                    PlacementStatus = placementStatus,
                    AcademicRecordId = academicRecordId,
                    QualificationLevel = qualificationLevel,
                    CurrentCgpa = currentCgpa,
                    ActiveArrears = activeArrears,
                    AcademicsVerified = academicsVerified,
                    RequireVerifiedAcademics = requireVerified,
                    AllowMultipleOffers = allowMultiple,
                    StudentSkillIds = studentSkillIds,
                    Job = job,
                    ProgramRules = programRules,
                    SkillRules = skillRules
                };
            },
            cancellationToken);

    public async Task<ApplicationDto> CreateApplicationAsync(
        ulong userId,
        ApplyJobRequest request,
        bool isEligible,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var created = await spReader.QuerySingleOrDefaultAsync(
            "sp_Applications_Create",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_JobId", request.JobId),
                new MySqlParameter("p_ResumeId", request.ResumeId),
                new MySqlParameter("p_IsEligible", isEligible ? 1 : 0),
                new MySqlParameter("p_CoverNote", (object?)request.CoverNote ?? DBNull.Value),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapApplication,
            cancellationToken);

        return created ?? throw new InvalidOperationException("Failed to create application.");
    }

    public Task<PagedResult<ApplicationDto>> GetStudentApplicationsAsync(
        ulong userId,
        ApplicationFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Student_GetApplications",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_Status", (object?)filter.Status ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            MapApplication,
            cancellationToken);

    public Task<ApplicationDetailDto?> GetApplicationDetailAsync(
        ulong applicationId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync<ApplicationDetailDto?>(
            "sp_Applications_GetDetail",
            [new MySqlParameter("p_ApplicationId", applicationId)],
            async (reader, ct) =>
            {
                if (!await reader.ReadAsync(ct)) return null;
                var app = MapApplication(reader);

                var history = new List<ApplicationStatusHistoryDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        history.Add(new ApplicationStatusHistoryDto
                        {
                            Id = Convert.ToUInt64(reader["Id"]),
                            FromStatus = reader["FromStatus"] is DBNull ? null : Convert.ToString(reader["FromStatus"]),
                            ToStatus = Convert.ToString(reader["ToStatus"]) ?? string.Empty,
                            ChangedByName = Convert.ToString(reader["ChangedByName"]) ?? string.Empty,
                            Remarks = reader["Remarks"] is DBNull ? null : Convert.ToString(reader["Remarks"]),
                            ChangedAtUtc = Convert.ToDateTime(reader["ChangedAtUtc"])
                        });
                    }
                }

                var interviews = new List<InterviewDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        interviews.Add(MapInterview(reader));
                    }
                }

                return new ApplicationDetailDto
                {
                    Application = app,
                    History = history,
                    Interviews = interviews
                };
            },
            cancellationToken);

    public Task<PagedResult<ApplicationDto>> GetRecruiterApplicationsAsync(
        ulong userId,
        ApplicationFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Recruiter_GetApplications",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_JobId", (object?)filter.JobId ?? DBNull.Value),
                new MySqlParameter("p_Status", (object?)filter.Status ?? DBNull.Value),
                new MySqlParameter("p_Search", (object?)filter.Search ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            MapApplication,
            cancellationToken);

    public async Task<ApplicationDto> UpdateApplicationStatusAsync(
        ulong userId,
        ulong applicationId,
        UpdateApplicationStatusRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await spReader.QuerySingleOrDefaultAsync(
            "sp_Recruiter_UpdateApplicationStatus",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_ApplicationId", applicationId),
                new MySqlParameter("p_NewStatus", request.NewStatus),
                new MySqlParameter("p_Remarks", (object?)request.Remarks ?? DBNull.Value),
                new MySqlParameter("p_RejectionReason", (object?)request.RejectionReason ?? DBNull.Value),
                new MySqlParameter("p_PackageOffered", (object?)request.PackageOffered ?? DBNull.Value),
                new MySqlParameter("p_OfferDate", request.OfferDate.HasValue ? request.OfferDate.Value.Date : DBNull.Value),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapApplication,
            cancellationToken);

        return updated ?? throw new KeyNotFoundException("Application not found.");
    }

    public Task<ResumeFileDownloadDto?> GetRecruiterResumeForDownloadAsync(
        ulong userId,
        ulong resumeId,
        CancellationToken cancellationToken = default) =>
        spReader.QuerySingleOrDefaultAsync(
            "sp_Recruiter_GetResumeForApplication",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_ResumeId", resumeId)
            ],
            reader => new ResumeFileDownloadDto
            {
                Id = Convert.ToUInt64(reader["Id"]),
                OwnerUserId = Convert.ToUInt64(reader["OwnerUserId"]),
                OriginalFileName = Convert.ToString(reader["OriginalFileName"]) ?? "resume.pdf",
                StoragePath = Convert.ToString(reader["StoragePath"]) ?? string.Empty,
                ContentType = Convert.ToString(reader["ContentType"]) ?? "application/pdf"
            },
            cancellationToken);

    public async Task<InterviewDto> ScheduleInterviewAsync(
        ulong userId,
        ScheduleInterviewRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var created = await spReader.QuerySingleOrDefaultAsync(
            "sp_Interviews_Schedule",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_ApplicationId", request.ApplicationId),
                new MySqlParameter("p_RoundName", request.RoundName),
                new MySqlParameter("p_ScheduledAtUtc", request.ScheduledAtUtc.ToUniversalTime()),
                new MySqlParameter("p_DurationMinutes", request.DurationMinutes),
                new MySqlParameter("p_Mode", request.Mode),
                new MySqlParameter("p_MeetingLinkOrVenue", request.MeetingLinkOrVenue),
                new MySqlParameter("p_Instructions", (object?)request.Instructions ?? DBNull.Value),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapInterview,
            cancellationToken);

        return created ?? throw new InvalidOperationException("Failed to schedule interview.");
    }

    public async Task<InterviewDto> UpdateInterviewAsync(
        ulong userId,
        ulong interviewId,
        UpdateInterviewRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await spReader.QuerySingleOrDefaultAsync(
            "sp_Interviews_Update",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_InterviewId", interviewId),
                new MySqlParameter("p_ScheduledAtUtc", request.ScheduledAtUtc.HasValue ? request.ScheduledAtUtc.Value.ToUniversalTime() : DBNull.Value),
                new MySqlParameter("p_DurationMinutes", (object?)request.DurationMinutes ?? DBNull.Value),
                new MySqlParameter("p_Mode", (object?)request.Mode ?? DBNull.Value),
                new MySqlParameter("p_MeetingLinkOrVenue", (object?)request.MeetingLinkOrVenue ?? DBNull.Value),
                new MySqlParameter("p_Instructions", (object?)request.Instructions ?? DBNull.Value),
                new MySqlParameter("p_Status", (object?)request.Status ?? DBNull.Value),
                new MySqlParameter("p_Feedback", (object?)request.Feedback ?? DBNull.Value),
                new MySqlParameter("p_Result", (object?)request.Result ?? DBNull.Value),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapInterview,
            cancellationToken);

        return updated ?? throw new KeyNotFoundException("Interview not found.");
    }

    public Task<IReadOnlyList<InterviewDto>> GetStudentInterviewsAsync(ulong userId, CancellationToken cancellationToken = default) =>
        spReader.QueryAsync("sp_Student_GetInterviews", [new MySqlParameter("p_UserId", userId)], MapInterview, cancellationToken);

    public Task<IReadOnlyList<InterviewDto>> GetRecruiterInterviewsAsync(
        ulong userId,
        ulong? jobId,
        string? status,
        CancellationToken cancellationToken = default) =>
        spReader.QueryAsync(
            "sp_Recruiter_GetInterviews",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_JobId", (object?)jobId ?? DBNull.Value),
                new MySqlParameter("p_Status", (object?)status ?? DBNull.Value)
            ],
            MapInterview,
            cancellationToken);

    public Task<PagedResult<ApplicationDto>> GetAdminApplicationsAsync(
        ApplicationFilterDto filter,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Admin_GetApplications",
            [
                new MySqlParameter("p_Search", (object?)filter.Search ?? DBNull.Value),
                new MySqlParameter("p_Status", (object?)filter.Status ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", filter.PageNumber),
                new MySqlParameter("p_PageSize", filter.PageSize)
            ],
            filter,
            MapApplication,
            cancellationToken);

    public Task<PagedResult<InterviewDto>> GetAdminInterviewsAsync(
        string? status,
        PaginationParams pagination,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Admin_GetInterviews",
            [
                new MySqlParameter("p_Status", (object?)status ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", pagination.PageNumber),
                new MySqlParameter("p_PageSize", pagination.PageSize)
            ],
            pagination,
            MapInterview,
            cancellationToken);

    public Task<IReadOnlyList<PlacementRecordDto>> GetStudentPlacementsAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        spReader.QueryAsync("sp_Student_GetPlacements", [new MySqlParameter("p_UserId", userId)], MapPlacement, cancellationToken);

    public Task<PagedResult<PlacementRecordDto>> GetAdminPlacementsAsync(
        PaginationParams pagination,
        CancellationToken cancellationToken = default) =>
        QueryPagedAsync(
            "sp_Admin_GetPlacements",
            [
                new MySqlParameter("p_Search", (object?)pagination.Search ?? DBNull.Value),
                new MySqlParameter("p_PageNumber", pagination.PageNumber),
                new MySqlParameter("p_PageSize", pagination.PageSize)
            ],
            pagination,
            MapPlacement,
            cancellationToken);

    public Task<JobMetadataLookupsDto> GetJobMetadataLookupsAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync(
            "sp_Master_GetJobMetadataLookups",
            null,
            async (reader, ct) =>
            {
                var depts = new List<LookupItemDto>();
                while (await reader.ReadAsync(ct))
                {
                    depts.Add(new LookupItemDto(
                        Convert.ToUInt64(reader["Id"]),
                        Convert.ToString(reader["Name"]) ?? string.Empty,
                        Convert.ToString(reader["Code"]) ?? string.Empty));
                }

                var courses = new List<CourseLookupDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        courses.Add(new CourseLookupDto(
                            Convert.ToUInt64(reader["Id"]),
                            Convert.ToUInt64(reader["DepartmentId"]),
                            Convert.ToString(reader["Name"]) ?? string.Empty,
                            Convert.ToString(reader["Code"]) ?? string.Empty));
                    }
                }

                var skills = new List<SkillLookupDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        skills.Add(new SkillLookupDto(
                            Convert.ToUInt64(reader["Id"]),
                            Convert.ToString(reader["Name"]) ?? string.Empty,
                            Convert.ToString(reader["Category"]) ?? "Technical"));
                    }
                }

                return new JobMetadataLookupsDto
                {
                    Departments = depts,
                    Courses = courses,
                    Skills = skills
                };
            },
            cancellationToken);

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

    private static JobSummaryDto MapJobSummary(DbDataReader r, bool includeStudentMatch = false, bool includeHasApplied = false) => new()
    {
        JobId = Convert.ToUInt64(r["JobId"]),
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        CompanyWebsite = r["CompanyWebsite"] is DBNull ? null : Convert.ToString(r["CompanyWebsite"]),
        CompanyIndustry = r["CompanyIndustry"] is DBNull ? null : Convert.ToString(r["CompanyIndustry"]),
        Title = Convert.ToString(r["Title"]) ?? string.Empty,
        Description = Convert.ToString(r["Description"]) ?? string.Empty,
        JobType = Convert.ToString(r["JobType"]) ?? string.Empty,
        WorkMode = Convert.ToString(r["WorkMode"]) ?? string.Empty,
        Location = Convert.ToString(r["Location"]) ?? string.Empty,
        SalaryMin = r["SalaryMin"] is DBNull ? null : Convert.ToDecimal(r["SalaryMin"]),
        SalaryMax = r["SalaryMax"] is DBNull ? null : Convert.ToDecimal(r["SalaryMax"]),
        Currency = Convert.ToString(r["Currency"]) ?? "INR",
        OpeningsCount = Convert.ToUInt32(r["OpeningsCount"]),
        ApplicationDeadlineUtc = Convert.ToDateTime(r["ApplicationDeadlineUtc"]),
        Status = Convert.ToString(r["Status"]) ?? string.Empty,
        ModerationNotes = r["ModerationNotes"] is DBNull ? null : Convert.ToString(r["ModerationNotes"]),
        MinCgpa = r["MinCGPA"] is DBNull ? null : Convert.ToDecimal(r["MinCGPA"]),
        IsCgpaMandatory = r["IsCgpaMandatory"] is DBNull || Convert.ToBoolean(r["IsCgpaMandatory"]),
        MaxActiveArrears = r["MaxActiveArrears"] is DBNull ? null : Convert.ToUInt16(r["MaxActiveArrears"]),
        IsArrearsMandatory = r["IsArrearsMandatory"] is DBNull || Convert.ToBoolean(r["IsArrearsMandatory"]),
        TargetGraduationYear = r["TargetGraduationYear"] is DBNull ? null : Convert.ToUInt16(r["TargetGraduationYear"]),
        IsGraduationYearMandatory = r["IsGraduationYearMandatory"] is DBNull || Convert.ToBoolean(r["IsGraduationYearMandatory"]),
        MinExperienceMonths = r["MinExperienceMonths"] is DBNull ? null : Convert.ToUInt16(r["MinExperienceMonths"]),
        IsExperienceMandatory = r["IsExperienceMandatory"] is not DBNull && Convert.ToBoolean(r["IsExperienceMandatory"]),
        EnforceStrictEligibility = r["EnforceStrictEligibility"] is DBNull || Convert.ToBoolean(r["EnforceStrictEligibility"]),
        ApplicantCount = Convert.ToInt32(r["ApplicantCount"]),
        HasApplied = (includeStudentMatch || includeHasApplied) && Convert.ToBoolean(r["HasApplied"]),
        MatchedSkillCount = includeStudentMatch ? Convert.ToInt32(r["MatchedSkillCount"]) : 0,
        TotalRequiredSkills = includeStudentMatch ? Convert.ToInt32(r["TotalRequiredSkills"]) : 0,
        CreatedAtUtc = Convert.ToDateTime(r["CreatedAtUtc"])
    };

    private static ProgramRuleDto MapProgramRule(DbDataReader r) => new(
        r["DepartmentId"] is DBNull ? null : Convert.ToUInt64(r["DepartmentId"]),
        r["DepartmentName"] is DBNull ? null : Convert.ToString(r["DepartmentName"]),
        r["CourseId"] is DBNull ? null : Convert.ToUInt64(r["CourseId"]),
        r["CourseName"] is DBNull ? null : Convert.ToString(r["CourseName"]),
        Convert.ToBoolean(r["IsMandatory"]));

    private static SkillRuleDto MapSkillRule(DbDataReader r) => new(
        Convert.ToUInt64(r["SkillId"]),
        Convert.ToString(r["SkillName"]),
        Convert.ToString(r["Category"]),
        Convert.ToBoolean(r["IsMandatory"]));

    private static ApplicationDto MapApplication(DbDataReader r) => new()
    {
        ApplicationId = Convert.ToUInt64(r["ApplicationId"]),
        JobId = Convert.ToUInt64(r["JobId"]),
        JobTitle = Convert.ToString(r["JobTitle"]) ?? string.Empty,
        JobType = Convert.ToString(r["JobType"]) ?? string.Empty,
        JobLocation = Convert.ToString(r["JobLocation"]) ?? string.Empty,
        SalaryMax = r["SalaryMax"] is DBNull ? null : Convert.ToDecimal(r["SalaryMax"]),
        Currency = Convert.ToString(r["Currency"]) ?? "INR",
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        StudentId = Convert.ToUInt64(r["StudentId"]),
        StudentUserId = Convert.ToUInt64(r["StudentUserId"]),
        StudentName = Convert.ToString(r["StudentName"]) ?? string.Empty,
        StudentEmail = Convert.ToString(r["StudentEmail"]) ?? string.Empty,
        StudentPhone = r["StudentPhone"] is DBNull ? null : Convert.ToString(r["StudentPhone"]),
        RegisterNumber = r["RegisterNumber"] is DBNull ? null : Convert.ToString(r["RegisterNumber"]),
        GraduationYear = Convert.ToUInt16(r["GraduationYear"]),
        DepartmentName = Convert.ToString(r["DepartmentName"]) ?? string.Empty,
        CourseName = Convert.ToString(r["CourseName"]) ?? string.Empty,
        CurrentCgpa = r["CurrentCgpa"] is DBNull ? null : Convert.ToDecimal(r["CurrentCgpa"]),
        CurrentArrears = r["CurrentArrears"] is DBNull ? null : Convert.ToUInt16(r["CurrentArrears"]),
        AcademicsVerified = Convert.ToBoolean(r["AcademicsVerified"]),
        ResumeId = Convert.ToUInt64(r["ResumeId"]),
        ResumeTitle = Convert.ToString(r["ResumeTitle"]) ?? string.Empty,
        ResumeFileName = Convert.ToString(r["ResumeFileName"]) ?? string.Empty,
        ResumeVersion = Convert.ToUInt32(r["ResumeVersion"]),
        CurrentStatus = Convert.ToString(r["CurrentStatus"]) ?? string.Empty,
        IsEligibleAtApply = Convert.ToBoolean(r["IsEligibleAtApply"]),
        CoverNote = r["CoverNote"] is DBNull ? null : Convert.ToString(r["CoverNote"]),
        RejectionReason = r["RejectionReason"] is DBNull ? null : Convert.ToString(r["RejectionReason"]),
        AppliedAtUtc = Convert.ToDateTime(r["AppliedAtUtc"]),
        UpdatedAtUtc = Convert.ToDateTime(r["UpdatedAtUtc"])
    };

    private static InterviewDto MapInterview(DbDataReader r) => new()
    {
        InterviewId = Convert.ToUInt64(r["InterviewId"]),
        ApplicationId = Convert.ToUInt64(r["ApplicationId"]),
        JobId = Convert.ToUInt64(r["JobId"]),
        JobTitle = Convert.ToString(r["JobTitle"]) ?? string.Empty,
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        StudentId = Convert.ToUInt64(r["StudentId"]),
        StudentUserId = Convert.ToUInt64(r["StudentUserId"]),
        StudentName = Convert.ToString(r["StudentName"]) ?? string.Empty,
        StudentEmail = Convert.ToString(r["StudentEmail"]) ?? string.Empty,
        RoundNumber = Convert.ToByte(r["RoundNumber"]),
        RoundName = Convert.ToString(r["RoundName"]) ?? string.Empty,
        ScheduledAtUtc = Convert.ToDateTime(r["ScheduledAtUtc"]),
        DurationMinutes = Convert.ToUInt16(r["DurationMinutes"]),
        Mode = Convert.ToString(r["Mode"]) ?? string.Empty,
        MeetingLinkOrVenue = Convert.ToString(r["MeetingLinkOrVenue"]) ?? string.Empty,
        Instructions = r["Instructions"] is DBNull ? null : Convert.ToString(r["Instructions"]),
        Status = Convert.ToString(r["Status"]) ?? string.Empty,
        Feedback = r["Feedback"] is DBNull ? null : Convert.ToString(r["Feedback"]),
        Result = Convert.ToString(r["Result"]) ?? string.Empty
    };

    private static PlacementRecordDto MapPlacement(DbDataReader r) => new()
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
}
