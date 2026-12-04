using System.Data.Common;
using CampusConnect.API.DTOs.Auth;
using CampusConnect.API.Interfaces;
using MySqlConnector;

namespace CampusConnect.API.Repositories;

/// <summary>
/// Stored Procedure data-access repository for Authentication & Registration lookups.
/// </summary>
public sealed class AuthSpRepository(ISpReader spReader) : IAuthSpRepository
{
    public Task<AuthAccountRecord?> GetUserForLoginAsync(string email, CancellationToken cancellationToken = default) =>
        spReader.QuerySingleOrDefaultAsync(
            "sp_Auth_GetUserForLogin",
            [new MySqlParameter("p_Email", email)],
            MapAccountRecord,
            cancellationToken);

    public Task<AuthAccountRecord?> GetUserByIdAsync(ulong userId, CancellationToken cancellationToken = default) =>
        spReader.QuerySingleOrDefaultAsync(
            "sp_Auth_GetUserById",
            [new MySqlParameter("p_UserId", userId)],
            MapAccountRecord,
            cancellationToken);

    public async Task<AuthAccountRecord> RegisterStudentAsync(
        RegisterStudentRequest request,
        string passwordHash,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var record = await spReader.QuerySingleOrDefaultAsync(
            "sp_Auth_RegisterStudent",
            [
                new MySqlParameter("p_FullName", request.FullName),
                new MySqlParameter("p_Email", request.Email),
                new MySqlParameter("p_PasswordHash", passwordHash),
                new MySqlParameter("p_PhoneNumber", request.PhoneNumber),
                new MySqlParameter("p_CollegeId", request.CollegeId),
                new MySqlParameter("p_DepartmentId", request.DepartmentId),
                new MySqlParameter("p_CourseId", request.CourseId),
                new MySqlParameter("p_GraduationYear", request.GraduationYear),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapAccountRecord,
            cancellationToken);

        return record ?? throw new InvalidOperationException("Student registration failed to return account record.");
    }

    public async Task<AuthAccountRecord> RegisterRecruiterAsync(
        RegisterRecruiterRequest request,
        string passwordHash,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var record = await spReader.QuerySingleOrDefaultAsync(
            "sp_Auth_RegisterRecruiter",
            [
                new MySqlParameter("p_RecruiterName", request.RecruiterName),
                new MySqlParameter("p_OfficialEmail", request.OfficialEmail),
                new MySqlParameter("p_PasswordHash", passwordHash),
                new MySqlParameter("p_Phone", request.Phone),
                new MySqlParameter("p_CompanyName", request.CompanyName),
                new MySqlParameter("p_Designation", request.Designation),
                new MySqlParameter("p_CompanyWebsite", request.CompanyWebsite),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapAccountRecord,
            cancellationToken);

        return record ?? throw new InvalidOperationException("Recruiter registration failed to return account record.");
    }

    public Task UpdateLastLoginAsync(ulong userId, string? ipAddress, CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Auth_UpdateLastLogin",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            cancellationToken);

    public Task SaveRefreshTokenAsync(
        ulong userId,
        string tokenHash,
        DateTime expiresAtUtc,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Auth_SaveRefreshToken",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_TokenHash", tokenHash),
                new MySqlParameter("p_ExpiresAtUtc", expiresAtUtc),
                new MySqlParameter("p_CreatedByIp", (object?)ipAddress ?? DBNull.Value)
            ],
            cancellationToken);

    public Task<RefreshTokenRecord?> GetRefreshTokenAsync(string tokenHash, CancellationToken cancellationToken = default) =>
        spReader.QuerySingleOrDefaultAsync(
            "sp_Auth_GetRefreshToken",
            [new MySqlParameter("p_TokenHash", tokenHash)],
            reader => new RefreshTokenRecord
            {
                RefreshTokenId = Convert.ToUInt64(reader["RefreshTokenId"]),
                UserId = Convert.ToUInt64(reader["UserId"]),
                TokenHash = Convert.ToString(reader["TokenHash"]) ?? string.Empty,
                ExpiresAtUtc = Convert.ToDateTime(reader["ExpiresAtUtc"]),
                RevokedAtUtc = reader["RevokedAtUtc"] is DBNull ? null : Convert.ToDateTime(reader["RevokedAtUtc"]),
                Email = Convert.ToString(reader["Email"]) ?? string.Empty,
                FullName = Convert.ToString(reader["FullName"]) ?? string.Empty,
                Role = Convert.ToString(reader["Role"]) ?? string.Empty,
                IsActive = Convert.ToBoolean(reader["IsActive"]),
                RecruiterApprovalStatus = reader["RecruiterApprovalStatus"] is DBNull ? null : Convert.ToString(reader["RecruiterApprovalStatus"])
            },
            cancellationToken);

    public Task RevokeRefreshTokenAsync(
        string tokenHash,
        string? replacedByTokenHash,
        CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Auth_RevokeRefreshToken",
            [
                new MySqlParameter("p_TokenHash", tokenHash),
                new MySqlParameter("p_ReplacedByTokenHash", (object?)replacedByTokenHash ?? DBNull.Value)
            ],
            cancellationToken);

    public Task RevokeAllUserTokensAsync(ulong userId, string? ipAddress, CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Auth_RevokeAllUserTokens",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            cancellationToken);

    public Task<ulong?> SetPasswordResetTokenAsync(
        string email,
        string resetTokenHash,
        DateTime expiresAtUtc,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        spReader.QuerySingleOrDefaultAsync<ulong?>(
            "sp_Auth_SetPasswordResetToken",
            [
                new MySqlParameter("p_Email", email),
                new MySqlParameter("p_ResetTokenHash", resetTokenHash),
                new MySqlParameter("p_ExpiresAtUtc", expiresAtUtc),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            reader => reader["UserId"] is DBNull ? null : Convert.ToUInt64(reader["UserId"]),
            cancellationToken);

    public Task ResetPasswordAsync(
        string resetTokenHash,
        string newPasswordHash,
        string? ipAddress,
        CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Auth_ResetPassword",
            [
                new MySqlParameter("p_ResetTokenHash", resetTokenHash),
                new MySqlParameter("p_NewPasswordHash", newPasswordHash),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            cancellationToken);

    public Task SeedAdminUserAsync(
        string fullName,
        string email,
        string passwordHash,
        string phoneNumber,
        CancellationToken cancellationToken = default) =>
        spReader.ExecuteAsync(
            "sp_Auth_SeedAdminUser",
            [
                new MySqlParameter("p_FullName", fullName),
                new MySqlParameter("p_Email", email),
                new MySqlParameter("p_PasswordHash", passwordHash),
                new MySqlParameter("p_PhoneNumber", phoneNumber)
            ],
            cancellationToken);

    public Task<RegistrationOptionsDto> GetRegistrationOptionsAsync(CancellationToken cancellationToken = default) =>
        spReader.QueryMultipleAsync(
            "sp_Master_GetRegistrationOptions",
            null,
            async (reader, ct) =>
            {
                var colleges = new List<CollegeOptionDto>();
                while (await reader.ReadAsync(ct))
                {
                    colleges.Add(new CollegeOptionDto(
                        Convert.ToUInt64(reader["Id"]),
                        Convert.ToString(reader["Name"]) ?? string.Empty,
                        Convert.ToString(reader["Code"]) ?? string.Empty,
                        reader["City"] is DBNull ? null : Convert.ToString(reader["City"]),
                        reader["State"] is DBNull ? null : Convert.ToString(reader["State"])));
                }

                var departments = new List<DepartmentOptionDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        departments.Add(new DepartmentOptionDto(
                            Convert.ToUInt64(reader["Id"]),
                            Convert.ToString(reader["Name"]) ?? string.Empty,
                            Convert.ToString(reader["Code"]) ?? string.Empty));
                    }
                }

                var courses = new List<CourseOptionDto>();
                if (await reader.NextResultAsync(ct))
                {
                    while (await reader.ReadAsync(ct))
                    {
                        courses.Add(new CourseOptionDto(
                            Convert.ToUInt64(reader["Id"]),
                            Convert.ToUInt64(reader["DepartmentId"]),
                            Convert.ToString(reader["Name"]) ?? string.Empty,
                            Convert.ToString(reader["Code"]) ?? string.Empty,
                            Convert.ToString(reader["DegreeLevel"]) ?? "UG",
                            Convert.ToByte(reader["DurationYears"])));
                    }
                }

                return new RegistrationOptionsDto
                {
                    Colleges = colleges,
                    Departments = departments,
                    Courses = courses
                };
            },
            cancellationToken);

    private static AuthAccountRecord MapAccountRecord(DbDataReader reader) => new()
    {
        UserId = Convert.ToUInt64(reader["UserId"]),
        Email = Convert.ToString(reader["Email"]) ?? string.Empty,
        PasswordHash = Convert.ToString(reader["PasswordHash"]) ?? string.Empty,
        FullName = Convert.ToString(reader["FullName"]) ?? string.Empty,
        PhoneNumber = reader["PhoneNumber"] is DBNull ? null : Convert.ToString(reader["PhoneNumber"]),
        Role = Convert.ToString(reader["Role"]) ?? string.Empty,
        IsActive = Convert.ToBoolean(reader["IsActive"]),
        StudentId = reader["StudentId"] is DBNull ? null : Convert.ToUInt64(reader["StudentId"]),
        RecruiterId = reader["RecruiterId"] is DBNull ? null : Convert.ToUInt64(reader["RecruiterId"]),
        CompanyId = reader["CompanyId"] is DBNull ? null : Convert.ToUInt64(reader["CompanyId"]),
        CompanyName = reader["CompanyName"] is DBNull ? null : Convert.ToString(reader["CompanyName"]),
        RecruiterApprovalStatus = reader["RecruiterApprovalStatus"] is DBNull ? null : Convert.ToString(reader["RecruiterApprovalStatus"]),
        ProfilePhotoUrl = HasColumn(reader, "ProfilePhotoUrl") && reader["ProfilePhotoUrl"] is not DBNull
            ? Convert.ToString(reader["ProfilePhotoUrl"])
            : null
    };

    private static bool HasColumn(DbDataReader reader, string columnName)
    {
        for (var i = 0; i < reader.FieldCount; i++)
        {
            if (string.Equals(reader.GetName(i), columnName, StringComparison.OrdinalIgnoreCase))
            {
                return true;
            }
        }
        return false;
    }
}
