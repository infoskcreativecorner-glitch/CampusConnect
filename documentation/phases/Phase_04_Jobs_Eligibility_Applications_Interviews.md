# Phase 4: Jobs, Smart Eligibility, Applications, Interviews & Placements

## Objectives
- Implement Recruiter job posting + Admin job moderation.
- Implement backend Smart Eligibility Engine (`GET /api/v1/jobs/{id}/eligibility`) with mandatory vs. preferred criteria.
- Implement duplicate-safe `JobApplications`, `ApplicationStatusHistory`, mandatory rejection reasons, multi-round `Interviews`, and `Placements`.

## Acceptance Criteria
- Ineligible students cannot apply when strict eligibility is enabled.
- Duplicate `(JobId, StudentId)` applications are blocked.
- Recruiters cannot access another company's applicants or resumes.
- Selecting a candidate creates a valid `Placements` record.
