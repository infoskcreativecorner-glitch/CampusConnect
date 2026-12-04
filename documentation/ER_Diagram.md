# CampusConnect – Database Entity-Relationship (ER) Diagram

**Database Engine:** MySQL 8.4 LTS (`InnoDB`, `utf8mb4_unicode_ci`)  
**Schema Name:** `campusconnect` (`23` Tables, `39` Foreign Keys)

---

## 1. Entity-Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ REFRESHTOKENS : owns
    USERS ||--o{ AUDITLOGS : performs
    USERS ||--o{ NOTIFICATIONS : receives
    USERS ||--o| STUDENTS : has_profile
    USERS ||--o| RECRUITERS : has_profile
    USERS ||--o{ SYSTEMSETTINGS : updates

    COLLEGES ||--o{ STUDENTS : enrolls
    DEPARTMENTS ||--o{ COURSES : offers
    DEPARTMENTS ||--o{ STUDENTS : contains
    COURSES ||--o{ STUDENTS : enrolled_in

    STUDENTS ||--o{ ACADEMICRECORDS : has
    STUDENTS ||--o{ STUDENTSKILLS : possesses
    SKILLS ||--o{ STUDENTSKILLS : tagged_in
    STUDENTS ||--o{ RESUMES : uploads

    COMPANIES ||--o{ RECRUITERS : employs
    COMPANIES ||--o{ JOBS : posts
    RECRUITERS ||--o{ JOBS : creates

    JOBS ||--|| JOBELIGIBILITY : defines
    JOBS ||--o{ JOBELIGIBLEPROGRAMS : restricts_to
    DEPARTMENTS ||--o{ JOBELIGIBLEPROGRAMS : eligible_in
    COURSES ||--o{ JOBELIGIBLEPROGRAMS : eligible_in
    JOBS ||--o{ JOBREQUIREDSKILLS : requires
    SKILLS ||--o{ JOBREQUIREDSKILLS : required_for

    JOBS ||--o{ JOBAPPLICATIONS : receives
    STUDENTS ||--o{ JOBAPPLICATIONS : submits
    RESUMES ||--o{ JOBAPPLICATIONS : attached_to
    JOBAPPLICATIONS ||--o{ APPLICATIONSTATUSHISTORY : logs
    JOBAPPLICATIONS ||--o{ INTERVIEWS : schedules
    JOBAPPLICATIONS ||--o| PLACEMENTS : results_in
    STUDENTS ||--o{ PLACEMENTS : placed_in
    COMPANIES ||--o{ PLACEMENTS : hires_via
    JOBS ||--o{ PLACEMENTS : fills
```

---

## 2. Key Integrity Constraints
- **Unique Email & Identity:** `uk_users_email` on `users.Email`; 1-to-1 `uk_students_userid` and `uk_recruiters_userid`.
- **Duplicate Application Guard:** `uk_jobapplications_job_student` on `(JobId, StudentId)` in `jobapplications`.
- **Duplicate Skill Guard:** `uk_studentskills_student_skill` and `uk_jobrequiredskills_job_skill`.
- **Unique Interview Round:** `uk_interviews_app_round` on `(ApplicationId, RoundNumber)`.
- **Valid Placement Origin:** `uk_placements_applicationid` ensures each placement maps 1-to-1 with a valid `Selected` `jobapplications` record.
- **UTC Timestamps:** All `DATETIME(6)` columns store UTC timestamps (`UTC_TIMESTAMP(6)`).
