using CampusConnect.API.DTOs.Recruiter;

namespace CampusConnect.API.Interfaces;

public interface IRecruiterSpRepository
{
    Task<RecruiterDashboardStatsDto> GetDashboardStatsAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<RecruiterCompanyProfileDto> GetCompanyProfileAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<RecruiterCompanyProfileDto> UpdateCompanyProfileAsync(ulong userId, UpdateRecruiterCompanyProfileRequest request, string? ipAddress, CancellationToken cancellationToken = default);
}
