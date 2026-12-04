# What We Have to Complete (Phases 2–6 Scope)

## 1. Backend API Modules (`backend/CampusConnect.API`)
- **EF Core Mapping & Seeding:** Map all 23 MySQL tables (`ToTable("users")`, etc.) + `DbSeeder` for initial Admin, Colleges, Departments, Courses, Skills, and SystemSettings.
- **Authentication & User Security:** Password hashing, Student & Recruiter registration, Login, JWT + Refresh Token rotation, Logout revocation, Forgot/Reset password, Recruiter pending-approval enforcement.
- **Student Module:** Profile CRUD, AcademicRecords CRUD, Skills add/remove, PDF Resume upload/storage outside `wwwroot`, authorized resume download.
- **Recruiter Module:** Company profile management, Job posting/editing/closing, Eligibility criteria configuration, company-scoped applicant screening, shortlisting, rejection with reason, and selection.
- **Smart Eligibility Engine:** Backend comparison of verified student records & skills against job mandatory/preferred rules.
- **Applications, Interviews & Placements:** Duplicate-safe applications, `ApplicationStatusHistory` logging, multi-round `Interviews`, and automatic `Placements` creation upon `Selected`.
- **Admin Module:** Student activation/deactivation & academic verification, Recruiter approval/rejection, Company verification, Academic master CRUD (`Colleges`, `Departments`, `Courses`, `Skills`), Job moderation, Placement monitoring, and System Settings.
- **Notifications, Analytics & Exports:** In-app notifications (+ optional email), department/course/company/monthly/yearly placement analytics, Excel (ClosedXML) & PDF (QuestPDF) exports, and `AuditLogs` recording.

## 2. Frontend Modules (`frontend/src`)
- Replace all `ModulePlaceholderPage` routes with live API-connected pages:
  - **Student (12 pages):** Dashboard KPIs, My Profile, Academic Details, Skills, Resume Management, Browse Jobs, Job Details, Eligibility Checker, My Applications, Interview Schedule, Notifications, Placement History.
  - **Recruiter (11 pages):** Dashboard KPIs, Company Profile, Post New Job, Manage Jobs, View Applications, Candidate Details, Resume Management, Shortlisted Candidates, Interview Scheduling, Selection Management, Notifications.
  - **Admin (14 pages):** Dashboard KPIs, Manage Students, Manage Recruiters, Company Verification, Departments, Courses, Skills, Manage Job Posts, Manage Applications, Interview Monitoring, Placement Records, Reports & Analytics (Recharts + Excel/PDF buttons), Notifications, System Settings.
- Add global toast notification system, pagination/search/filter controls, and loading/error states across all pages.

## 3. Testing & Academic Deliverables
- Backend xUnit unit & integration tests (auth, RBAC, ownership isolation, eligibility, applications, interviews).
- Frontend Vitest / component & workflow tests.
- Academic documentation deliverables: ER diagram, Architecture diagram, SRS, Data Flow Diagram, UML Use Case diagram, Test Cases, and Installation Guide.
