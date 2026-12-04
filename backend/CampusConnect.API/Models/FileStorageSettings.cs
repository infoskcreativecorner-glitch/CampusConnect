namespace CampusConnect.API.Models;

public sealed class FileStorageSettings
{
    public const string SectionName = "FileStorageSettings";

    public string ResumeRootPath { get; set; } = "Storage/Resumes";
    public long MaxResumeSizeBytes { get; set; } = 5 * 1024 * 1024;
    public string[] AllowedExtensions { get; set; } = [".pdf"];
    public string PhotoRootPath { get; set; } = "Storage/ProfilePhotos";
    public long MaxPhotoSizeBytes { get; set; } = 2 * 1024 * 1024;
    public string[] AllowedPhotoExtensions { get; set; } = [".jpg", ".jpeg", ".png", ".webp"];
}
