using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.DTOs.Student;

namespace CampusConnect.API.Interfaces;

public sealed class EligibilityContextData
{
    public ulong StudentId { get; init; }
    public ulong DepartmentId { get; init; }
    public string DepartmentName { get; init; } = string.Empty;
    public ulong CourseId { get; init; }
    public string CourseName { get; init; } = string.Empty;
    public ushort GraduationYear { get; init; }
    public ushort ExperienceMonths { get; init; }
    public string PlacementStatus { get; init; } = "Unplaced";
    public ulong? AcademicRecordId { get; init; }
    public string? QualificationLevel { get; init; }
    public decimal? CurrentCgpa { get; init; }
    public ushort? ActiveArrears { get; init; }
    public bool AcademicsVerified { get; init; }
    public bool RequireVerifiedAcademics { get; init; }
    public bool AllowMultipleOffers { get; init; }
    public IReadOnlyList<ulong> StudentSkillIds { get; init; } = [];
    public JobSummaryDto? Job { get; init; }
    public IReadOnlyList<ProgramRuleDto> ProgramRules { get; init; } = [];
    public IReadOnlyList<SkillRuleDto> SkillRules { get; init; } = [];
}

public interface IPipelineSpRepository
{
    Task<JobSummaryDto> SaveJobAsync(ulong userId, ulong? jobId, SaveJobRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<JobSummaryDto>> GetRecruiterJobsAsync(ulong userId, RecruiterJobFilterDto filter, CancellationToken cancellationToken = default);
    Task CloseJobAsync(ulong userId, ulong jobId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<JobSummaryDto>> GetAdminJobsAsync(AdminJobFilterDto filter, CancellationToken cancellationToken = default);
    Task<JobSummaryDto> ModerateJobAsync(ulong jobId, ModerateJobRequest request, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<JobSummaryDto>> BrowseJobsAsync(ulong userId, JobBrowseFilterDto filter, CancellationToken cancellationToken = default);
    Task<JobDetailDto?> GetJobDetailAsync(ulong jobId, ulong? userId, CancellationToken cancellationToken = default);
    Task<EligibilityContextData> GetEligibilityContextAsync(ulong userId, ulong jobId, CancellationToken cancellationToken = default);
    Task<ApplicationDto> CreateApplicationAsync(ulong userId, ApplyJobRequest request, bool isEligible, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<ApplicationDto>> GetStudentApplicationsAsync(ulong userId, ApplicationFilterDto filter, CancellationToken cancellationToken = default);
    Task<ApplicationDetailDto?> GetApplicationDetailAsync(ulong applicationId, CancellationToken cancellationToken = default);
    Task<PagedResult<ApplicationDto>> GetRecruiterApplicationsAsync(ulong userId, ApplicationFilterDto filter, CancellationToken cancellationToken = default);
    Task<ApplicationDto> UpdateApplicationStatusAsync(ulong userId, ulong applicationId, UpdateApplicationStatusRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<ResumeFileDownloadDto?> GetRecruiterResumeForDownloadAsync(ulong userId, ulong resumeId, CancellationToken cancellationToken = default);
    Task<InterviewDto> ScheduleInterviewAsync(ulong userId, ScheduleInterviewRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<InterviewDto> UpdateInterviewAsync(ulong userId, ulong interviewId, UpdateInterviewRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<InterviewDto>> GetStudentInterviewsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<InterviewDto>> GetRecruiterInterviewsAsync(ulong userId, ulong? jobId, string? status, CancellationToken cancellationToken = default);
    Task<PagedResult<ApplicationDto>> GetAdminApplicationsAsync(ApplicationFilterDto filter, CancellationToken cancellationToken = default);
    Task<PagedResult<InterviewDto>> GetAdminInterviewsAsync(string? status, PaginationParams pagination, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<PlacementRecordDto>> GetStudentPlacementsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<PagedResult<PlacementRecordDto>> GetAdminPlacementsAsync(PaginationParams pagination, CancellationToken cancellationToken = default);
    Task<JobMetadataLookupsDto> GetJobMetadataLookupsAsync(CancellationToken cancellationToken = default);
}
