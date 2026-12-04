# CampusConnect – Whole-Project Architectural & Risk Analysis

## 1. Current Workspace Health
| Layer | Status | Verified Outcome |
| :--- | :--- | :--- |
| **Database (MySQL 8.4)** | Provisioned | `campusconnect` database created on `127.0.0.1:3308` with 23 `InnoDB` tables & 39 FKs. |
| **Backend (.NET 9 API)** | Scaffolded & Built | `dotnet build CampusConnect.sln` passed (`0 Warning(s), 0 Error(s)`). |
| **Frontend (React + TS)** | Scaffolded & Built | `npm run build` (`tsc -b && vite build`) passed (`dist/` built cleanly). |

---

## 2. Key Technical Decisions & Mitigations
1. **EF Core & MySQL 8.4 Version Pinning:**
   - Machine has `.NET 9.0.124` and `.NET 10.0.401` SDKs. We standardized on **`net9.0` + `Pomelo.EntityFrameworkCore.MySql 9.0.0`** using explicit `MySqlServerVersion(new Version(8, 4, 0))` so design-time and offline builds do not require live DB probing.
2. **Windows MySQL `lower_case_table_names=1`:**
   - MySQL 8.4 on Windows stores all table names in lowercase (`users`, `jobapplications`). Phase 2 EF Core `IEntityTypeConfiguration<T>` classes **must** explicitly call `.ToTable("users")`, etc., so LINQ queries match existing tables without case mismatches.
3. **Database-First SQL vs. EF Core Migrations Rule:**
   - `Implementation.md` requires EF Core migrations ([line 448](file:///C:/CampusConnect/Implementation.md#L448)), while the 23 tables were already created via structured SQL. In Phase 2, generate an initial EF Core migration baseline (or apply schema sync against an empty verification schema) so future schema changes stay migration-tracked.
4. **MySQL 8.4 `CHECK` Constraint + `ON UPDATE CASCADE` Rule:**
   - During schema creation, MySQL 8.4 rejected `CHECK (DepartmentId IS NOT NULL OR CourseId IS NOT NULL)` when combined with `ON UPDATE CASCADE` (`ERROR 3823`). Surrogate `Id` foreign keys on `jobeligibleprograms` use `ON DELETE RESTRICT` without `ON UPDATE CASCADE`, resolving the conflict cleanly.
5. **Security Boundaries Already Enforced in Architecture:**
   - Resumes must remain outside `wwwroot` (`Storage/Resumes`) and stream through authorized controller actions.
   - Public registration routes never accept a `Role` field from the client—role assignment happens strictly server-side per endpoint (`/register/student`, `/register/recruiter`).
   - Auth endpoints carry fixed-window rate limiting (`AuthEndpoints` policy).

---

## 3. Open Product Decisions to Confirm Before Phase 3–4
1. **Academic Verification Policy:** Should students be allowed to apply immediately after entering CGPA/arrears, or must Admin verify `AcademicRecords.IsVerified = 1` first? *(Recommended: configurable via `SystemSettings` key `RequireVerifiedAcademicsForApply`.)*
2. **Multiple Offers Policy:** Once a student's `PlacementStatus` becomes `Placed`, can they apply for higher-package/dream jobs or are they locked? *(Recommended: configurable via `SystemSettings` key `AllowMultipleOffers`.)*
3. **Email Delivery in Local Dev:** Should `Notifications` and `Forgot Password` write reset tokens/emails to an SMTP server (e.g., MailKit + local Papercut/Mailpit) or log dev reset links in console/API dev mode?
