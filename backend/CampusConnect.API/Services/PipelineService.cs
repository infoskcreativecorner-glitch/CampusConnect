using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;

namespace CampusConnect.API.Services;

public sealed class PipelineService(
    IPipelineSpRepository pipelineRepository,
    IEligibilityService eligibilityService,
    IAppLogger appLogger) : IPipelineService
{
    public async Task<JobSummaryDto> SaveJobAsync(
        ulong userId,
        ulong? jobId,
        SaveJobRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var saved = await pipelineRepository.SaveJobAsync(userId, jobId, request, ipAddress, cancellationToken);
        appLogger.LogInfo("PipelineService", $"JobId={saved.JobId} saved (Status={saved.Status}) by RecruiterUser={userId}.");
        return saved;
    }

    public Task<PagedResult<JobSummaryDto>> GetRecruiterJobsAsync(
        ulong userId,
        RecruiterJobFilterDto filter,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetRecruiterJobsAsync(userId, filter, cancellationToken);

    public Task CloseJobAsync(ulong userId, ulong jobId, string? ipAddress, CancellationToken cancellationToken = default) =>
        pipelineRepository.CloseJobAsync(userId, jobId, ipAddress, cancellationToken);

    public Task<PagedResult<JobSummaryDto>> GetAdminJobsAsync(
        AdminJobFilterDto filter,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetAdminJobsAsync(filter, cancellationToken);

    public async Task<JobSummaryDto> ModerateJobAsync(
        ulong jobId,
        ModerateJobRequest request,
        ulong actorUserId,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await pipelineRepository.ModerateJobAsync(jobId, request, actorUserId, ipAddress, cancellationToken);
        appLogger.LogInfo("PipelineService", $"JobId={jobId} moderated to {request.Decision} by Admin={actorUserId}.");
        return updated;
    }

    public Task<PagedResult<JobSummaryDto>> BrowseJobsAsync(
        ulong userId,
        JobBrowseFilterDto filter,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.BrowseJobsAsync(userId, filter, cancellationToken);

    public async Task<JobDetailDto> GetJobDetailAsync(
        ulong jobId,
        ulong? userId,
        CancellationToken cancellationToken = default) =>
        await pipelineRepository.GetJobDetailAsync(jobId, userId, cancellationToken)
            ?? throw new KeyNotFoundException("Job posting not found.");

    public Task<JobMetadataLookupsDto> GetJobMetadataLookupsAsync(CancellationToken cancellationToken = default) =>
        pipelineRepository.GetJobMetadataLookupsAsync(cancellationToken);

    public async Task<ApplicationDto> ApplyForJobAsync(
        ulong userId,
        ApplyJobRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var eligibility = await eligibilityService.EvaluateStudentForJobAsync(userId, request.JobId, cancellationToken);
        if (!eligibility.CanApply)
        {
            var reason = string.Join(" ", eligibility.UnsatisfiedMandatoryConditions);
            throw new DomainBusinessException($"You do not meet mandatory eligibility criteria: {reason}");
        }

        var created = await pipelineRepository.CreateApplicationAsync(
            userId, request, eligibility.IsEligible, ipAddress, cancellationToken);
        appLogger.LogInfo("PipelineService", $"ApplicationId={created.ApplicationId} submitted for JobId={request.JobId} by UserId={userId}.");
        return created;
    }

    public Task<PagedResult<ApplicationDto>> GetStudentApplicationsAsync(
        ulong userId,
        ApplicationFilterDto filter,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetStudentApplicationsAsync(userId, filter, cancellationToken);

    public async Task<ApplicationDetailDto> GetApplicationDetailAsync(
        ulong userId,
        string role,
        ulong? companyId,
        ulong applicationId,
        CancellationToken cancellationToken = default)
    {
        var detail = await pipelineRepository.GetApplicationDetailAsync(applicationId, cancellationToken)
            ?? throw new KeyNotFoundException("Application not found.");

        if (string.Equals(role, AppRoles.Student, StringComparison.OrdinalIgnoreCase)
            && detail.Application.StudentUserId != userId)
        {
            throw new ForbiddenAccessException(CommonErrors.ForbiddenAccess);
        }

        if (string.Equals(role, AppRoles.Recruiter, StringComparison.OrdinalIgnoreCase)
            && (!companyId.HasValue || detail.Application.CompanyId != companyId.Value))
        {
            throw new ForbiddenAccessException(CommonErrors.ForbiddenAccess);
        }

        return detail;
    }

    public Task<PagedResult<ApplicationDto>> GetRecruiterApplicationsAsync(
        ulong userId,
        ApplicationFilterDto filter,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetRecruiterApplicationsAsync(userId, filter, cancellationToken);

    public async Task<ApplicationDto> UpdateApplicationStatusAsync(
        ulong userId,
        ulong applicationId,
        UpdateApplicationStatusRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var updated = await pipelineRepository.UpdateApplicationStatusAsync(
            userId, applicationId, request, ipAddress, cancellationToken);
        appLogger.LogInfo("PipelineService", $"ApplicationId={applicationId} transitioned to {request.NewStatus} by UserId={userId}.");
        return updated;
    }

    public async Task<(Stream FileStream, string FileName, string ContentType)> OpenRecruiterAuthorizedResumeAsync(
        ulong userId,
        ulong resumeId,
        CancellationToken cancellationToken = default)
    {
        var resume = await pipelineRepository.GetRecruiterResumeForDownloadAsync(userId, resumeId, cancellationToken)
            ?? throw new ForbiddenAccessException("You are not authorized to access this candidate resume.");

        if (!File.Exists(resume.StoragePath))
        {
            throw new KeyNotFoundException("Resume file is missing from private storage.");
        }

        Stream stream = new FileStream(resume.StoragePath, FileMode.Open, FileAccess.Read, FileShare.Read);
        return (stream, resume.OriginalFileName, resume.ContentType);
    }

    public async Task<InterviewDto> ScheduleInterviewAsync(
        ulong userId,
        ScheduleInterviewRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var interview = await pipelineRepository.ScheduleInterviewAsync(userId, request, ipAddress, cancellationToken);
        appLogger.LogInfo("PipelineService", $"InterviewId={interview.InterviewId} scheduled (Round {interview.RoundNumber}) by UserId={userId}.");
        return interview;
    }

    public Task<InterviewDto> UpdateInterviewAsync(
        ulong userId,
        ulong interviewId,
        UpdateInterviewRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.UpdateInterviewAsync(userId, interviewId, request, ipAddress, cancellationToken);

    public Task<IReadOnlyList<InterviewDto>> GetStudentInterviewsAsync(ulong userId, CancellationToken cancellationToken = default) =>
        pipelineRepository.GetStudentInterviewsAsync(userId, cancellationToken);

    public Task<IReadOnlyList<InterviewDto>> GetRecruiterInterviewsAsync(
        ulong userId,
        ulong? jobId,
        string? status,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetRecruiterInterviewsAsync(userId, jobId, status, cancellationToken);

    public Task<PagedResult<ApplicationDto>> GetAdminApplicationsAsync(
        ApplicationFilterDto filter,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetAdminApplicationsAsync(filter, cancellationToken);

    public Task<PagedResult<InterviewDto>> GetAdminInterviewsAsync(
        string? status,
        PaginationParams pagination,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetAdminInterviewsAsync(status, pagination, cancellationToken);

    public Task<IReadOnlyList<PlacementRecordDto>> GetStudentPlacementsAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetStudentPlacementsAsync(userId, cancellationToken);

    public Task<PagedResult<PlacementRecordDto>> GetAdminPlacementsAsync(
        PaginationParams pagination,
        CancellationToken cancellationToken = default) =>
        pipelineRepository.GetAdminPlacementsAsync(pagination, cancellationToken);
}
