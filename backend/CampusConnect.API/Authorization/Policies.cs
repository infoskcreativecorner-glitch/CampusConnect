namespace CampusConnect.API.Authorization;

public static class Policies
{
    public const string StudentOnly = "StudentOnly";
    public const string RecruiterOnly = "RecruiterOnly";
    public const string AdminOnly = "AdminOnly";
    public const string RecruiterOrAdmin = "RecruiterOrAdmin";
    public const string AuthenticatedUser = "AuthenticatedUser";
}
