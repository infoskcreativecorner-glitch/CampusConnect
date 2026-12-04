# Phase 2: Entities, EF Core Mappings & Authentication

## Objectives
- Map all 23 MySQL tables to EF Core 9 entities and `IEntityTypeConfiguration<T>` classes (`ToTable("...")`).
- Create `DbSeeder` for Admin, Colleges, Departments, Courses, Skills, and SystemSettings.
- Implement JWT authentication, refresh token rotation, password hashing, and role-based registration.

## Acceptance Criteria
- `GET /api/v1/health` reports `DatabaseStatus: Connected`.
- Student registration + login succeeds and redirects to `/student/dashboard`.
- Recruiter registration creates `Pending` account and blocks login until Admin approval.
- Rate limiting (`429`) triggers on excessive auth attempts.
