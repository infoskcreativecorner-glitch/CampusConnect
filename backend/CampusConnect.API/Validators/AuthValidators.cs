using CampusConnect.API.DTOs.Auth;
using FluentValidation;

namespace CampusConnect.API.Validators;

public sealed class RegisterStudentRequestValidator : AbstractValidator<RegisterStudentRequest>
{
    public RegisterStudentRequestValidator()
    {
        RuleFor(x => x.FullName).NotEmpty().MinimumLength(2).MaximumLength(150);
        RuleFor(x => x.Email).NotEmpty().EmailAddress().MaximumLength(255);
        RuleFor(x => x.Password).NotEmpty().MinimumLength(8).MaximumLength(128);
        RuleFor(x => x.PhoneNumber).NotEmpty().MinimumLength(10).MaximumLength(25);
        RuleFor(x => x.CollegeId).GreaterThan(0UL);
        RuleFor(x => x.DepartmentId).GreaterThan(0UL);
        RuleFor(x => x.CourseId).GreaterThan(0UL);
        RuleFor(x => x.GraduationYear).InclusiveBetween((ushort)2020, (ushort)2035);
    }
}

public sealed class RegisterRecruiterRequestValidator : AbstractValidator<RegisterRecruiterRequest>
{
    public RegisterRecruiterRequestValidator()
    {
        RuleFor(x => x.RecruiterName).NotEmpty().MinimumLength(2).MaximumLength(150);
        RuleFor(x => x.OfficialEmail).NotEmpty().EmailAddress().MaximumLength(255);
        RuleFor(x => x.Password).NotEmpty().MinimumLength(8).MaximumLength(128);
        RuleFor(x => x.Phone).NotEmpty().MinimumLength(10).MaximumLength(25);
        RuleFor(x => x.CompanyName).NotEmpty().MinimumLength(2).MaximumLength(200);
        RuleFor(x => x.Designation).NotEmpty().MinimumLength(2).MaximumLength(120);
        RuleFor(x => x.CompanyWebsite)
            .NotEmpty()
            .Must(uri => Uri.TryCreate(uri, UriKind.Absolute, out _))
            .WithMessage("CompanyWebsite must be a valid URL.");
    }
}

public sealed class LoginRequestValidator : AbstractValidator<LoginRequest>
{
    public LoginRequestValidator()
    {
        RuleFor(x => x.Email).NotEmpty().EmailAddress();
        RuleFor(x => x.Password).NotEmpty().MinimumLength(6);
    }
}

public sealed class RefreshTokenRequestValidator : AbstractValidator<RefreshTokenRequest>
{
    public RefreshTokenRequestValidator()
    {
        RuleFor(x => x.RefreshToken).NotEmpty();
    }
}

public sealed class ForgotPasswordRequestValidator : AbstractValidator<ForgotPasswordRequest>
{
    public ForgotPasswordRequestValidator()
    {
        RuleFor(x => x.Email).NotEmpty().EmailAddress();
    }
}

public sealed class ResetPasswordRequestValidator : AbstractValidator<ResetPasswordRequest>
{
    public ResetPasswordRequestValidator()
    {
        RuleFor(x => x.Token).NotEmpty();
        RuleFor(x => x.NewPassword).NotEmpty().MinimumLength(8).MaximumLength(128);
    }
}
