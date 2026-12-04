namespace CampusConnect.API.Entities;

public abstract class BaseEntity
{
    public ulong Id { get; set; }
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;
}
