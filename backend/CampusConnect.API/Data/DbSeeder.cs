using CampusConnect.API.Interfaces;
using Microsoft.AspNetCore.Identity;

namespace CampusConnect.API.Data;

/// <summary>
/// Seeds the initial Admin account securely from configuration/user-secrets via SP.
/// </summary>
public static class DbSeeder
{
    public static async Task SeedAsync(IServiceProvider services, IConfiguration configuration)
    {
        var adminEmail = configuration["AdminSeed:Email"];
        var adminPassword = configuration["AdminSeed:Password"];
        if (string.IsNullOrWhiteSpace(adminEmail) || string.IsNullOrWhiteSpace(adminPassword))
        {
            return;
        }

        var fullName = configuration["AdminSeed:FullName"] ?? "Placement Administrator";
        var phone = configuration["AdminSeed:PhoneNumber"] ?? "0000000000";

        using var scope = services.CreateScope();
        var authRepository = scope.ServiceProvider.GetRequiredService<IAuthSpRepository>();
        var appLogger = scope.ServiceProvider.GetRequiredService<IAppLogger>();

        try
        {
            var hasher = new PasswordHasher<string>();
            var hash = hasher.HashPassword(adminEmail.Trim().ToLowerInvariant(), adminPassword);
            await authRepository.SeedAdminUserAsync(fullName, adminEmail, hash, phone);
            appLogger.LogInfo("DbSeeder", "Verified Admin seed account via sp_Auth_SeedAdminUser.");
        }
        catch (Exception ex)
        {
            appLogger.LogError("DbSeeder", "Admin seed execution failed.", ex);
        }
    }
}
