using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;

namespace CampusConnect.API.Services;

/// <summary>
/// Backend source-of-truth Smart Eligibility Engine comparing student academic,
/// program, experience, and skill profile against job criteria.
/// </summary>
public sealed class EligibilityService(IPipelineSpRepository pipelineRepository) : IEligibilityService
{
    public async Task<EligibilityEvaluationDto> EvaluateStudentForJobAsync(
        ulong userId,
        ulong jobId,
        CancellationToken cancellationToken = default)
    {
        var ctx = await pipelineRepository.GetEligibilityContextAsync(userId, jobId, cancellationToken);
        var job = ctx.Job ?? throw new KeyNotFoundException("Job posting not found.");

        var satisfied = new List<string>();
        var unsatisfiedMandatory = new List<string>();
        var unmetPreferred = new List<string>();

        void Record(bool passed, bool isMandatory, string passText, string failText)
        {
            if (passed) satisfied.Add(passText);
            else if (isMandatory) unsatisfiedMandatory.Add(failText);
            else unmetPreferred.Add(failText);
        }

        // 1. Placement policy check
        if (string.Equals(ctx.PlacementStatus, "Placed", StringComparison.OrdinalIgnoreCase) && !ctx.AllowMultipleOffers)
        {
            unsatisfiedMandatory.Add("Already placed (campus policy limits to one offer).");
        }

        // 2. Academic verification check if enforced by SystemSettings
        if (ctx.RequireVerifiedAcademics)
        {
            Record(
                ctx.AcademicsVerified,
                true,
                "Academic records verified by Admin.",
                "Current academic record is not yet verified by Admin.");
        }

        // 3. CGPA check
        if (job.MinCgpa.HasValue)
        {
            var hasCgpa = ctx.CurrentCgpa.HasValue && ctx.CurrentCgpa.Value >= job.MinCgpa.Value;
            Record(
                hasCgpa,
                job.IsCgpaMandatory,
                $"CGPA {ctx.CurrentCgpa:0.00} meets minimum {job.MinCgpa:0.00}.",
                ctx.CurrentCgpa.HasValue
                    ? $"CGPA {ctx.CurrentCgpa:0.00} is below required {job.MinCgpa:0.00}."
                    : $"Current CGPA not submitted (minimum {job.MinCgpa:0.00} required).");
        }

        // 4. Active arrears check
        if (job.MaxActiveArrears.HasValue)
        {
            var hasRecord = ctx.ActiveArrears.HasValue;
            var ok = hasRecord && ctx.ActiveArrears!.Value <= job.MaxActiveArrears.Value;
            Record(
                ok,
                job.IsArrearsMandatory,
                $"Active arrears ({ctx.ActiveArrears}) within limit (max {job.MaxActiveArrears}).",
                hasRecord
                    ? $"Active arrears ({ctx.ActiveArrears}) exceed limit (max {job.MaxActiveArrears})."
                    : $"Current academic arrears not submitted (max {job.MaxActiveArrears} allowed).");
        }

        // 5. Graduation year check
        if (job.TargetGraduationYear.HasValue)
        {
            var yearMatch = ctx.GraduationYear == job.TargetGraduationYear.Value;
            Record(
                yearMatch,
                job.IsGraduationYearMandatory,
                $"Graduation batch {ctx.GraduationYear} matches target {job.TargetGraduationYear}.",
                $"Graduation batch {ctx.GraduationYear} does not match target {job.TargetGraduationYear}.");
        }

        // 6. Experience check
        if (job.MinExperienceMonths.HasValue && job.MinExperienceMonths.Value > 0)
        {
            var expOk = ctx.ExperienceMonths >= job.MinExperienceMonths.Value;
            Record(
                expOk,
                job.IsExperienceMandatory,
                $"Experience ({ctx.ExperienceMonths} mos) meets requirement ({job.MinExperienceMonths} mos).",
                $"Experience ({ctx.ExperienceMonths} mos) below {job.MinExperienceMonths} months.");
        }

        // 7. Eligible departments / courses check
        if (ctx.ProgramRules.Count > 0)
        {
            var mandatoryPrograms = ctx.ProgramRules.Where(p => p.IsMandatory).ToList();
            if (mandatoryPrograms.Count > 0)
            {
                var matchesMandatory = mandatoryPrograms.Any(p =>
                    (p.CourseId.HasValue && p.CourseId.Value == ctx.CourseId) ||
                    (!p.CourseId.HasValue && p.DepartmentId.HasValue && p.DepartmentId.Value == ctx.DepartmentId));

                Record(
                    matchesMandatory,
                    true,
                    $"Program ({ctx.DepartmentName} / {ctx.CourseName}) is eligible.",
                    $"Your program ({ctx.DepartmentName} / {ctx.CourseName}) is not in eligible branches.");
            }
        }

        // 8. Required vs preferred skills check
        var studentSkills = ctx.StudentSkillIds.ToHashSet();
        var matchedSkills = 0;
        foreach (var rule in ctx.SkillRules)
        {
            var hasSkill = studentSkills.Contains(rule.SkillId);
            if (hasSkill) matchedSkills++;

            Record(
                hasSkill,
                rule.IsMandatory,
                $"Has skill: {rule.SkillName}.",
                $"Missing skill: {rule.SkillName}.");
        }

        var skillMatchPct = ctx.SkillRules.Count == 0
            ? 100
            : (int)Math.Round(matchedSkills * 100.0 / ctx.SkillRules.Count);

        var isEligible = unsatisfiedMandatory.Count == 0;
        var canApply = isEligible || !job.EnforceStrictEligibility;

        return new EligibilityEvaluationDto
        {
            JobId = job.JobId,
            JobTitle = job.Title,
            IsEligible = isEligible,
            CanApply = canApply,
            EnforceStrictEligibility = job.EnforceStrictEligibility,
            SkillMatchPercentage = skillMatchPct,
            SatisfiedConditions = satisfied,
            UnsatisfiedMandatoryConditions = unsatisfiedMandatory,
            UnmetPreferredConditions = unmetPreferred
        };
    }
}
