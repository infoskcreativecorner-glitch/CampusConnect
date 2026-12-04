using Microsoft.EntityFrameworkCore;

namespace CampusConnect.API.Data;

public class CampusConnectDbContext(DbContextOptions<CampusConnectDbContext> options) : DbContext(options)
{
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(CampusConnectDbContext).Assembly);
    }
}
