using System.Data.Common;
using CampusConnect.API.Interfaces;
using MySqlConnector;

namespace CampusConnect.API.Data;

/// <summary>
/// Centralized MySQL connection factory shared across all SP and View readers.
/// </summary>
public sealed class DbConnectionFactory(IConfiguration configuration) : IDbConnectionFactory
{
    private readonly string _connectionString =
        configuration.GetConnectionString("DefaultConnection")
        ?? throw new InvalidOperationException("Connection string 'DefaultConnection' is not configured.");

    public async Task<DbConnection> CreateOpenConnectionAsync(CancellationToken cancellationToken = default)
    {
        var connection = new MySqlConnection(_connectionString);
        await connection.OpenAsync(cancellationToken);
        return connection;
    }
}
