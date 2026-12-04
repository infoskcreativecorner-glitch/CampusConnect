using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Services;
using Moq;
using Xunit;

namespace CampusConnect.Tests;

public sealed class EligibilityServiceTests
{
    private readonly Mock<IPipelineSpRepository> _repoMock = new();
    private readonly EligibilityService _sut;

    public EligibilityServiceTests()
    {
        _sut = new EligibilityService(_repoMock.Object);
    }

    [Fact]
    public async Task EvaluateStudentForJob_AllMandatoryCriteriaMet_ReturnsEligible()
    {
        _repoMock
            .Setup(r => r.GetEligibilityContextAsync(2, 10, It.IsAny<CancellationToken>()))
            .ReturnsAsync(CreateBaseContext(cgpa: 8.5m, arrears: 0, gradYear: 2026, deptId: 1, skillIds: [1, 2]));

        var result = await _sut.EvaluateStudentForJobAsync(2, 10);

        Assert.True(result.IsEligible);
        Assert.True(result.CanApply);
        Assert.Empty(result.UnsatisfiedMandatoryConditions);
        Assert.Equal(100, result.SkillMatchPercentage);
    }

    [Fact]
    public async Task EvaluateStudentForJob_LowCgpaAndStrictEnabled_BlocksApply()
    {
        _repoMock
            .Setup(r => r.GetEligibilityContextAsync(2, 10, It.IsAny<CancellationToken>()))
            .ReturnsAsync(CreateBaseContext(cgpa: 6.4m, arrears: 0, gradYear: 2026, deptId: 1, skillIds: [1, 2], strict: true));

        var result = await _sut.EvaluateStudentForJobAsync(2, 10);

        Assert.False(result.IsEligible);
        Assert.False(result.CanApply);
        Assert.Contains(result.UnsatisfiedMandatoryConditions, c => c.Contains("CGPA", StringComparison.OrdinalIgnoreCase));
    }

    [Fact]
    public async Task EvaluateStudentForJob_MissingPreferredSkillOnly_StillEligible()
    {
        var ctx = CreateBaseContext(
            cgpa: 8.0m,
            arrears: 0,
            gradYear: 2026,
            deptId: 1,
            skillIds: [1],
            skillRules: [new SkillRuleDto(1, "C#", "Technical", true), new SkillRuleDto(2, "Docker", "Technical", false)]);

        _repoMock.Setup(r => r.GetEligibilityContextAsync(2, 10, It.IsAny<CancellationToken>())).ReturnsAsync(ctx);

        var result = await _sut.EvaluateStudentForJobAsync(2, 10);

        Assert.True(result.IsEligible);
        Assert.True(result.CanApply);
        Assert.Single(result.UnmetPreferredConditions);
        Assert.Equal(50, result.SkillMatchPercentage);
    }

    [Fact]
    public async Task EvaluateStudentForJob_AlreadyPlacedAndMultipleOffersDisabled_ReturnsNotEligible()
    {
        var ctx = CreateBaseContext(
            cgpa: 9.0m,
            arrears: 0,
            gradYear: 2026,
            deptId: 1,
            skillIds: [1],
            placementStatus: "Placed",
            allowMultipleOffers: false);

        _repoMock.Setup(r => r.GetEligibilityContextAsync(2, 10, It.IsAny<CancellationToken>())).ReturnsAsync(ctx);

        var result = await _sut.EvaluateStudentForJobAsync(2, 10);

        Assert.False(result.IsEligible);
        Assert.False(result.CanApply);
        Assert.Contains(result.UnsatisfiedMandatoryConditions, c => c.Contains("Already placed", StringComparison.OrdinalIgnoreCase));
    }

    [Fact]
    public async Task EvaluateStudentForJob_RequireVerifiedAcademicsAndUnverified_ReturnsNotEligible()
    {
        var ctx = CreateBaseContext(
            cgpa: 8.8m,
            arrears: 0,
            gradYear: 2026,
            deptId: 1,
            skillIds: [1],
            academicsVerified: false,
            requireVerifiedAcademics: true);

        _repoMock.Setup(r => r.GetEligibilityContextAsync(2, 10, It.IsAny<CancellationToken>())).ReturnsAsync(ctx);

        var result = await _sut.EvaluateStudentForJobAsync(2, 10);

        Assert.False(result.IsEligible);
        Assert.Contains(result.UnsatisfiedMandatoryConditions, c => c.Contains("not yet verified", StringComparison.OrdinalIgnoreCase));
    }

    private static EligibilityContextData CreateBaseContext(
        decimal cgpa,
        ushort arrears,
        ushort gradYear,
        ulong deptId,
        IReadOnlyList<ulong> skillIds,
        bool strict = true,
        string placementStatus = "Unplaced",
        bool allowMultipleOffers = false,
        bool academicsVerified = true,
        bool requireVerifiedAcademics = false,
        IReadOnlyList<SkillRuleDto>? skillRules = null) => new()
        {
            StudentId = 1,
            DepartmentId = deptId,
            DepartmentName = "CSE",
            CourseId = 1,
            CourseName = "B.Tech CSE",
            GraduationYear = gradYear,
            ExperienceMonths = 0,
            PlacementStatus = placementStatus,
            CurrentCgpa = cgpa,
            ActiveArrears = arrears,
            AcademicsVerified = academicsVerified,
            RequireVerifiedAcademics = requireVerifiedAcademics,
            AllowMultipleOffers = allowMultipleOffers,
            StudentSkillIds = skillIds,
            Job = new JobSummaryDto
            {
                JobId = 10,
                Title = "Software Engineer",
                MinCgpa = 7.0m,
                IsCgpaMandatory = true,
                MaxActiveArrears = 0,
                IsArrearsMandatory = true,
                TargetGraduationYear = 2026,
                IsGraduationYearMandatory = true,
                EnforceStrictEligibility = strict
            },
            ProgramRules = [new ProgramRuleDto(1, "CSE", null, null, true)],
            SkillRules = skillRules ?? [new SkillRuleDto(1, "C#", "Technical", true)]
        };
}
