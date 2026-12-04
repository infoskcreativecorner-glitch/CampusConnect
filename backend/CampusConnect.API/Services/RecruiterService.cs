using CampusConnect.API.DTOs.Recruiter;
using CampusConnect.API.Interfaces;

namespace CampusConnect.API.Services;

public sealed class RecruiterService(IRecruiterSpRepository recruiterRepository) : IRecruiterService
{
    public Task<RecruiterDashboardStatsDto> GetDashboardStatsAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        recruiterRepository.GetDashboardStatsAsync(userId, cancellationToken);

    public Task<RecruiterCompanyProfileDto> GetCompanyProfileAsync(
        ulong userId,
        CancellationToken cancellationToken = default) =>
        recruiterRepository.GetCompanyProfileAsync(userId, cancellationToken);

    public Task<RecruiterCompanyProfileDto> UpdateCompanyProfileAsync(
        ulong userId,
        UpdateRecruiterCompanyProfileRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        recruiterRepository.UpdateCompanyProfileAsync(userId, request, ipAddress, cancellationToken);
}
