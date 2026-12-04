using System.Net;
using System.Text.Json;
using CampusConnect.API.DTOs.Common;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;

namespace CampusConnect.API.Middleware;

public sealed class GlobalExceptionMiddleware(
    RequestDelegate next,
    IHostEnvironment environment)
{
    public async Task InvokeAsync(HttpContext context, IAppLogger appLogger)
    {
        try
        {
            await next(context);
        }
        catch (Exception ex)
        {
            appLogger.LogError("GlobalExceptionMiddleware", $"Unhandled exception on {context.Request.Method} {context.Request.Path}", ex);
            await HandleExceptionAsync(context, ex);
        }
    }

    private async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        var statusCode = exception switch
        {
            DomainBusinessException businessEx => (HttpStatusCode)businessEx.StatusCode,
            ForbiddenAccessException => HttpStatusCode.Forbidden,
            UnauthorizedAccessException => HttpStatusCode.Unauthorized,
            KeyNotFoundException => HttpStatusCode.NotFound,
            ArgumentException or InvalidOperationException => HttpStatusCode.BadRequest,
            _ => HttpStatusCode.InternalServerError
        };

        context.Response.ContentType = "application/json";
        context.Response.StatusCode = (int)statusCode;

        var errors = environment.IsDevelopment() ? new[] { exception.Message } : null;
        var message = statusCode == HttpStatusCode.InternalServerError
            ? CommonErrors.UnexpectedError
            : exception.Message;

        var payload = ApiResponse<object>.Fail(message, errors);
        var json = JsonSerializer.Serialize(payload, new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase
        });
        await context.Response.WriteAsync(json);
    }
}
