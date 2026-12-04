using CampusConnect.API.Data;
using CampusConnect.API.Interfaces;

namespace CampusConnect.API.Repositories;

public sealed class UnitOfWork(CampusConnectDbContext dbContext) : IUnitOfWork
{
    public Task<int> SaveChangesAsync(CancellationToken cancellationToken = default) =>
        dbContext.SaveChangesAsync(cancellationToken);
}
