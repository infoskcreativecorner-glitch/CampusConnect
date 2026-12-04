using System.Data.Common;
using MySqlConnector;

namespace CampusConnect.API.Interfaces;

public interface ISpReader
{
    Task<IReadOnlyList<T>> QueryAsync<T>(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        Func<DbDataReader, T> map,
        CancellationToken cancellationToken = default);

    Task<T?> QuerySingleOrDefaultAsync<T>(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        Func<DbDataReader, T> map,
        CancellationToken cancellationToken = default);

    Task<T> QueryMultipleAsync<T>(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        Func<DbDataReader, CancellationToken, Task<T>> readAllSets,
        CancellationToken cancellationToken = default);

    Task<int> ExecuteAsync(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        CancellationToken cancellationToken = default);
}
