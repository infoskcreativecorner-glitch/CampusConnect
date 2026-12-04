namespace CampusConnect.API.Interfaces;

public interface IAppLogger
{
    void LogInfo(string category, string message);
    void LogWarning(string category, string message);
    void LogError(string category, string message, Exception? exception = null);
}
