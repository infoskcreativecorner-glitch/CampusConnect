using CampusConnect.API.DTOs.Admin;
using FluentValidation;

namespace CampusConnect.API.Validators;

public sealed class UpdateRecruiterApprovalRequestValidator : AbstractValidator<UpdateRecruiterApprovalRequest>
{
    public UpdateRecruiterApprovalRequestValidator()
    {
        RuleFor(x => x.ApprovalStatus)
            .NotEmpty()
            .Must(s => s is "Approved" or "Rejected")
            .WithMessage("ApprovalStatus must be Approved or Rejected.");
        RuleFor(x => x.Notes).MaximumLength(500);
    }
}

public sealed class UpdateCompanyVerificationRequestValidator : AbstractValidator<UpdateCompanyVerificationRequest>
{
    public UpdateCompanyVerificationRequestValidator()
    {
        RuleFor(x => x.VerificationStatus)
            .NotEmpty()
            .Must(s => s is "Verified" or "Rejected")
            .WithMessage("VerificationStatus must be Verified or Rejected.");
        RuleFor(x => x.Notes).MaximumLength(500);
    }
}

public sealed class SaveDepartmentRequestValidator : AbstractValidator<SaveDepartmentRequest>
{
    public SaveDepartmentRequestValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MinimumLength(2).MaximumLength(150);
        RuleFor(x => x.Code).NotEmpty().MinimumLength(2).MaximumLength(30);
    }
}

public sealed class SaveCourseRequestValidator : AbstractValidator<SaveCourseRequest>
{
    public SaveCourseRequestValidator()
    {
        RuleFor(x => x.DepartmentId).GreaterThan(0UL);
        RuleFor(x => x.Name).NotEmpty().MinimumLength(2).MaximumLength(150);
        RuleFor(x => x.Code).NotEmpty().MinimumLength(2).MaximumLength(30);
        RuleFor(x => x.DegreeLevel)
            .NotEmpty()
            .Must(d => d is "Diploma" or "UG" or "PG" or "PhD")
            .WithMessage("DegreeLevel must be Diploma, UG, PG, or PhD.");
        RuleFor(x => x.DurationYears).InclusiveBetween((byte)1, (byte)6);
    }
}

public sealed class SaveSkillRequestValidator : AbstractValidator<SaveSkillRequest>
{
    public SaveSkillRequestValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MinimumLength(1).MaximumLength(100);
        RuleFor(x => x.Category)
            .NotEmpty()
            .Must(c => c is "Technical" or "Soft")
            .WithMessage("Category must be Technical or Soft.");
    }
}
