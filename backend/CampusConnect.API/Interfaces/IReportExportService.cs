namespace CampusConnect.API.Interfaces;

public interface IReportExportService
{
    Task<(byte[] Content, string ContentType, string FileName)> ExportPlacementsAsync(
        string format,
        CancellationToken cancellationToken = default);
}
