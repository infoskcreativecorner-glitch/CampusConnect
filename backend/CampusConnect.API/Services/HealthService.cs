using CampusConnect.API.DTOs.Health;
using CampusConnect.API.Interfaces;

namespace CampusConnect.API.Services;

public sealed class HealthService(ISpReader spReader) : IHealthService
{
    public async Task<HealthStatusDto> CheckHealthAsync(CancellationToken cancellationToken = default)
    {
        bool canConnect;
        try
        {
            var isConnected = await spReader.QuerySingleOrDefaultAsync(
                "sp_System_HealthCheck",
                null,
                reader => Convert.ToInt32(reader["IsConnected"]) == 1,
                cancellationToken);
            canConnect = isConnected;
        }
        catch
        {
            canConnect = false;
        }

        return new HealthStatusDto
        {
            Service = "CampusConnect.API",
            Status = canConnect ? "Healthy" : "Degraded",
            DatabaseStatus = canConnect ? "Connected" : "Unavailable",
            CheckedAtUtc = DateTime.UtcNow
        };
    }
}
