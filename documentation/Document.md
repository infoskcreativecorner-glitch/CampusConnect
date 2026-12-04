# CampusConnect – Master Project Documentation
**Project Title:** CampusConnect – Smart Campus Placement Management System  
**Developed by:** SK Creative Corner  
**Tagline:** Connecting Students, Colleges and Recruiters.

---

## 1. Project Abstract
CampusConnect is a full-stack, role-based web platform designed to digitize and streamline college placement operations. Instead of fragmented spreadsheets, emails, and manual trackers, CampusConnect unifies **Students**, **Recruiters**, and **Placement Admins** inside a single centralized system backed by an ASP.NET Core Web API, a React + TypeScript frontend, and a normalized 23-table MySQL 8.4 database (`campusconnect`).

---

## 2. System Architecture

```mermaid
flowchart LR
    Client["React + TypeScript + Vite + Tailwind UI"] -->|"HTTPS JSON /api/v1/* + JWT Bearer"| API["ASP.NET Core 9 Web API"]
    API -->|"EF Core 9 + Pomelo MySQL"| DB[("MySQL 8.4: campusconnect (23 Tables)")]
    API -->|"Private Disk Storage"| Files["Storage/Resumes (PDFs Outside wwwroot)"]
    API -->|"SMTP / In-App Queue"| Notif["Notification & Email Service"]
    API -->|"ClosedXML / QuestPDF"| Exports["Excel & PDF Reports"]
```

### Layered Backend Design (`backend/CampusConnect.API`)
- **Controllers:** Thin `/api/v1/*` endpoints returning unified `ApiResponse<T>` envelopes.
- **Services & Interfaces:** Business rules, eligibility engine, status transition validation, placement creation, and ownership verification.
- **Repositories & UnitOfWork:** Clean EF Core data access abstraction (`IGenericRepository<T>`, `IUnitOfWork`).
- **Entities & Data:** Domain models mapped to the 23 lowercase MySQL tables via Fluent API in `CampusConnectDbContext`.
- **Cross-Cutting:** `GlobalExceptionMiddleware`, `FluentValidation`, JWT Bearer + Role Policies, CORS, Auth Rate Limiting (`10 req/min`), and Swagger/OpenAPI.

### Frontend Architecture (`frontend/src`)
- **Layouts & Routing:** `AuthLayout`, `StudentLayout`, `RecruiterLayout`, and `AdminLayout` protected by `ProtectedRoute` and `RoleRoute`.
- **UI System:** Navy/Blue SaaS palette (`#0F294A` / `#2563EB`), reusable `StatCard`, `DataTable`, `ChartCard`, `StatusBadge`, `ConfirmDialog`, `EmptyState`, and `FormInput`.
- **Validation & API:** React Hook Form + Zod client validation paired with Axios interceptors (`VITE_API_BASE_URL`).

---

## 3. Database Overview (`campusconnect` – 23 Tables)
| Domain | Tables |
| :--- | :--- |
| **Identity, Security & Notifications (4)** | `users`, `refreshtokens`, `auditlogs`, `notifications` |
| **Academic & Student Profile (8)** | `colleges`, `departments`, `courses`, `students`, `academicrecords`, `skills`, `studentskills`, `resumes` |
| **Companies, Recruiters & Jobs (6)** | `companies`, `recruiters`, `jobs`, `jobeligibility`, `jobeligibleprograms`, `jobrequiredskills` |
| **Applications, Interviews & Placements (4)** | `jobapplications`, `applicationstatushistory`, `interviews`, `placements` |
| **System Configuration (1)** | `systemsettings` |

---

## 4. Planned REST API Surface (`/api/v1/`)

| Module | Endpoints |
| :--- | :--- |
| **Health** | `GET /api/v1/health` *(Implemented)* |
| **Auth** | `POST /auth/register/student`, `POST /auth/register/recruiter`, `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout`, `POST /auth/forgot-password`, `POST /auth/reset-password` |
| **Students** | `GET/PUT /students/profile`, `GET/POST/PUT /students/academic-records`, `GET/POST/DELETE /students/skills`, `GET/POST/DELETE /students/resumes`, `GET /students/resumes/{id}/download` |
| **Jobs & Eligibility** | `GET /jobs`, `GET /jobs/{id}`, `GET /jobs/{id}/eligibility`, `GET /jobs/recommended` |
| **Applications** | `POST /applications`, `GET /applications/my`, `GET /applications/{id}` |
| **Recruiter** | `GET/PUT /recruiter/company`, `GET/POST/PUT /recruiter/jobs`, `GET /recruiter/applications`, `GET /recruiter/applications/{id}`, `PUT /recruiter/applications/{id}/status`, `GET /recruiter/resumes/{resumeId}/download` |
| **Interviews** | `POST /interviews`, `GET /interviews/my`, `GET /interviews/recruiter`, `PUT /interviews/{id}` |
| **Admin** | `GET /admin/dashboard`, `GET/PATCH /admin/students`, `PATCH /admin/academic-records/{id}/verify`, `GET/PUT /admin/recruiters/{id}/approval`, `GET/PUT /admin/companies/{id}/verify`, `CRUD /admin/colleges`, `CRUD /admin/departments`, `CRUD /admin/courses`, `CRUD /admin/skills`, `PUT /admin/jobs/{id}/moderate`, `GET /admin/placements`, `GET /admin/reports/placements`, `GET /admin/reports/export`, `GET/PUT /admin/settings` |
| **Notifications** | `GET /notifications/my`, `PATCH /notifications/{id}/read`, `PATCH /notifications/read-all` |

---

## 5. Related Documentation Index
- Complete Flows & State Machines: [flow.md](file:///C:/CampusConnect/documentation/flow.md)
- Whole-Project Technical Analysis: [Analysis.md](file:///C:/CampusConnect/documentation/Analysis.md)
- Completed Work Inventory: [What_We_Done.md](file:///C:/CampusConnect/documentation/What_We_Done.md)
- Remaining Scope Breakdown: [What_To_Complete.md](file:///C:/CampusConnect/documentation/What_To_Complete.md)
- Immediate Next Phase Plan: [Next_Phase_Progress.md](file:///C:/CampusConnect/documentation/Next_Phase_Progress.md)
- Testing Strategy & Test Cases: [Testing_Plan.md](file:///C:/CampusConnect/documentation/Testing_Plan.md)
- Live Progress Tracker: [Tracker.md](file:///C:/CampusConnect/documentation/Tracker.md)
- Engineering & Security Rules: [Rules.md](file:///C:/CampusConnect/documentation/Rules.md)
