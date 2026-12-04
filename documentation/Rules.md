# CampusConnect – Engineering, Security & Architecture Rules

## 1. Architecture & Code Quality Rules
1. **Thin Controllers:** Controllers only validate HTTP input, read claims, call services, and return `ApiResponse<T>`. All business logic lives in `Services/`.
2. **DTO Boundary:** Never return EF Core database entities directly from API endpoints. Always map to DTOs.
3. **No Duplication:** Share common UI primitives (`Card`, `StatCard`, `DataTable`, `FormInput`, `ConfirmDialog`) and backend repository/pagination helpers rather than duplicating per role.
4. **Environment Configuration Only:** Keep all API base URLs in `frontend/.env` (`VITE_API_BASE_URL`) and all connection strings / JWT secrets in `dotnet user-secrets` or environment variables—never commit real credentials.
5. **No Hardcoded Production Metrics:** All dashboard counts, charts, and eligibility results must be computed dynamically from MySQL.
6. **Single Source of Truth for Enums & Constants:** Keep `UserRole`, `JobStatus`, `ApplicationStatus`, `ApprovalStatus`, and `VerificationStatus` strictly aligned across MySQL `ENUM`s, C# `DomainEnums.cs`, and TypeScript union types—never scatter magic strings.

## 2. Database Access, Stored Procedures & Common Infrastructure Rules
1. **Stored Procedures & Views Only for API Data Access:** Every API endpoint must execute database reads/writes through MySQL **Stored Procedures (SPs)** and **Views** rather than ad-hoc raw SQL.
2. **No Inline SQL Queries in Services:** Never write inline SQL queries (`SELECT ...`, `INSERT ...`, `FromSqlRaw` strings, etc.) inside `Services/` or `Controllers/`. Business services must remain free of SQL text.
3. **Separate SP Reader File in Backend:** Keep a dedicated Stored Procedure & View reader/executor layer in the backend (e.g., `Repositories/SpReader.cs` / `Data/StoredProcedures/`) that handles parameterized SP/View calls, `CancellationToken` propagation, reader mapping, and result sets.
4. **Separate UI Reader File in Frontend:** Keep dedicated UI data/API reader files in `frontend/src/services/` (e.g., `*Reader.ts` / service modules) so React pages and components never embed raw `axios` or endpoint logic directly.
5. **Common Connection File:** Maintain a single centralized database connection factory/provider in the backend (e.g., `Data/DbConnectionFactory.cs`) and a single centralized HTTP connection client in the frontend (`frontend/src/services/apiClient.ts`).
6. **Common Error File:** Maintain a centralized error handling & error-message module in both layers—backend (`Middleware/GlobalExceptionMiddleware.cs` + `Models/CommonErrors.cs`) and frontend (`frontend/src/utils/errorHandler.ts` + `ErrorBoundary`).
7. **Common Log Files:** Maintain a centralized logging utility and structured log output (`Logs/` in backend via `ILogger` / rolling file logger + `Services/AppLogger.cs`, and centralized client error reporting in frontend) for tracing requests, SP failures, and runtime exceptions.
8. **SP & View Naming + Script Versioning:** Name procedures `sp_<Module>_<Action>` (e.g., `sp_Job_Apply`) and views `vw_<Module>_<Name>` (e.g., `vw_Admin_DepartmentPlacements`), and store every script in `database/stored_procedures/` and `database/views/`—never create SPs or views manually without committing the `.sql` file.
9. **Atomic Transactions for Multi-Table Writes:** Any workflow updating multiple tables (e.g., `JobApplications` + `ApplicationStatusHistory` + `Placements` + `Notifications`) must run inside an explicit transaction (`START TRANSACTION` / `COMMIT` / `ROLLBACK`) so partial failures never corrupt placement records.
10. **Mandatory Server-Side Pagination:** Every list SP/API (`Jobs`, `Students`, `Applications`, `AuditLogs`, `Notifications`) must implement server-side pagination (`PageNumber`, `PageSize` capped at `100`)—never return unbounded lists.
11. **Deactivate Instead of Hard-Delete:** Never hard-delete `Users`, `Students`, `Companies`, `Jobs`, or `JobApplications` with historical records; use `IsActive = 0` or status transitions (`Closed` / `Rejected`) to protect foreign keys and placement reports.
12. **Parameterized SP Calls Only:** Always bind inputs via `MySqlParameter`—never construct dynamic concatenated SQL inside SPs or `CALL` statements.

## 3. Security Rules
1. **Server-Side Identity Trust:** Never trust `UserId` or `Role` passed in a request body; always read them from the verified JWT `ClaimsPrincipal`.
2. **No Public Admin Registration:** Only `Student` and `Recruiter` public registrations exist; `Admin` accounts are provisioned exclusively via `DbSeeder` or internal CLI/admin setup.
3. **Recruiter & Company Gate:** Unapproved recruiters and unverified companies cannot log in to recruiter features or publish active jobs.
4. **Strict Ownership Isolation:** Recruiters may only view applicants, interviews, and resumes belonging to their own `CompanyId`.
5. **Safe Resume Handling:** Validate PDF magic bytes + `.pdf` extension + max size (5 MB), store files outside `wwwroot`, and serve downloads only via authorized streaming endpoints.
6. **Audit Trail & UTC Timestamps:** Store all timestamps in UTC (`DATETIME(6)`) and log sensitive actions (approvals, rejections, selections, account toggles) in `auditlogs`.
7. **Sensitive Data Redaction in Logs:** Never log passwords, JWT access/refresh tokens, connection strings, or resume file contents into `Logs/`; log only correlation IDs, endpoints, user IDs, SP names, and sanitized error messages.

## 4. UI/UX Rules
1. **Unified SaaS Theme:** Keep the Navy (`#0F294A`) + Blue (`#2563EB`) + Slate (`#F8FAFC`) surface palette consistent across Student, Recruiter, and Admin dashboards.
2. **Required UI States:** Every data-driven view must handle **loading**, **error**, and **empty** states cleanly.
3. **Validation Parity:** Validate inputs on both frontend (Zod + React Hook Form) and backend (`FluentValidation`).
4. **Double-Submit & Stale-Request Protection:** Disable action buttons during `isSubmitting` (especially `Apply`, `Approve`, `Reject`, `Schedule Interview`) and cancel/ignore stale async fetches on filter change or unmount.
5. **Phase Gate Rule:** Build and test each phase cleanly before advancing to the next phase.
