# CampusConnect – Implementation Checklist & Architecture Guide

## Phase 1 (Completed – Architecture & Scaffolding)
- [x] MySQL 8.4 database `campusconnect` with 23 normalized tables (`database/`)
- [x] ASP.NET Core 9 Web API architecture (`backend/CampusConnect.API`)
- [x] React + TypeScript + Vite + Tailwind CSS UI architecture (`frontend/`)
- [x] Unified `ApiResponse<T>`, JWT + Role Policies, CORS, Auth Rate Limiting, Swagger, and `GlobalExceptionMiddleware`
- [x] Role-protected routing (`Student`, `Recruiter`, `Admin`) and unified Navy/Blue SaaS dashboard shell

---

## What Needs to Be Implemented (Phases 2–6)

### Phase 2: Entities, EF Core Mappings & Authentication
1. **EF Core Entity Models & Configurations (`Entities/`, `Data/Configurations/`):**
   - Map all 23 MySQL tables (`ToTable("users")`, etc.) with `Fluent API` matching the exact FK, unique, and index rules.
   - Add `DbSeeder` for default `Admin`, `Colleges`, `Departments`, `Courses`, `Skills`, and `SystemSettings`.
2. **Authentication & Authorization (`AuthController`, `AuthService`, `TokenService`):**
   - `POST /api/v1/auth/register/student` (creates `Users` + `Students`)
   - `POST /api/v1/auth/register/recruiter` (creates `Users` + `Companies` + `Recruiters` in `Pending` state)
   - `POST /api/v1/auth/login` (BCrypt/Identity password verification + JWT + `RefreshTokens`)
   - `POST /api/v1/auth/refresh` & `POST /api/v1/auth/logout` (token rotation & revocation)
   - `POST /api/v1/auth/forgot-password` & `POST /api/v1/auth/reset-password`
   - Enforce: Recruiter login/posting blocked until Admin approval; Admin cannot register publicly.

### Phase 3: Role Dashboards & Master Management
1. **Student Profile & Resume (`StudentsController`, `ResumesController`):**
   - View/update personal profile, academic records (`Class10`/`Class12`/`UG`/`PG`), and skills (`StudentSkills`).
   - Upload PDF resumes (validated by MIME/header + max size) saved outside `wwwroot` under `Storage/Resumes`, served only via authorized download endpoint.
2. **Recruiter & Company Profile (`RecruitersController`, `CompaniesController`):**
   - Manage company profile and verification details.
3. **Admin Master & Approval Controls (`AdminController`):**
   - Student account activation/deactivation & academic record verification.
   - Recruiter approval/rejection + Company verification.
   - CRUD for `Colleges`, `Departments`, `Courses`, and `Skills`.
   - Live SQL-aggregated dashboard KPIs for all 3 roles.

### Phase 4: Jobs, Smart Eligibility Engine, Applications, Interviews & Placements
1. **Jobs & Eligibility (`JobsController`, `EligibilityService`):**
   - Recruiter job creation/editing/closing with `JobEligibility`, `JobEligiblePrograms`, and `JobRequiredSkills` (mandatory vs. preferred).
   - Admin job moderation (`PendingApproval` → `Active` / `Rejected`).
   - Student job search/filter + `GET /api/v1/jobs/{id}/eligibility` returning matched and unmet conditions.
2. **Job Applications (`ApplicationsController`):**
   - `POST /api/v1/applications` enforcing: active job, deadline check, eligibility check, duplicate prevention (`(JobId, StudentId)`), and resume version snapshot.
   - Status workflow (`Applied` → `UnderReview` → `Shortlisted` → `InterviewScheduled` → `Selected` / `Rejected`) with `ApplicationStatusHistory` and mandatory rejection reason.
   - Ownership check: recruiters can only access applicants for their own company's jobs.
3. **Multi-Round Interviews & Placements (`InterviewsController`, `PlacementsController`):**
   - Schedule rounds (`Online`/`Offline`), submit feedback/results, and automatically create a `Placements` record upon valid `Selected` transition.

### Phase 5: Notifications, Analytics & Exports
1. **Notifications (`NotificationsController`):** Trigger notifications on application updates, interview scheduling, and recruiter/company approvals.
2. **Reports & Exports (`ReportsController`):** Department-wise, course-wise, company-wise, monthly, and year-wise placement charts (Recharts) + Excel (ClosedXML) & PDF (QuestPDF) downloads.
3. **System Settings:** Admin configuration of campus placement policies (`SystemSettings`).

### Phase 6: Automated Testing & Deliverables
- Backend integration/unit tests (xUnit) covering auth, ownership checks, eligibility engine, duplicate applications, and status transitions.
- Frontend tests (Vitest / Playwright) + complete academic/product documentation (ER diagram, DFD, UML Use Case, SRS, Test Cases).
