using CampusConnect.API.DTOs.Pipeline;

namespace CampusConnect.API.Interfaces;

public interface IEligibilityService
{
    Task<EligibilityEvaluationDto> EvaluateStudentForJobAsync(
        ulong userId,
        ulong jobId,
        CancellationToken cancellationToken = default);
}
