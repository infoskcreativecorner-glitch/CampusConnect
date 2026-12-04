using System.Text;
using System.Threading.RateLimiting;
using CampusConnect.API.Authorization;
using CampusConnect.API.Data;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;
using CampusConnect.API.Repositories;
using CampusConnect.API.Services;
using CampusConnect.API.Validators;
using FluentValidation;
using FluentValidation.AspNetCore;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using QuestPDF.Infrastructure;

namespace CampusConnect.API.Configurations;

public static class DependencyInjection
{
    public static IServiceCollection AddApplicationServices(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        QuestPDF.Settings.License = LicenseType.Community;
        services.Configure<JwtSettings>(configuration.GetSection(JwtSettings.SectionName));
        services.Configure<CorsSettings>(configuration.GetSection(CorsSettings.SectionName));
        services.Configure<FileStorageSettings>(configuration.GetSection(FileStorageSettings.SectionName));

        var connectionString = configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("Connection string 'DefaultConnection' is not configured.");

        var mySqlVersion = new MySqlServerVersion(new Version(8, 4, 0));
        services.AddDbContext<CampusConnectDbContext>(options =>
            options.UseMySql(connectionString, mySqlVersion));

        services.AddSingleton<IAppLogger, AppLogger>();
        services.AddScoped<IDbConnectionFactory, DbConnectionFactory>();
        services.AddScoped<ISpReader, SpReader>();
        services.AddScoped(typeof(IGenericRepository<>), typeof(GenericRepository<>));
        services.AddScoped<IUnitOfWork, UnitOfWork>();
        services.AddScoped<IAuthSpRepository, AuthSpRepository>();
        services.AddScoped<IAdminSpRepository, AdminSpRepository>();
        services.AddScoped<IStudentSpRepository, StudentSpRepository>();
        services.AddScoped<IRecruiterSpRepository, RecruiterSpRepository>();
        services.AddScoped<IPipelineSpRepository, PipelineSpRepository>();
        services.AddScoped<IInsightsSpRepository, InsightsSpRepository>();
        services.AddScoped<ITokenService, TokenService>();
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<IAdminService, AdminService>();
        services.AddScoped<IStudentService, StudentService>();
        services.AddScoped<IRecruiterService, RecruiterService>();
        services.AddScoped<IEligibilityService, EligibilityService>();
        services.AddScoped<IPipelineService, PipelineService>();
        services.AddScoped<IInsightsService, InsightsService>();
        services.AddScoped<IReportExportService, ReportExportService>();
        services.AddScoped<IHealthService, HealthService>();

        services.AddFluentValidationAutoValidation();
        services.AddValidatorsFromAssemblyContaining<ValidationAssemblyMarker>();

        services.AddJwtAuthentication(configuration);
        services.AddRoleAuthorizationPolicies();
        services.AddConfiguredCors(configuration);
        services.AddAuthRateLimiting();

        return services;
    }

    private static IServiceCollection AddJwtAuthentication(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var jwt = configuration.GetSection(JwtSettings.SectionName).Get<JwtSettings>() ?? new JwtSettings();
        var keyBytes = Encoding.UTF8.GetBytes(jwt.SecretKey);

        services.AddAuthentication(options =>
        {
            options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
            options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
        })
        .AddJwtBearer(options =>
        {
            options.RequireHttpsMetadata = false;
            options.SaveToken = true;
            options.TokenValidationParameters = new TokenValidationParameters
            {
                ValidateIssuer = true,
                ValidateAudience = true,
                ValidateLifetime = true,
                ValidateIssuerSigningKey = true,
                ValidIssuer = jwt.Issuer,
                ValidAudience = jwt.Audience,
                IssuerSigningKey = new SymmetricSecurityKey(keyBytes),
                ClockSkew = TimeSpan.FromMinutes(1)
            };
        });

        return services;
    }

    private static IServiceCollection AddRoleAuthorizationPolicies(this IServiceCollection services)
    {
        services.AddAuthorizationBuilder()
            .AddPolicy(Policies.StudentOnly, policy => policy.RequireRole(AppRoles.Student))
            .AddPolicy(Policies.RecruiterOnly, policy => policy.RequireRole(AppRoles.Recruiter))
            .AddPolicy(Policies.AdminOnly, policy => policy.RequireRole(AppRoles.Admin))
            .AddPolicy(Policies.RecruiterOrAdmin, policy => policy.RequireRole(AppRoles.Recruiter, AppRoles.Admin))
            .AddPolicy(Policies.AuthenticatedUser, policy => policy.RequireAuthenticatedUser());

        return services;
    }

    private static IServiceCollection AddConfiguredCors(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var cors = configuration.GetSection(CorsSettings.SectionName).Get<CorsSettings>() ?? new CorsSettings();

        services.AddCors(options =>
        {
            options.AddPolicy("CampusConnectCors", policy =>
            {
                if (cors.AllowedOrigins.Length > 0)
                {
                    policy.WithOrigins(cors.AllowedOrigins)
                        .AllowAnyHeader()
                        .AllowAnyMethod()
                        .AllowCredentials();
                }
            });
        });

        return services;
    }

    private static IServiceCollection AddAuthRateLimiting(this IServiceCollection services)
    {
        services.AddRateLimiter(options =>
        {
            options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
            options.AddFixedWindowLimiter("AuthEndpoints", limiter =>
            {
                limiter.PermitLimit = 10;
                limiter.Window = TimeSpan.FromMinutes(1);
                limiter.QueueLimit = 0;
            });
        });

        return services;
    }
}
