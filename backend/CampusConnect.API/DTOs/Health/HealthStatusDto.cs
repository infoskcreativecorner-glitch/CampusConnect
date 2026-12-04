namespace CampusConnect.API.DTOs.Health;

public sealed class HealthStatusDto
{
    public string Service { get; init; } = "CampusConnect.API";
    public string Status { get; init; } = "Healthy";
    public string DatabaseStatus { get; init; } = "Unknown";
    public DateTime CheckedAtUtc { get; init; } = DateTime.UtcNow;
}
