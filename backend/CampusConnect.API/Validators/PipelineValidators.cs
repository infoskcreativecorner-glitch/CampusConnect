using CampusConnect.API.DTOs.Pipeline;
using FluentValidation;

namespace CampusConnect.API.Validators;

public sealed class SaveJobRequestValidator : AbstractValidator<SaveJobRequest>
{
    public SaveJobRequestValidator()
    {
        RuleFor(x => x.Title).NotEmpty().MinimumLength(3).MaximumLength(200);
        RuleFor(x => x.Description).NotEmpty().MinimumLength(10);
        RuleFor(x => x.JobType).NotEmpty().Must(v => v is "FullTime" or "Internship" or "PartTime" or "Contract");
        RuleFor(x => x.WorkMode).NotEmpty().Must(v => v is "OnSite" or "Hybrid" or "Remote");
        RuleFor(x => x.Location).NotEmpty().MaximumLength(200);
        RuleFor(x => x.OpeningsCount).GreaterThan(0U);
        RuleFor(x => x.ApplicationDeadlineUtc).GreaterThan(DateTime.UtcNow.AddMinutes(-5))
            .WithMessage("Application deadline must be in the future.");
        RuleFor(x => x.SalaryMax)
            .GreaterThanOrEqualTo(x => x.SalaryMin!.Value)
            .When(x => x.SalaryMin.HasValue && x.SalaryMax.HasValue);
        RuleFor(x => x.MinCgpa).InclusiveBetween(0m, 10m).When(x => x.MinCgpa.HasValue);
    }
}

public sealed class ModerateJobRequestValidator : AbstractValidator<ModerateJobRequest>
{
    public ModerateJobRequestValidator()
    {
        RuleFor(x => x.Decision).NotEmpty().Must(d => d is "Active" or "Rejected" or "Closed");
        RuleFor(x => x.Notes).MaximumLength(500);
    }
}

public sealed class ApplyJobRequestValidator : AbstractValidator<ApplyJobRequest>
{
    public ApplyJobRequestValidator()
    {
        RuleFor(x => x.JobId).GreaterThan(0UL);
        RuleFor(x => x.ResumeId).GreaterThan(0UL);
    }
}

public sealed class UpdateApplicationStatusRequestValidator : AbstractValidator<UpdateApplicationStatusRequest>
{
    public UpdateApplicationStatusRequestValidator()
    {
        RuleFor(x => x.NewStatus)
            .NotEmpty()
            .Must(s => s is "UnderReview" or "Shortlisted" or "InterviewScheduled" or "Selected" or "Rejected");
        RuleFor(x => x.RejectionReason)
            .NotEmpty()
            .When(x => x.NewStatus == "Rejected")
            .WithMessage("Rejection reason is required when rejecting an application.");
    }
}

public sealed class ScheduleInterviewRequestValidator : AbstractValidator<ScheduleInterviewRequest>
{
    public ScheduleInterviewRequestValidator()
    {
        RuleFor(x => x.ApplicationId).GreaterThan(0UL);
        RuleFor(x => x.RoundName).NotEmpty().MaximumLength(100);
        RuleFor(x => x.DurationMinutes).InclusiveBetween((ushort)10, (ushort)480);
        RuleFor(x => x.Mode).NotEmpty().Must(m => m is "Online" or "Offline");
        RuleFor(x => x.MeetingLinkOrVenue).NotEmpty().MaximumLength(500);
    }
}

public sealed class UpdateInterviewRequestValidator : AbstractValidator<UpdateInterviewRequest>
{
    public UpdateInterviewRequestValidator()
    {
        RuleFor(x => x.Mode).Must(m => m is null or "Online" or "Offline");
        RuleFor(x => x.Status).Must(s => s is null or "Scheduled" or "Completed" or "Cancelled" or "Rescheduled");
        RuleFor(x => x.Result).Must(r => r is null or "Pending" or "Passed" or "Failed");
    }
}
