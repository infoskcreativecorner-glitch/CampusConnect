using CampusConnect.API.DTOs.Auth;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace CampusConnect.API.Controllers;

[EnableRateLimiting("AuthEndpoints")]
public sealed class AuthController(IAuthService authService) : BaseApiController
{
    [AllowAnonymous]
    [HttpGet("registration-options")]
    public async Task<ActionResult<ApiResponse<RegistrationOptionsDto>>> GetRegistrationOptions(
        CancellationToken cancellationToken)
    {
        var options = await authService.GetRegistrationOptionsAsync(cancellationToken);
        return OkResponse(options, "Registration options loaded.");
    }

    [AllowAnonymous]
    [HttpPost("register/student")]
    public async Task<ActionResult<ApiResponse<RegistrationResultDto>>> RegisterStudent(
        [FromBody] RegisterStudentRequest request,
        CancellationToken cancellationToken)
    {
        var result = await authService.RegisterStudentAsync(request, ClientIp, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<RegistrationResultDto>.Ok(
            result, "Student account registered successfully."));
    }

    [AllowAnonymous]
    [HttpPost("register/recruiter")]
    public async Task<ActionResult<ApiResponse<RegistrationResultDto>>> RegisterRecruiter(
        [FromBody] RegisterRecruiterRequest request,
        CancellationToken cancellationToken)
    {
        var result = await authService.RegisterRecruiterAsync(request, ClientIp, cancellationToken);
        return StatusCode(StatusCodes.Status201Created, ApiResponse<RegistrationResultDto>.Ok(
            result, "Recruiter registration submitted and pending Admin approval."));
    }

    [AllowAnonymous]
    [HttpPost("login")]
    public async Task<ActionResult<ApiResponse<AuthResponseDto>>> Login(
        [FromBody] LoginRequest request,
        CancellationToken cancellationToken)
    {
        var result = await authService.LoginAsync(request, ClientIp, cancellationToken);
        return OkResponse(result, "Login successful.");
    }

    [AllowAnonymous]
    [HttpPost("refresh")]
    public async Task<ActionResult<ApiResponse<AuthResponseDto>>> Refresh(
        [FromBody] RefreshTokenRequest request,
        CancellationToken cancellationToken)
    {
        var result = await authService.RefreshTokenAsync(request, ClientIp, cancellationToken);
        return OkResponse(result, "Token refreshed.");
    }

    [Authorize]
    [HttpPost("logout")]
    public async Task<ActionResult<ApiResponse<object>>> Logout(
        [FromBody] LogoutRequest request,
        CancellationToken cancellationToken)
    {
        if (!CurrentUserId.HasValue)
        {
            return Unauthorized(ApiResponse<object>.Fail("User identity not found."));
        }

        await authService.LogoutAsync(CurrentUserId.Value, request, ClientIp, cancellationToken);
        return OkResponse<object>(new { loggedOut = true }, "Logged out successfully.");
    }

    [AllowAnonymous]
    [HttpPost("forgot-password")]
    public async Task<ActionResult<ApiResponse<ForgotPasswordResponseDto>>> ForgotPassword(
        [FromBody] ForgotPasswordRequest request,
        CancellationToken cancellationToken)
    {
        var result = await authService.ForgotPasswordAsync(request, ClientIp, cancellationToken);
        return OkResponse(result, result.Message);
    }

    [AllowAnonymous]
    [HttpPost("reset-password")]
    public async Task<ActionResult<ApiResponse<object>>> ResetPassword(
        [FromBody] ResetPasswordRequest request,
        CancellationToken cancellationToken)
    {
        await authService.ResetPasswordAsync(request, ClientIp, cancellationToken);
        return OkResponse<object>(new { reset = true }, "Password updated successfully.");
    }

    [Authorize]
    [HttpGet("me")]
    public async Task<ActionResult<ApiResponse<AuthUserDto>>> Me(CancellationToken cancellationToken)
    {
        if (!CurrentUserId.HasValue)
        {
            return Unauthorized(ApiResponse<AuthUserDto>.Fail("User identity not found."));
        }

        var user = await authService.GetCurrentUserAsync(CurrentUserId.Value, cancellationToken);
        return OkResponse(user, "Current user loaded.");
    }

    private string? ClientIp => HttpContext.Connection.RemoteIpAddress?.ToString();
}
