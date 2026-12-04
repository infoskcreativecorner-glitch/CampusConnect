using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Auth;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Options;

namespace CampusConnect.API.Services;

public sealed class AuthService(
    IAuthSpRepository authRepository,
    ITokenService tokenService,
    IOptions<JwtSettings> jwtOptions,
    IHostEnvironment environment,
    IAppLogger appLogger) : IAuthService
{
    private readonly PasswordHasher<string> _passwordHasher = new();
    private readonly JwtSettings _jwt = jwtOptions.Value;

    public async Task<RegistrationResultDto> RegisterStudentAsync(
        RegisterStudentRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var passwordHash = _passwordHasher.HashPassword(request.Email.Trim().ToLowerInvariant(), request.Password);
        var account = await authRepository.RegisterStudentAsync(request, passwordHash, ipAddress, cancellationToken);

        appLogger.LogInfo("AuthService", $"Student registered (UserId={account.UserId}).");

        return new RegistrationResultDto
        {
            User = MapToAuthUser(account),
            RequiresAdminApproval = false
        };
    }

    public async Task<RegistrationResultDto> RegisterRecruiterAsync(
        RegisterRecruiterRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var passwordHash = _passwordHasher.HashPassword(request.OfficialEmail.Trim().ToLowerInvariant(), request.Password);
        var account = await authRepository.RegisterRecruiterAsync(request, passwordHash, ipAddress, cancellationToken);

        appLogger.LogInfo("AuthService", $"Recruiter registered pending approval (UserId={account.UserId}).");

        return new RegistrationResultDto
        {
            User = MapToAuthUser(account),
            RequiresAdminApproval = true
        };
    }

    public async Task<AuthResponseDto> LoginAsync(
        LoginRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var account = await authRepository.GetUserForLoginAsync(request.Email, cancellationToken)
            ?? throw new UnauthorizedAccessException(CommonErrors.InvalidCredentials);

        var verification = _passwordHasher.VerifyHashedPassword(account.Email, account.PasswordHash, request.Password);
        if (verification == PasswordVerificationResult.Failed)
        {
            appLogger.LogWarning("AuthService", $"Failed login attempt for UserId={account.UserId}.");
            throw new UnauthorizedAccessException(CommonErrors.InvalidCredentials);
        }

        EnsureAccountCanAuthenticate(account.IsActive, account.Role, account.RecruiterApprovalStatus);

        var userDto = MapToAuthUser(account);
        var (accessToken, accessExpiresAtUtc) = tokenService.GenerateAccessToken(userDto);
        var rawRefreshToken = tokenService.GenerateRefreshToken();
        var refreshTokenHash = tokenService.HashToken(rawRefreshToken);
        var refreshExpiresAtUtc = DateTime.UtcNow.AddDays(_jwt.RefreshTokenExpirationDays);

        await authRepository.SaveRefreshTokenAsync(account.UserId, refreshTokenHash, refreshExpiresAtUtc, ipAddress, cancellationToken);
        await authRepository.UpdateLastLoginAsync(account.UserId, ipAddress, cancellationToken);

        appLogger.LogInfo("AuthService", $"User logged in (UserId={account.UserId}, Role={account.Role}).");

        return new AuthResponseDto
        {
            AccessToken = accessToken,
            RefreshToken = rawRefreshToken,
            AccessTokenExpiresAtUtc = accessExpiresAtUtc,
            User = userDto
        };
    }

    public async Task<AuthResponseDto> RefreshTokenAsync(
        RefreshTokenRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var incomingHash = tokenService.HashToken(request.RefreshToken);
        var stored = await authRepository.GetRefreshTokenAsync(incomingHash, cancellationToken);

        if (stored is null || stored.RevokedAtUtc.HasValue || stored.ExpiresAtUtc <= DateTime.UtcNow)
        {
            throw new UnauthorizedAccessException(CommonErrors.InvalidRefreshToken);
        }

        EnsureAccountCanAuthenticate(stored.IsActive, stored.Role, stored.RecruiterApprovalStatus);

        var account = await authRepository.GetUserByIdAsync(stored.UserId, cancellationToken)
            ?? throw new UnauthorizedAccessException(CommonErrors.InvalidRefreshToken);

        var userDto = MapToAuthUser(account);
        var (accessToken, accessExpiresAtUtc) = tokenService.GenerateAccessToken(userDto);
        var newRawRefreshToken = tokenService.GenerateRefreshToken();
        var newRefreshTokenHash = tokenService.HashToken(newRawRefreshToken);
        var refreshExpiresAtUtc = DateTime.UtcNow.AddDays(_jwt.RefreshTokenExpirationDays);

        await authRepository.RevokeRefreshTokenAsync(incomingHash, newRefreshTokenHash, cancellationToken);
        await authRepository.SaveRefreshTokenAsync(account.UserId, newRefreshTokenHash, refreshExpiresAtUtc, ipAddress, cancellationToken);

        return new AuthResponseDto
        {
            AccessToken = accessToken,
            RefreshToken = newRawRefreshToken,
            AccessTokenExpiresAtUtc = accessExpiresAtUtc,
            User = userDto
        };
    }

    public async Task LogoutAsync(
        ulong userId,
        LogoutRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        if (!string.IsNullOrWhiteSpace(request.RefreshToken))
        {
            var tokenHash = tokenService.HashToken(request.RefreshToken);
            await authRepository.RevokeRefreshTokenAsync(tokenHash, null, cancellationToken);
        }
        else
        {
            await authRepository.RevokeAllUserTokensAsync(userId, ipAddress, cancellationToken);
        }

        appLogger.LogInfo("AuthService", $"User logged out (UserId={userId}).");
    }

    public async Task<ForgotPasswordResponseDto> ForgotPasswordAsync(
        ForgotPasswordRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var rawResetToken = tokenService.GenerateRefreshToken();
        var resetTokenHash = tokenService.HashToken(rawResetToken);
        var expiresAtUtc = DateTime.UtcNow.AddMinutes(15);

        var userId = await authRepository.SetPasswordResetTokenAsync(
            request.Email,
            resetTokenHash,
            expiresAtUtc,
            ipAddress,
            cancellationToken);

        if (userId.HasValue)
        {
            appLogger.LogInfo("AuthService", $"Password reset requested for UserId={userId.Value}.");
        }

        return new ForgotPasswordResponseDto
        {
            Message = "If an active account exists for this email, password reset instructions have been issued.",
            DevResetToken = environment.IsDevelopment() && userId.HasValue ? rawResetToken : null
        };
    }

    public async Task ResetPasswordAsync(
        ResetPasswordRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var tokenHash = tokenService.HashToken(request.Token);
        var newPasswordHash = _passwordHasher.HashPassword("reset-user", request.NewPassword);

        await authRepository.ResetPasswordAsync(tokenHash, newPasswordHash, ipAddress, cancellationToken);
        appLogger.LogInfo("AuthService", "Password reset completed successfully.");
    }

    public async Task<AuthUserDto> GetCurrentUserAsync(ulong userId, CancellationToken cancellationToken = default)
    {
        var account = await authRepository.GetUserByIdAsync(userId, cancellationToken)
            ?? throw new KeyNotFoundException("User account not found.");
        return MapToAuthUser(account);
    }

    public Task<RegistrationOptionsDto> GetRegistrationOptionsAsync(CancellationToken cancellationToken = default) =>
        authRepository.GetRegistrationOptionsAsync(cancellationToken);

    private static void EnsureAccountCanAuthenticate(bool isActive, string role, string? recruiterApprovalStatus)
    {
        if (!isActive)
        {
            throw new ForbiddenAccessException(CommonErrors.AccountInactive);
        }

        if (string.Equals(role, AppRoles.Recruiter, StringComparison.OrdinalIgnoreCase))
        {
            if (string.Equals(recruiterApprovalStatus, "Pending", StringComparison.OrdinalIgnoreCase))
            {
                throw new ForbiddenAccessException(CommonErrors.RecruiterPendingApproval);
            }

            if (string.Equals(recruiterApprovalStatus, "Rejected", StringComparison.OrdinalIgnoreCase))
            {
                throw new ForbiddenAccessException(CommonErrors.RecruiterRejected);
            }
        }
    }

    private static AuthUserDto MapToAuthUser(AuthAccountRecord account) => new()
    {
        Id = account.UserId,
        FullName = account.FullName,
        Email = account.Email,
        Role = account.Role,
        StudentId = account.StudentId,
        RecruiterId = account.RecruiterId,
        CompanyId = account.CompanyId,
        CompanyName = account.CompanyName,
        RecruiterApprovalStatus = account.RecruiterApprovalStatus,
        ProfilePhotoUrl = account.ProfilePhotoUrl
    };
}
