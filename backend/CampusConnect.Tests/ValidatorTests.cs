using CampusConnect.API.DTOs.Auth;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Validators;
using Xunit;

namespace CampusConnect.Tests;

public sealed class ValidatorTests
{
    [Fact]
    public void UpdateApplicationStatusValidator_RejectWithoutReason_FailsValidation()
    {
        var validator = new UpdateApplicationStatusRequestValidator();
        var result = validator.Validate(new UpdateApplicationStatusRequest("Rejected", null, "", null, null));

        Assert.False(result.IsValid);
        Assert.Contains(result.Errors, e => e.PropertyName == nameof(UpdateApplicationStatusRequest.RejectionReason));
    }

    [Fact]
    public void UpdateApplicationStatusValidator_RejectWithReason_PassesValidation()
    {
        var validator = new UpdateApplicationStatusRequestValidator();
        var result = validator.Validate(new UpdateApplicationStatusRequest("Rejected", null, "Insufficient SQL depth", null, null));

        Assert.True(result.IsValid);
    }

    [Fact]
    public void SaveJobValidator_MaxSalaryLowerThanMinSalary_FailsValidation()
    {
        var validator = new SaveJobRequestValidator();
        var req = new SaveJobRequest(
            "Developer",
            "Build scalable APIs and React frontends.",
            "FullTime",
            "OnSite",
            "Chennai",
            SalaryMin: 800000,
            SalaryMax: 500000,
            Currency: "INR",
            OpeningsCount: 2,
            ApplicationDeadlineUtc: DateTime.UtcNow.AddDays(10),
            SaveAsDraft: false,
            MinCgpa: 7.0m,
            IsCgpaMandatory: true,
            MaxActiveArrears: 0,
            IsArrearsMandatory: true,
            TargetGraduationYear: 2026,
            IsGraduationYearMandatory: true,
            MinExperienceMonths: 0,
            IsExperienceMandatory: false,
            EnforceStrictEligibility: true,
            ProgramRules: [],
            SkillRules: []);

        var result = validator.Validate(req);
        Assert.False(result.IsValid);
    }

    [Fact]
    public void RegisterRecruiterValidator_InvalidWebsite_FailsValidation()
    {
        var validator = new RegisterRecruiterRequestValidator();
        var result = validator.Validate(new RegisterRecruiterRequest(
            "HR",
            "hr@company.com",
            "Password@123",
            "9876543210",
            "Company",
            "Manager",
            "not-a-valid-url"));

        Assert.False(result.IsValid);
    }
}
