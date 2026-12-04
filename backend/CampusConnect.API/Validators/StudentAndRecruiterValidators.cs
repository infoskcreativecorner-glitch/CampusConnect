using CampusConnect.API.DTOs.Recruiter;
using CampusConnect.API.DTOs.Student;
using FluentValidation;

namespace CampusConnect.API.Validators;

public sealed class UpdateStudentProfileRequestValidator : AbstractValidator<UpdateStudentProfileRequest>
{
    public UpdateStudentProfileRequestValidator()
    {
        RuleFor(x => x.FullName).NotEmpty().MinimumLength(2).MaximumLength(150);
        RuleFor(x => x.PhoneNumber).MaximumLength(25);
        RuleFor(x => x.RegisterNumber).MaximumLength(60);
        RuleFor(x => x.Gender)
            .Must(g => string.IsNullOrEmpty(g) || g is "Male" or "Female" or "Other" or "PreferNotToSay")
            .WithMessage("Gender must be Male, Female, Other, or PreferNotToSay.");
        RuleFor(x => x.Address).MaximumLength(500);
        RuleFor(x => x.LinkedInUrl).Must(BeNullOrValidUrl).WithMessage("LinkedInUrl must be a valid URL.");
        RuleFor(x => x.GitHubUrl).Must(BeNullOrValidUrl).WithMessage("GitHubUrl must be a valid URL.");
        RuleFor(x => x.PortfolioUrl).Must(BeNullOrValidUrl).WithMessage("PortfolioUrl must be a valid URL.");
        RuleFor(x => x.ExperienceMonths).LessThanOrEqualTo((ushort)240);
    }

    private static bool BeNullOrValidUrl(string? url) =>
        string.IsNullOrWhiteSpace(url) || Uri.TryCreate(url, UriKind.Absolute, out _);
}

public sealed class SaveAcademicRecordRequestValidator : AbstractValidator<SaveAcademicRecordRequest>
{
    public SaveAcademicRecordRequestValidator()
    {
        RuleFor(x => x.QualificationLevel)
            .NotEmpty()
            .Must(l => l is "Class10" or "Class12" or "Diploma" or "UG" or "PG")
            .WithMessage("QualificationLevel must be Class10, Class12, Diploma, UG, or PG.");
        RuleFor(x => x.InstitutionName).NotEmpty().MinimumLength(2).MaximumLength(200);
        RuleFor(x => x.BoardOrUniversity).MaximumLength(200);
        RuleFor(x => x.Cgpa).InclusiveBetween(0m, 10m).When(x => x.Cgpa.HasValue);
        RuleFor(x => x.Percentage).InclusiveBetween(0m, 100m).When(x => x.Percentage.HasValue);
        RuleFor(x => x).Must(x => x.Cgpa.HasValue || x.Percentage.HasValue)
            .WithMessage("Provide either CGPA or Percentage.");
        RuleFor(x => x.PassingYear).InclusiveBetween((ushort)2000, (ushort)2035).When(x => x.PassingYear.HasValue);
    }
}

public sealed class AddStudentSkillRequestValidator : AbstractValidator<AddStudentSkillRequest>
{
    public AddStudentSkillRequestValidator()
    {
        RuleFor(x => x.SkillId).GreaterThan(0UL);
        RuleFor(x => x.ProficiencyLevel)
            .NotEmpty()
            .Must(p => p is "Beginner" or "Intermediate" or "Advanced")
            .WithMessage("ProficiencyLevel must be Beginner, Intermediate, or Advanced.");
    }
}

public sealed class UpdateRecruiterCompanyProfileRequestValidator : AbstractValidator<UpdateRecruiterCompanyProfileRequest>
{
    public UpdateRecruiterCompanyProfileRequestValidator()
    {
        RuleFor(x => x.RecruiterName).NotEmpty().MinimumLength(2).MaximumLength(150);
        RuleFor(x => x.Designation).NotEmpty().MinimumLength(2).MaximumLength(120);
        RuleFor(x => x.CompanyName).NotEmpty().MinimumLength(2).MaximumLength(200);
        RuleFor(x => x.Website)
            .Must(url => string.IsNullOrWhiteSpace(url) || Uri.TryCreate(url, UriKind.Absolute, out _))
            .WithMessage("Website must be a valid URL.");
    }
}
