using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Auth;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;
using CampusConnect.API.Services;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;
using Moq;
using Xunit;

namespace CampusConnect.Tests;

public sealed class AuthServiceTests
{
    private readonly Mock<IAuthSpRepository> _repoMock = new();
    private readonly Mock<IHostEnvironment> _envMock = new();
    private readonly Mock<IAppLogger> _loggerMock = new();
    private readonly TokenService _tokenService;
    private readonly AuthService _sut;

    public AuthServiceTests()
    {
        var jwtOptions = Options.Create(new JwtSettings
        {
            Issuer = "CampusConnect.API",
            Audience = "CampusConnect.Client",
            SecretKey = "Unit_Test_Jwt_Signing_Key_Minimum_32_Characters_Long!",
            AccessTokenExpirationMinutes = 15,
            RefreshTokenExpirationDays = 7
        });
        _envMock.Setup(e => e.EnvironmentName).Returns(Environments.Development);
        _tokenService = new TokenService(jwtOptions);
        _sut = new AuthService(_repoMock.Object, _tokenService, jwtOptions, _envMock.Object, _loggerMock.Object);
    }

    [Fact]
    public async Task Login_PendingRecruiter_ThrowsForbidden()
    {
        var hasher = new PasswordHasher<string>();
        var hash = hasher.HashPassword("hr@acme.com", "Password@123");

        _repoMock.Setup(r => r.GetUserForLoginAsync("hr@acme.com", It.IsAny<CancellationToken>()))
            .ReturnsAsync(new AuthAccountRecord
            {
                UserId = 5,
                Email = "hr@acme.com",
                PasswordHash = hash,
                FullName = "HR Lead",
                Role = AppRoles.Recruiter,
                IsActive = true,
                RecruiterApprovalStatus = "Pending"
            });

        var ex = await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            _sut.LoginAsync(new LoginRequest("hr@acme.com", "Password@123"), "127.0.0.1"));

        Assert.Equal(CommonErrors.RecruiterPendingApproval, ex.Message);
    }

    [Fact]
    public async Task Login_DeactivatedUser_ThrowsForbidden()
    {
        var hasher = new PasswordHasher<string>();
        var hash = hasher.HashPassword("stu@ccit.edu", "Password@123");

        _repoMock.Setup(r => r.GetUserForLoginAsync("stu@ccit.edu", It.IsAny<CancellationToken>()))
            .ReturnsAsync(new AuthAccountRecord
            {
                UserId = 2,
                Email = "stu@ccit.edu",
                PasswordHash = hash,
                FullName = "Student",
                Role = AppRoles.Student,
                IsActive = false
            });

        var ex = await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            _sut.LoginAsync(new LoginRequest("stu@ccit.edu", "Password@123"), "127.0.0.1"));

        Assert.Equal(CommonErrors.AccountInactive, ex.Message);
    }

    [Fact]
    public async Task Login_InvalidPassword_ThrowsUnauthorized()
    {
        var hasher = new PasswordHasher<string>();
        var hash = hasher.HashPassword("stu@ccit.edu", "Correct@123");

        _repoMock.Setup(r => r.GetUserForLoginAsync("stu@ccit.edu", It.IsAny<CancellationToken>()))
            .ReturnsAsync(new AuthAccountRecord
            {
                UserId = 2,
                Email = "stu@ccit.edu",
                PasswordHash = hash,
                FullName = "Student",
                Role = AppRoles.Student,
                IsActive = true
            });

        await Assert.ThrowsAsync<UnauthorizedAccessException>(() =>
            _sut.LoginAsync(new LoginRequest("stu@ccit.edu", "WrongPass"), "127.0.0.1"));
    }

    [Fact]
    public async Task RegisterStudent_HashesPasswordAndReturnsStudent()
    {
        string? capturedHash = null;
        _repoMock.Setup(r => r.RegisterStudentAsync(
                It.IsAny<RegisterStudentRequest>(),
                It.IsAny<string>(),
                It.IsAny<string?>(),
                It.IsAny<CancellationToken>()))
            .Callback<RegisterStudentRequest, string, string?, CancellationToken>((_, h, _, _) => capturedHash = h)
            .ReturnsAsync(new AuthAccountRecord
            {
                UserId = 10,
                Email = "new@ccit.edu",
                FullName = "New Student",
                Role = AppRoles.Student,
                IsActive = true,
                StudentId = 4
            });

        var result = await _sut.RegisterStudentAsync(
            new RegisterStudentRequest("New Student", "new@ccit.edu", "Secret@123", "9876543210", 1, 1, 1, 2026),
            "127.0.0.1");

        Assert.False(result.RequiresAdminApproval);
        Assert.Equal(AppRoles.Student, result.User.Role);
        Assert.NotNull(capturedHash);
        Assert.NotEqual("Secret@123", capturedHash);
    }

    [Fact]
    public async Task RefreshToken_ExpiredToken_ThrowsUnauthorized()
    {
        _repoMock.Setup(r => r.GetRefreshTokenAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(new RefreshTokenRecord
            {
                RefreshTokenId = 1,
                UserId = 2,
                ExpiresAtUtc = DateTime.UtcNow.AddMinutes(-1),
                IsActive = true,
                Role = AppRoles.Student
            });

        await Assert.ThrowsAsync<UnauthorizedAccessException>(() =>
            _sut.RefreshTokenAsync(new RefreshTokenRequest("expired-token"), "127.0.0.1"));
    }
}
