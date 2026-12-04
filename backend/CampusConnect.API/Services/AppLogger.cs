using System.Text.RegularExpressions;
using CampusConnect.API.Interfaces;

namespace CampusConnect.API.Services;

/// <summary>
/// Centralized file and console logger with automatic redaction of sensitive fields.
/// </summary>
public sealed partial class AppLogger(
    ILogger<AppLogger> logger,
    IHostEnvironment environment) : IAppLogger
{
    private static readonly object FileLock = new();
    private readonly string _logDirectory = Path.Combine(environment.ContentRootPath, "Logs");

    public void LogInfo(string category, string message)
    {
        var safeMessage = Redact(message);
        logger.LogInformation("[{Category}] {Message}", category, safeMessage);
        WriteToFile("INFO", category, safeMessage);
    }

    public void LogWarning(string category, string message)
    {
        var safeMessage = Redact(message);
        logger.LogWarning("[{Category}] {Message}", category, safeMessage);
        WriteToFile("WARN", category, safeMessage);
    }

    public void LogError(string category, string message, Exception? exception = null)
    {
        var safeMessage = Redact(message);
        logger.LogError(exception, "[{Category}] {Message}", category, safeMessage);
        var details = exception is null ? safeMessage : $"{safeMessage} | {exception.GetType().Name}: {Redact(exception.Message)}";
        WriteToFile("ERROR", category, details);
    }

    private void WriteToFile(string level, string category, string message)
    {
        try
        {
            Directory.CreateDirectory(_logDirectory);
            var filePath = Path.Combine(_logDirectory, $"campusconnect-{DateTime.UtcNow:yyyy-MM-dd}.log");
            var line = $"{DateTime.UtcNow:O} [{level}] [{category}] {message}{Environment.NewLine}";
            lock (FileLock)
            {
                File.AppendAllText(filePath, line);
            }
        }
        catch
        {
            // Never crash application flow if file logging fails.
        }
    }

    private static string Redact(string input)
    {
        if (string.IsNullOrEmpty(input)) return string.Empty;
        return SensitivePattern().Replace(input, "$1=***REDACTED***");
    }

    [GeneratedRegex(@"(password|pwd|token|secret|authorization|bearer)\s*[:=]\s*[^\s,;]+", RegexOptions.IgnoreCase)]
    private static partial Regex SensitivePattern();
}
