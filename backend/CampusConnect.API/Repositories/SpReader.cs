using System.Data;
using System.Data.Common;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;
using MySqlConnector;

namespace CampusConnect.API.Repositories;

/// <summary>
/// Dedicated Stored Procedure executor and reader. Services must use this
/// layer instead of embedding inline SQL queries.
/// </summary>
public sealed class SpReader(
    IDbConnectionFactory connectionFactory,
    IAppLogger appLogger) : ISpReader
{
    public async Task<IReadOnlyList<T>> QueryAsync<T>(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        Func<DbDataReader, T> map,
        CancellationToken cancellationToken = default)
    {
        try
        {
            await using var connection = await connectionFactory.CreateOpenConnectionAsync(cancellationToken);
            await using var command = CreateStoredProcedureCommand(connection, procedureName, parameters);
            await using var reader = await command.ExecuteReaderAsync(cancellationToken);

            var results = new List<T>();
            while (await reader.ReadAsync(cancellationToken))
            {
                results.Add(map(reader));
            }
            return results;
        }
        catch (MySqlException ex) when (ex.SqlState == "45000")
        {
            throw TranslateDomainSqlError(ex);
        }
        catch (Exception ex)
        {
            appLogger.LogError("SpReader", $"Stored procedure {procedureName} failed.", ex);
            throw;
        }
    }

    public async Task<T?> QuerySingleOrDefaultAsync<T>(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        Func<DbDataReader, T> map,
        CancellationToken cancellationToken = default)
    {
        var list = await QueryAsync(procedureName, parameters, map, cancellationToken);
        return list.Count > 0 ? list[0] : default;
    }

    public async Task<T> QueryMultipleAsync<T>(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        Func<DbDataReader, CancellationToken, Task<T>> readAllSets,
        CancellationToken cancellationToken = default)
    {
        try
        {
            await using var connection = await connectionFactory.CreateOpenConnectionAsync(cancellationToken);
            await using var command = CreateStoredProcedureCommand(connection, procedureName, parameters);
            await using var reader = await command.ExecuteReaderAsync(cancellationToken);

            return await readAllSets(reader, cancellationToken);
        }
        catch (MySqlException ex) when (ex.SqlState == "45000")
        {
            throw TranslateDomainSqlError(ex);
        }
        catch (Exception ex)
        {
            appLogger.LogError("SpReader", $"Stored procedure {procedureName} (multi-set) failed.", ex);
            throw;
        }
    }

    public async Task<int> ExecuteAsync(
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters,
        CancellationToken cancellationToken = default)
    {
        try
        {
            await using var connection = await connectionFactory.CreateOpenConnectionAsync(cancellationToken);
            await using var command = CreateStoredProcedureCommand(connection, procedureName, parameters);
            return await command.ExecuteNonQueryAsync(cancellationToken);
        }
        catch (MySqlException ex) when (ex.SqlState == "45000")
        {
            throw TranslateDomainSqlError(ex);
        }
        catch (Exception ex)
        {
            appLogger.LogError("SpReader", $"Stored procedure {procedureName} execution failed.", ex);
            throw;
        }
    }

    private static DbCommand CreateStoredProcedureCommand(
        DbConnection connection,
        string procedureName,
        IReadOnlyCollection<MySqlParameter>? parameters)
    {
        var command = connection.CreateCommand();
        command.CommandText = procedureName;
        command.CommandType = CommandType.StoredProcedure;

        if (parameters is not null)
        {
            foreach (var parameter in parameters)
            {
                command.Parameters.Add(parameter);
            }
        }

        return command;
    }

    private static DomainBusinessException TranslateDomainSqlError(MySqlException ex)
    {
        var raw = ex.Message;
        var colonIndex = raw.IndexOf(':');
        if (colonIndex > 0)
        {
            var code = raw[..colonIndex].Trim();
            var detail = raw[(colonIndex + 1)..].Trim();
            var statusCode = code switch
            {
                "DUPLICATE_EMAIL" or "DUPLICATE_ENTRY" => StatusCodes.Status409Conflict,
                "NOT_FOUND" => StatusCodes.Status404NotFound,
                "FORBIDDEN" => StatusCodes.Status403Forbidden,
                _ => StatusCodes.Status400BadRequest
            };
            return new DomainBusinessException(detail, statusCode);
        }

        return new DomainBusinessException(raw, StatusCodes.Status400BadRequest);
    }
}
