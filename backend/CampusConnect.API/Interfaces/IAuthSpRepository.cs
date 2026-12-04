using CampusConnect.API.DTOs.Auth;

namespace CampusConnect.API.Interfaces;

public sealed class AuthAccountRecord
{
    public ulong UserId { get; init; }
    public string Email { get; init; } = string.Empty;
    public string PasswordHash { get; init; } = string.Empty;
    public string FullName { get; init; } = string.Empty;
    public string? PhoneNumber { get; init; }
    public string Role { get; init; } = string.Empty;
    public bool IsActive { get; init; }
    public ulong? StudentId { get; init; }
    public ulong? RecruiterId { get; init; }
    public ulong? CompanyId { get; init; }
    public string? CompanyName { get; init; }
    public string? RecruiterApprovalStatus { get; init; }
    public string? ProfilePhotoUrl { get; init; }
}

public sealed class RefreshTokenRecord
{
    public ulong RefreshTokenId { get; init; }
    public ulong UserId { get; init; }
    public string TokenHash { get; init; } = string.Empty;
    public DateTime ExpiresAtUtc { get; init; }
    public DateTime? RevokedAtUtc { get; init; }
    public string Email { get; init; } = string.Empty;
    public string FullName { get; init; } = string.Empty;
    public string Role { get; init; } = string.Empty;
    public bool IsActive { get; init; }
    public string? RecruiterApprovalStatus { get; init; }
}

public interface IAuthSpRepository
{
    Task<AuthAccountRecord?> GetUserForLoginAsync(string email, CancellationToken cancellationToken = default);
    Task<AuthAccountRecord?> GetUserByIdAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<AuthAccountRecord> RegisterStudentAsync(RegisterStudentRequest request, string passwordHash, string? ipAddress, CancellationToken cancellationToken = default);
    Task<AuthAccountRecord> RegisterRecruiterAsync(RegisterRecruiterRequest request, string passwordHash, string? ipAddress, CancellationToken cancellationToken = default);
    Task UpdateLastLoginAsync(ulong userId, string? ipAddress, CancellationToken cancellationToken = default);
    Task SaveRefreshTokenAsync(ulong userId, string tokenHash, DateTime expiresAtUtc, string? ipAddress, CancellationToken cancellationToken = default);
    Task<RefreshTokenRecord?> GetRefreshTokenAsync(string tokenHash, CancellationToken cancellationToken = default);
    Task RevokeRefreshTokenAsync(string tokenHash, string? replacedByTokenHash, CancellationToken cancellationToken = default);
    Task RevokeAllUserTokensAsync(ulong userId, string? ipAddress, CancellationToken cancellationToken = default);
    Task<ulong?> SetPasswordResetTokenAsync(string email, string resetTokenHash, DateTime expiresAtUtc, string? ipAddress, CancellationToken cancellationToken = default);
    Task ResetPasswordAsync(string resetTokenHash, string newPasswordHash, string? ipAddress, CancellationToken cancellationToken = default);
    Task SeedAdminUserAsync(string fullName, string email, string passwordHash, string phoneNumber, CancellationToken cancellationToken = default);
    Task<RegistrationOptionsDto> GetRegistrationOptionsAsync(CancellationToken cancellationToken = default);
}
