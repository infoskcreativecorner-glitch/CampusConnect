using System.Data.Common;
using CampusConnect.API.DTOs.Recruiter;
using CampusConnect.API.Interfaces;
using MySqlConnector;

namespace CampusConnect.API.Repositories;

public sealed class RecruiterSpRepository(ISpReader spReader) : IRecruiterSpRepository
{
    public async Task<RecruiterDashboardStatsDto> GetDashboardStatsAsync(
        ulong userId,
        CancellationToken cancellationToken = default)
    {
        var result = await spReader.QuerySingleOrDefaultAsync(
            "sp_Recruiter_GetDashboardStats",
            [new MySqlParameter("p_UserId", userId)],
            reader => new RecruiterDashboardStatsDto
            {
                ActiveJobPosts = Convert.ToInt32(reader["ActiveJobPosts"]),
                TotalApplicants = Convert.ToInt32(reader["TotalApplicants"]),
                ShortlistedCandidates = Convert.ToInt32(reader["ShortlistedCandidates"]),
                InterviewsScheduled = Convert.ToInt32(reader["InterviewsScheduled"]),
                SelectedCandidates = Convert.ToInt32(reader["SelectedCandidates"])
            },
            cancellationToken);

        return result ?? throw new KeyNotFoundException("Recruiter profile not found.");
    }

    public async Task<RecruiterCompanyProfileDto> GetCompanyProfileAsync(
        ulong userId,
        CancellationToken cancellationToken = default)
    {
        var result = await spReader.QuerySingleOrDefaultAsync(
            "sp_Recruiter_GetCompanyProfile",
            [new MySqlParameter("p_UserId", userId)],
            MapProfile,
            cancellationToken);

        return result ?? throw new KeyNotFoundException("Recruiter company profile not found.");
    }

    public async Task<RecruiterCompanyProfileDto> UpdateCompanyProfileAsync(
        ulong userId,
        UpdateRecruiterCompanyProfileRequest request,
        string? ipAddress,
        CancellationToken cancellationToken = default)
    {
        var result = await spReader.QuerySingleOrDefaultAsync(
            "sp_Recruiter_UpdateCompanyProfile",
            [
                new MySqlParameter("p_UserId", userId),
                new MySqlParameter("p_RecruiterName", request.RecruiterName),
                new MySqlParameter("p_PhoneNumber", (object?)request.PhoneNumber ?? DBNull.Value),
                new MySqlParameter("p_Designation", request.Designation),
                new MySqlParameter("p_CompanyName", request.CompanyName),
                new MySqlParameter("p_RegistrationNumber", (object?)request.RegistrationNumber ?? DBNull.Value),
                new MySqlParameter("p_Website", (object?)request.Website ?? DBNull.Value),
                new MySqlParameter("p_Industry", (object?)request.Industry ?? DBNull.Value),
                new MySqlParameter("p_Location", (object?)request.Location ?? DBNull.Value),
                new MySqlParameter("p_Description", (object?)request.Description ?? DBNull.Value),
                new MySqlParameter("p_IpAddress", (object?)ipAddress ?? DBNull.Value)
            ],
            MapProfile,
            cancellationToken);

        return result ?? throw new KeyNotFoundException("Recruiter company profile not found.");
    }

    private static RecruiterCompanyProfileDto MapProfile(DbDataReader r) => new()
    {
        RecruiterId = Convert.ToUInt64(r["RecruiterId"]),
        UserId = Convert.ToUInt64(r["UserId"]),
        RecruiterName = Convert.ToString(r["RecruiterName"]) ?? string.Empty,
        OfficialEmail = Convert.ToString(r["OfficialEmail"]) ?? string.Empty,
        PhoneNumber = r["PhoneNumber"] is DBNull ? null : Convert.ToString(r["PhoneNumber"]),
        Designation = Convert.ToString(r["Designation"]) ?? string.Empty,
        ApprovalStatus = Convert.ToString(r["ApprovalStatus"]) ?? "Pending",
        CompanyId = Convert.ToUInt64(r["CompanyId"]),
        CompanyName = Convert.ToString(r["CompanyName"]) ?? string.Empty,
        RegistrationNumber = r["RegistrationNumber"] is DBNull ? null : Convert.ToString(r["RegistrationNumber"]),
        Website = r["Website"] is DBNull ? null : Convert.ToString(r["Website"]),
        Industry = r["Industry"] is DBNull ? null : Convert.ToString(r["Industry"]),
        Location = r["Location"] is DBNull ? null : Convert.ToString(r["Location"]),
        Description = r["Description"] is DBNull ? null : Convert.ToString(r["Description"]),
        VerificationStatus = Convert.ToString(r["VerificationStatus"]) ?? "Pending",
        VerificationNotes = r["VerificationNotes"] is DBNull ? null : Convert.ToString(r["VerificationNotes"]),
        UpdatedAtUtc = Convert.ToDateTime(r["UpdatedAtUtc"])
    };
}
