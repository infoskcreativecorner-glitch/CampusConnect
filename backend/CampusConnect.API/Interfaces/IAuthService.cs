using CampusConnect.API.DTOs.Auth;

namespace CampusConnect.API.Interfaces;

public interface IAuthService
{
    Task<RegistrationResultDto> RegisterStudentAsync(RegisterStudentRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<RegistrationResultDto> RegisterRecruiterAsync(RegisterRecruiterRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<AuthResponseDto> LoginAsync(LoginRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<AuthResponseDto> RefreshTokenAsync(RefreshTokenRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task LogoutAsync(ulong userId, LogoutRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<ForgotPasswordResponseDto> ForgotPasswordAsync(ForgotPasswordRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task ResetPasswordAsync(ResetPasswordRequest request, string? ipAddress, CancellationToken cancellationToken = default);
    Task<AuthUserDto> GetCurrentUserAsync(ulong userId, CancellationToken cancellationToken = default);
    Task<RegistrationOptionsDto> GetRegistrationOptionsAsync(CancellationToken cancellationToken = default);
}
