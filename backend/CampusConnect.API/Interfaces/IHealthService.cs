using CampusConnect.API.DTOs.Health;

namespace CampusConnect.API.Interfaces;

public interface IHealthService
{
    Task<HealthStatusDto> CheckHealthAsync(CancellationToken cancellationToken = default);
}
