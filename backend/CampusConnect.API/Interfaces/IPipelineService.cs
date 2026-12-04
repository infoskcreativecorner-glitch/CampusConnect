using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;

namespace CampusConnect.API.Interfaces;

public interface IPipelineService
{
    Task<JobSummaryDto> SaveJobAsync(ulong userId, ulong? jobId, SaveJobRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<JobSummaryDto>> GetRecruiterJobsAsync(ulong userId, RecruiterJobFilterDto filter, CancellationToken cancellationToken = default);
    Task CloseJobAsync(ulong userId, ulong jobId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<JobSummaryDto>> GetAdminJobsAsync(AdminJobFilterDto filter, CancellationToken cancellationToken = default);
    Task<JobSummaryDto> ModerateJobAsync(ulong jobId, ModerateJobRequest request, ulong actorUserId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<JobSummaryDto>> BrowseJobsAsync(ulong userId, JobBrowseFilterDto filter, CancellationToken cancellationToken = default);
    Task<JobDetailDto> GetJobDetailAsync(ulong jobId, ulong? userId, CancellationToken cancellationToken = default);
    Task<JobMetadataLookupsDto> GetJobMetadataLookupsAsync(CancellationToken cancellationToken = default);
    Task<ApplicationDto> ApplyForJobAsync(ulong userId, ApplyJobRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<PagedResult<ApplicationDto>> GetStudentApplicationsAsync(ulong userId, ApplicationFilterDto filter, CancellationToken cancellationToken = default);
    Task<ApplicationDetailDto> GetApplicationDetailAsync(ulong userId, string role, ulong? companyId, ulong applicationId, CancellationToken cancellationToken = default);
    Task<PagedResult<ApplicationDto>> GetRecruiterApplicationsAsync(ulong userId, ApplicationFilterDto filter, CancellationToken cancellationToken = default);
    Task<ApplicationDto> UpdateApplicationStatusAsync(ulong userId, ulong applicationId, UpdateApplicationStatusRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<(Stream FileStream, string FileName, string ContentType)> OpenRecruiterAuthorizedResumeAsync(ulong userId, ulong resumeId, CancellationToken cancellationToken = default);
    Task<InterviewDto> ScheduleInterviewAsync(ulong userId, ScheduleInterviewRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<InterviewDto> UpdateInterviewAsync(ulong userId, ulong interviewId, UpdateInterviewRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<InterviewDto>> GetStudentInterviewsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<InterviewDto>> GetRecruiterInterviewsAsync(ulong userId, ulong? jobId, string? status, CancellationToken cancellationToken = default);
    Task<PagedResult<ApplicationDto>> GetAdminApplicationsAsync(ApplicationFilterDto filter, CancellationToken cancellationToken = default);
    Task<PagedResult<InterviewDto>> GetAdminInterviewsAsync(string? status, PaginationParams pagination, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<PlacementRecordDto>> GetStudentPlacementsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<PagedResult<PlacementRecordDto>> GetAdminPlacementsAsync(PaginationParams pagination, CancellationToken cancellationToken = default);
}
