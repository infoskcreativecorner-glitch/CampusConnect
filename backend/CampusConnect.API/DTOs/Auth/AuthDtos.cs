namespace CampusConnect.API.DTOs.Auth;

public sealed record RegisterStudentRequest(
    string FullName,
    string Email,
    string Password,
    string PhoneNumber,
    ulong CollegeId,
    ulong DepartmentId,
    ulong CourseId,
    ushort GraduationYear
);

public sealed record RegisterRecruiterRequest(
    string RecruiterName,
    string OfficialEmail,
    string Password,
    string Phone,
    string CompanyName,
    string Designation,
    string CompanyWebsite
);

public sealed record LoginRequest(
    string Email,
    string Password
);

public sealed record RefreshTokenRequest(
    string RefreshToken
);

public sealed record LogoutRequest(
    string? RefreshToken
);

public sealed record ForgotPasswordRequest(
    string Email
);

public sealed record ResetPasswordRequest(
    string Token,
    string NewPassword
);

public sealed class AuthUserDto
{
    public ulong Id { get; init; }
    public string FullName { get; init; } = string.Empty;
    public string Email { get; init; } = string.Empty;
    public string Role { get; init; } = string.Empty;
    public ulong? StudentId { get; init; }
    public ulong? RecruiterId { get; init; }
    public ulong? CompanyId { get; init; }
    public string? CompanyName { get; init; }
    public string? RecruiterApprovalStatus { get; init; }
    public string? ProfilePhotoUrl { get; init; }
}

public sealed class AuthResponseDto
{
    public string AccessToken { get; init; } = string.Empty;
    public string RefreshToken { get; init; } = string.Empty;
    public DateTime AccessTokenExpiresAtUtc { get; init; }
    public AuthUserDto User { get; init; } = new();
}

public sealed class RegistrationResultDto
{
    public AuthUserDto User { get; init; } = new();
    public bool RequiresAdminApproval { get; init; }
}

public sealed class ForgotPasswordResponseDto
{
    public string Message { get; init; } = string.Empty;
    public string? DevResetToken { get; init; }
}

public sealed record CollegeOptionDto(ulong Id, string Name, string Code, string? City, string? State);
public sealed record DepartmentOptionDto(ulong Id, string Name, string Code);
public sealed record CourseOptionDto(ulong Id, ulong DepartmentId, string Name, string Code, string DegreeLevel, byte DurationYears);

public sealed class RegistrationOptionsDto
{
    public IReadOnlyList<CollegeOptionDto> Colleges { get; init; } = [];
    public IReadOnlyList<DepartmentOptionDto> Departments { get; init; } = [];
    public IReadOnlyList<CourseOptionDto> Courses { get; init; } = [];
}
