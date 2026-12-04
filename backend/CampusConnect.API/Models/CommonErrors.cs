namespace CampusConnect.API.Models;

/// <summary>
/// Centralized error codes, domain exceptions, and standardized error messages.
/// </summary>
public static class CommonErrors
{
    public const string UnexpectedError = "An unexpected server error occurred.";
    public const string InvalidCredentials = "Invalid email or password.";
    public const string AccountInactive = "Your account has been deactivated. Contact the Placement Admin.";
    public const string RecruiterPendingApproval = "Your recruiter account is pending Admin approval.";
    public const string RecruiterRejected = "Your recruiter registration was rejected by the Admin.";
    public const string DuplicateEmail = "An account with this email already exists.";
    public const string InvalidRefreshToken = "Refresh token is invalid, expired, or revoked.";
    public const string InvalidResetToken = "Password reset token is invalid or expired.";
    public const string UnauthorizedAccess = "You are not authorized to access this resource.";
    public const string ForbiddenAccess = "You do not have permission to perform this action.";
}

public sealed class DomainBusinessException(string message, int statusCode = StatusCodes.Status400BadRequest)
    : Exception(message)
{
    public int StatusCode { get; } = statusCode;
}

public sealed class ForbiddenAccessException(string message = CommonErrors.ForbiddenAccess)
    : Exception(message);
