# Software Requirements Specification (SRS)
## CampusConnect – Smart Campus Placement Management System
**Version:** 1.0 · **Organization:** SK Creative Corner

---

## 1. Purpose & Scope
CampusConnect centralizes student placement readiness, recruiter job postings, automated eligibility verification, multi-round interview coordination, and placement analytics across three role-based portals: **Student**, **Recruiter**, and **Admin**.

---

## 2. User Classes & Responsibilities
1. **Student:** Registers publicly, maintains personal/academic/skill profiles, uploads versioned PDF resumes, checks backend-verified eligibility, applies once per job, tracks status history and interviews, and views final placement offers.
2. **Recruiter:** Registers with company details (`Pending` until Admin approval), manages company profile, posts jobs with mandatory/preferred eligibility rules, screens own-company applicants, downloads authorized resumes, schedules multi-round interviews, updates results, and selects candidates.
3. **Placement Admin:** Seeded securely (`no public Admin signup`); manages students, approves/rejects recruiters, verifies companies and student academic records, maintains academic masters (`Colleges`, `Departments`, `Courses`, `Skills`), moderates job postings, monitors applications/interviews/placements, configures `SystemSettings`, and exports Excel/PDF reports.

---

## 3. Functional Requirements
- **FR-01 Authentication & Security:** PBKDF2 Identity password hashing, JWT Bearer access tokens, refresh token rotation & logout revocation, forgot/reset password flow, and rate-limited auth endpoints (`10 req/min`).
- **FR-02 Smart Eligibility Checker:** Backend compares student CGPA, active arrears, graduation batch, experience, department/course, skills (mandatory vs. preferred), and campus policies (`AllowMultipleOffers`, `RequireVerifiedAcademicsForApply`).
- **FR-03 Job Application Lifecycle:** Enforces unique `(JobId, StudentId)` constraint, status progression (`Applied` → `UnderReview` → `Shortlisted` → `InterviewScheduled` → `Selected` / `Rejected`), full `ApplicationStatusHistory`, mandatory rejection reason, and placement creation solely upon `Selected`.
- **FR-04 Multi-Round Interviews:** Supports multiple sequential rounds (`RoundNumber`), `Online`/`Offline` modes, instructions, feedback, and pass/fail results.
- **FR-05 Analytics & Exports:** Dynamic MySQL-driven Recharts visualizations across 7 dimensions plus `.xlsx` (ClosedXML) and `.pdf` (QuestPDF) downloads.

---

## 4. Non-Functional & Architectural Requirements
- **NFR-01 Data Access Governance:** All API data operations execute via versioned MySQL Stored Procedures and Views through `SpReader.cs` (zero inline SQL in services/controllers).
- **NFR-02 Security & Isolation:** Strict backend ownership verification (`CompanyId` / `UserId` extracted from JWT claims), PDF magic-byte validation (`%PDF-`) stored outside `wwwroot`, and redacted rolling logs (`Logs/`).
- **NFR-03 Time & Encoding:** UTC `DATETIME(6)` storage with local browser rendering; `utf8mb4_unicode_ci` database charset.
- **NFR-04 Responsiveness & UI:** Unified Navy/Blue/Slate design system across desktop, tablet, and mobile breakpoints with loading, error, and empty states.
