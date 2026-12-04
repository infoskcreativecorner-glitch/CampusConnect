# CampusConnect – Testing Plan & Test Cases

## 1. Test Stack
- **Backend:** xUnit + `Microsoft.AspNetCore.Mvc.Testing` (`WebApplicationFactory`) + Moq / EF Core MySQL test database
- **Frontend:** Vitest + React Testing Library + Zod unit tests
- **API / E2E:** Swagger / Postman collection + full role workflow verification

---

## 2. Core Test Matrix

| ID | Category | Test Case | Expected Result |
| :--- | :--- | :--- | :--- |
| **TC-01** | Database | Run `01_create_database.sql` & `02_create_tables.sql` | 23 InnoDB tables and 39 FKs created without errors *(Passed in Phase 1)* |
| **TC-02** | Auth | Student registers with valid payload | `Users` + `Students` rows created; `201 Created` |
| **TC-03** | Auth | Public user attempts `Admin` role registration | Rejected (`400`/`403`); role never trusted from client |
| **TC-04** | Auth | Recruiter registers and attempts immediate login | Login blocked (`403 Forbidden`) until Admin sets `ApprovalStatus = Approved` |
| **TC-05** | Auth | Login with invalid password (>10 requests/min) | Rate limiter returns `429 Too Many Requests` |
| **TC-06** | Auth | Refresh token rotation & logout | Old refresh token revoked; reused token rejected (`401`) |
| **TC-07** | Security / RBAC | Student accesses `/api/v1/admin/dashboard` | `403 Forbidden` |
| **TC-08** | Security / Ownership | Recruiter A requests Recruiter B's job applicants or resume | `403 Forbidden` / `404 Not Found` (zero cross-company leak) |
| **TC-09** | Security / Upload | Student uploads `.exe` or >5MB file as resume | Rejected (`400 Bad Request`); only valid PDF saved outside `wwwroot` |
| **TC-10** | Eligibility | Student with CGPA 6.8 checks job requiring MinCGPA 7.0 (mandatory) | `isEligible = false`; `MinCGPA` listed in `unsatisfiedMandatoryConditions` |
| **TC-11** | Applications | Ineligible student submits `POST /api/v1/applications` | Blocked (`400 Bad Request`) when `EnforceStrictEligibility = true` |
| **TC-12** | Applications | Eligible student applies twice to same `JobId` | Second attempt rejected (`409 Conflict`) via unique `(JobId, StudentId)` |
| **TC-13** | Workflow | Recruiter rejects application without `RejectionReason` | Validation error (`400 Bad Request`) |
| **TC-14** | Workflow | Recruiter marks candidate `Selected` | `ApplicationStatusHistory` updated + `Placements` record created |
| **TC-15** | Interviews | Schedule Round 1 & Round 2 for one application | Both rounds stored with unique `(ApplicationId, RoundNumber)` |
| **TC-16** | Analytics | Admin exports department placement report | Valid `.xlsx` and `.pdf` streams generated from live MySQL data |
| **TC-17** | Frontend | Unauthenticated user navigates to `/student/dashboard` | Redirected to `/login` by `ProtectedRoute` |
| **TC-18** | Frontend | Student navigates to `/admin/dashboard` | Redirected to `/unauthorized` by `RoleRoute` |
