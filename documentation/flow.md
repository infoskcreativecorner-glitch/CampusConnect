# CampusConnect – Complete Project Flow

This document defines the end-to-end operational flows across **Student**, **Recruiter**, and **Admin** roles.

---

## 1. High-Level Placement Lifecycle

```mermaid
flowchart TD
    A["1. Student Registers & Builds Profile"] --> B["2. Admin Verifies Student Academics & Masters"]
    C["3. Recruiter Registers with Company"] --> D["4. Admin Approves Recruiter & Verifies Company"]
    D --> E["5. Recruiter Posts Job + Eligibility Criteria"]
    E --> F{"6. Admin Job Moderation"}
    F -->|"Approved"| G["Job Status: Active"]
    F -->|"Rejected"| E
    G --> H["7. Student Checks Smart Eligibility"]
    H -->|"Eligible"| I["8. Student Applies with Resume Version"]
    I --> J["9. Recruiter Screens & Shortlists"]
    J --> K["10. Multi-Round Interview Scheduling"]
    K --> L{"11. Final Decision"}
    L -->|"Selected"| M["Create Placement Record & Notify"]
    L -->|"Rejected"| N["Record Mandatory Reason & Notify"]
    M --> O["12. Admin Analytics & Excel/PDF Reports"]
```

---

## 2. Authentication & Recruiter Approval Flow

```mermaid
sequenceDiagram
    actor User
    participant UI as React Auth UI
    participant API as AuthController
    participant DB as MySQL (campusconnect)

    User->>UI: Submit Registration (Student or Recruiter)
    UI->>API: POST /api/v1/auth/register/*
    API->>DB: Insert Users + Students OR (Companies + Recruiters[Pending])
    alt Role == Student
        API-->>UI: 201 Created (Can log in immediately)
    else Role == Recruiter
        API-->>UI: 201 Created (ApprovalStatus = Pending)
    end

    User->>UI: POST /api/v1/auth/login
    API->>DB: Verify PasswordHash & IsActive
    alt Recruiter ApprovalStatus != Approved
        API-->>UI: 403 Forbidden ("Pending Admin Approval")
    else Valid & Active
        API->>DB: Save RefreshToken hash
        API-->>UI: 200 OK (JWT Access Token + Refresh Token + Role)
        UI-->>User: Redirect to /student | /recruiter | /admin dashboard
    end
```

---

## 3. Smart Eligibility Engine Flow (Backend Source of Truth)

When a student opens a job (`GET /api/v1/jobs/{id}/eligibility`) or submits an application (`POST /api/v1/applications`):
1. Fetch `Students` profile (`DepartmentId`, `CourseId`, `GraduationYear`, `ExperienceMonths`, `PlacementStatus`).
2. Fetch `AcademicRecords` (current/verified `CGPA` and `ActiveArrears`) and `StudentSkills`.
3. Fetch `JobEligibility`, `JobEligiblePrograms`, and `JobRequiredSkills`.
4. Evaluate each configured rule separately:
   - **Mandatory checks** (e.g., `MinCGPA`, `MaxActiveArrears`, `TargetGraduationYear`, mandatory `Department`/`Course`, mandatory `Skills`).
   - **Preferred checks** (bonus match indicators that do not block applying).
5. Return structured result:
   - `isEligible: boolean`
   - `satisfiedConditions: string[]`
   - `unsatisfiedMandatoryConditions: string[]`
   - `unmetPreferredConditions: string[]`
   - `skillMatchPercentage: number`
6. When `EnforceStrictEligibility == true`, `POST /api/v1/applications` rejects ineligible students with `400 Bad Request`.

---

## 4. Job Application Status State Machine

```mermaid
stateDiagram-v2
    [*] --> Applied: Student submits with ResumeId
    Applied --> UnderReview: Recruiter opens review
    Applied --> Rejected: Mandatory rejection reason
    UnderReview --> Shortlisted: Meets screening
    UnderReview --> Rejected: Mandatory rejection reason
    Shortlisted --> InterviewScheduled: Interview round created
    Shortlisted --> Rejected: Mandatory rejection reason
    InterviewScheduled --> InterviewScheduled: Next interview round
    InterviewScheduled --> Selected: Final offer confirmed
    InterviewScheduled --> Rejected: Failed round + reason
    Selected --> [*]: Placements record created
    Rejected --> [*]
```

**Invariants enforced by backend:**
- One application per `(JobId, StudentId)` (`uk_jobapplications_job_student`).
- Every transition inserts a row into `ApplicationStatusHistory` with `FromStatus`, `ToStatus`, `ChangedByUserId`, `Remarks`, and UTC timestamp.
- Rejections require a non-empty `RejectionReason`.
- A `Placements` record is created **only** when transitioning to `Selected`.

---

## 5. Multi-Round Interview & Resume Security Flow
- **Interviews:** Recruiters create `RoundNumber = 1, 2, ...` under `Interviews` (`Online` with meeting link or `Offline` with venue). Updates automatically notify the student.
- **Resume Access:** Resumes are stored outside `wwwroot` (`Storage/Resumes`). Downloads pass through `GET /api/v1/students/resumes/{id}/download` or `GET /api/v1/recruiter/resumes/{resumeId}/download` after verifying either student ownership, Admin role, or that the recruiter's company owns a `JobApplication` referencing that `ResumeId`.
