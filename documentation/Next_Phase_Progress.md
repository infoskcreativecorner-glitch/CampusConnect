# Next Phase Progress Plan (Phase 2: Entities, EF Core & Authentication)

Phase 1 (Database + Backend/Frontend Architecture) is complete. Below is the exact execution plan for **Phase 2**.

---

## Step-by-Step Phase 2 Goals
1. **Configure Local Dev Secrets (No Plaintext Secrets in Git):**
   - Set `ConnectionStrings:DefaultConnection` and `JwtSettings:SecretKey` via `dotnet user-secrets` for `CampusConnect.API`.
2. **Create All 23 EF Core Entities & Fluent Configurations:**
   - Add entity classes under `Entities/` matching the 23 MySQL tables.
   - Add `IEntityTypeConfiguration<T>` classes under `Data/Configurations/` mapping exact lowercase table names (`users`, `students`, `recruiters`, etc.), column types, unique indexes, and FK delete behaviors.
   - Register `DbSet<T>` properties on `CampusConnectDbContext`.
3. **Database Seeding (`Data/DbSeeder.cs`):**
   - Seed 1 default `Admin` user (via configuration/dev seed only).
   - Seed starter `Colleges`, `Departments`, `Courses`, `Skills`, and `SystemSettings` (`AllowMultipleOffers`, `RequireAdminJobApproval`, `RequireVerifiedAcademicsForApply`).
4. **Implement Authentication & Authorization Services:**
   - `IPasswordHasher` (ASP.NET Core Identity `PasswordHasher<User>`), `ITokenService` (JWT + `RefreshTokens` rotation), `IAuthService`.
   - Endpoints in `AuthController` (`/api/v1/auth/`):
     - `POST /register/student`
     - `POST /register/recruiter` (creates company + pending recruiter)
     - `POST /login` (blocks inactive users and unapproved recruiters)
     - `POST /refresh`
     - `POST /logout`
     - `POST /forgot-password` & `POST /reset-password`
   - Add `FluentValidation` validators for all auth DTOs.
5. **Connect Frontend Auth Pages:**
   - Wire `RegisterStudentPage`, `RegisterRecruiterPage`, `ForgotPasswordPage`, `ResetPasswordPage`, and Axios refresh-token interceptor to `/api/v1/auth/*`.
6. **Phase 2 Verification Gate:**
   - Test `GET /api/v1/health` (verify `DatabaseStatus: Connected`).
   - Test Student registration → Login → Protected route access.
   - Test Recruiter registration → verify blocked login while `Pending`.
   - Test Admin seeded login and verify public users cannot register as `Admin`.
