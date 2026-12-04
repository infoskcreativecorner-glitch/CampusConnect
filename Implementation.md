# MASTER DEVELOPMENT INSTRUCTION
## Project: CampusConnect – Smart Campus Placement Management System
### Developed by SK Creative Corner

Act as a Senior Full-Stack Software Architect, ASP.NET Core Developer, React Developer, MySQL Database Architect and UI/UX Designer.

Your task is to design and develop a complete, professional, production-style full-stack web application named:

**CampusConnect – Smart Campus Placement Management System**

Developed by: SK Creative Corner.

Tagline: Connecting Students, Colleges and Recruiters.

This is a complete college placement management platform with three separate role-based dashboards:

1. Student
2. Recruiter
3. Admin

Do not create a static UI-only project. All major features must work with the backend API and MySQL database.

---

# 1. TECHNOLOGY STACK

Frontend:
- React.js
- TypeScript
- Vite
- Tailwind CSS
- React Router
- Axios
- Lucide React icons
- Recharts
- React Hook Form
- Zod validation

Backend:
- ASP.NET Core Web API
- C#
- Entity Framework Core
- ASP.NET Core Identity
- JWT Authentication
- Role-based Authorization
- Swagger / OpenAPI

Database:
- MySQL 8.4 LTS
- Compatible EF Core MySQL provider
- Code First Migrations

Development:
- Visual Studio Code / Visual Studio
- Git
- Postman

Use compatible stable package versions. Do not mix incompatible .NET, EF Core and MySQL provider versions.

---

# 2. PROJECT ARCHITECTURE

Create a clean and maintainable solution.

Root structure:

CampusConnect/
  frontend/
  backend/
  database/
  documentation/
  README.md

Frontend structure:

frontend/src/
  assets/
  components/
    common/
    layout/
    forms/
    tables/
    charts/
  pages/
    auth/
    student/
    recruiter/
    admin/
  layouts/
  services/
  hooks/
  context/
  types/
  utils/
  routes/
  validations/

Backend structure:

backend/CampusConnect.API/
  Controllers/
  Services/
  Interfaces/
  Repositories/
  Data/
  Entities/
  DTOs/
  Models/
  Middleware/
  Authorization/
  Validators/
  Mappings/
  Configurations/

Use clear separation of concerns.

Keep controllers thin. Put business logic in services. Use DTOs for API requests and responses. Avoid exposing database entities directly.

---

# 3. USER ROLES AND AUTHENTICATION

Implement three roles:

- Student
- Recruiter
- Admin

Features:
- Registration
- Login
- Logout
- Password hashing
- Forgot password flow
- Password reset flow
- JWT authentication
- Refresh token handling
- Protected routes
- Role-based authorization
- User account activation and deactivation

Student registration:
- Full name
- Email
- Password
- Phone number
- College
- Department
- Course
- Graduation year

Recruiter registration:
- Recruiter name
- Official email
- Phone
- Company name
- Designation
- Company website

New recruiter accounts must remain pending until approved by Admin.

Admin accounts must be provisioned securely through development seed configuration or an explicit administrative setup process.

Never permit public users to register as Admin.

Validate all inputs on both frontend and backend.

---

# 4. STUDENT DASHBOARD

Create a professional student dashboard.

Dashboard statistics:
- Available jobs
- Total applications
- Shortlisted applications
- Upcoming interviews
- Placement status

Student pages:

1. Dashboard
2. My Profile
3. Academic Details
4. Skills
5. Resume Management
6. Browse Jobs
7. Job Details
8. Eligibility Checker
9. My Applications
10. Interview Schedule
11. Notifications
12. Placement History

Student functionality:

- View and update personal profile.
- Manage academic qualifications.
- Add and remove technical and soft skills.
- Upload PDF resumes.
- View available job postings.
- Search jobs by company, role, location and skills.
- Filter jobs by qualification and job type.
- View detailed job requirements.
- Check eligibility before applying.
- Apply to eligible jobs.
- Prevent duplicate applications.
- Track application status.
- View interview date and time.
- Receive notifications.
- View final selection status.

Create clear empty states when the student has no applications or job opportunities.

---

# 5. RECRUITER DASHBOARD

Create a separate recruiter layout.

Dashboard statistics:
- Active job posts
- Total applicants
- Shortlisted candidates
- Interviews scheduled
- Selected candidates

Recruiter pages:

1. Dashboard
2. Company Profile
3. Post New Job
4. Manage Jobs
5. View Applications
6. Candidate Details
7. Resume Management
8. Shortlisted Candidates
9. Interview Scheduling
10. Selection Management
11. Notifications

Recruiter functionality:

- Manage company profile.
- Create job vacancies.
- Edit and close job vacancies.
- Define eligibility requirements.
- View applications for their own company's jobs.
- View applicant academic information.
- View candidate skills.
- Download authorized resumes.
- Shortlist candidates.
- Reject applications with a reason.
- Schedule interviews.
- Update interview results.
- Mark candidates as selected.

Recruiters must never access another company's private applicant data.

---

# 6. ADMIN DASHBOARD

Create a comprehensive administrative dashboard.

Dashboard metrics:
- Total students
- Registered companies
- Pending recruiter approvals
- Active job postings
- Total applications
- Total placed students
- Unplaced students
- Placement percentage

Admin pages:

1. Dashboard
2. Manage Students
3. Manage Recruiters
4. Company Verification
5. Departments
6. Courses
7. Skills
8. Manage Job Posts
9. Manage Applications
10. Interview Monitoring
11. Placement Records
12. Reports and Analytics
13. Notifications
14. System Settings

Admin functionality:

- View, search and manage students.
- Activate or deactivate accounts.
- Approve or reject recruiter registrations.
- Verify companies.
- Manage departments and courses.
- Manage skills.
- Review and moderate job postings.
- Monitor applications.
- Monitor interview schedules.
- View final placement records.
- Generate department-wise placement reports.
- Generate year-wise placement reports.
- Export reports to Excel or PDF.
- View application and placement statistics.

All dashboard statistics must be dynamically calculated from MySQL data.

Do not use hardcoded statistics in the final application.

---

# 7. SMART ELIGIBILITY CHECKER

Implement a configurable eligibility engine.

Job eligibility criteria may include:

- Required qualification
- Eligible departments
- Minimum CGPA
- Maximum active arrears
- Graduation year
- Required skills
- Minimum experience, if applicable

When a student opens a job:

1. Retrieve the student's verified academic and skill information.
2. Retrieve the job's eligibility criteria.
3. Compare the information on the backend.
4. Return eligibility status.
5. Show the conditions satisfied.
6. Show the conditions not satisfied.

Do not hardcode one specific company's requirements.

The backend must be the source of truth for eligibility.

Only eligible students can apply when mandatory eligibility restrictions are enabled.

Allow recruiters to configure which conditions are mandatory and which are preferred.

---

# 8. JOB APPLICATION WORKFLOW

Implement this status lifecycle:

Applied
Under Review
Shortlisted
Interview Scheduled
Selected
Rejected

Requirements:

- One application per student per job.
- Validate job status before accepting applications.
- Validate eligibility before accepting applications.
- Store resume version used for each application.
- Maintain application status history.
- Record who changed each status.
- Record timestamps.
- Require a rejection reason when rejecting.
- Prevent unauthorized status changes.
- Notify the student after important changes.

A final placement record must only be created after a valid selection.

---

# 9. INTERVIEW MANAGEMENT

Features:

- Schedule interview.
- Select interview round.
- Date and time.
- Interview mode: Online / Offline.
- Meeting link or venue.
- Interview instructions.
- Interview status.
- Recruiter feedback.
- Interview result.

Allow multiple interview rounds for one application.

Students can view their schedules.

Recruiters can manage interviews for their own job postings.

Admin can monitor all interview schedules.

---

# 10. MYSQL DATABASE

Database name:

campusconnect_db

Create normalized tables with appropriate primary keys, foreign keys, indexes, constraints and timestamps.

Required entities:

1. Users
2. Students
3. Recruiters
4. Companies
5. Departments
6. Courses
7. AcademicRecords
8. Skills
9. StudentSkills
10. Resumes
11. Jobs
12. JobEligibility
13. JobApplications
14. ApplicationStatusHistory
15. Interviews
16. Placements
17. Notifications
18. RefreshTokens
19. AuditLogs

Use proper relationships.

Important constraints:

- Unique user email.
- Unique company registration identifier where applicable.
- Unique student-job application combination.
- Valid foreign keys.
- Prevent duplicate student skill entries.
- Ensure placement records reference valid applications.

Use UTC timestamps in storage and display appropriate local time in the frontend.

Create database migrations and a development seed process.

Do not rely on manually created database tables without migrations.

---

# 11. REST API DESIGN

Use versioned APIs with the prefix:

/api/v1/

Example endpoints:

Authentication:
POST /api/v1/auth/register
POST /api/v1/auth/login
POST /api/v1/auth/refresh
POST /api/v1/auth/logout

Students:
GET /api/v1/students/profile
PUT /api/v1/students/profile
GET /api/v1/students/academic-records
POST /api/v1/students/skills

Jobs:
GET /api/v1/jobs
GET /api/v1/jobs/{id}
GET /api/v1/jobs/{id}/eligibility

Applications:
POST /api/v1/applications
GET /api/v1/applications/my
GET /api/v1/applications/{id}

Recruiters:
POST /api/v1/recruiter/jobs
GET /api/v1/recruiter/jobs
PUT /api/v1/recruiter/jobs/{id}
GET /api/v1/recruiter/applications
PUT /api/v1/recruiter/applications/{id}/status

Interviews:
POST /api/v1/interviews
GET /api/v1/interviews/my
PUT /api/v1/interviews/{id}

Admin:
GET /api/v1/admin/dashboard
GET /api/v1/admin/students
GET /api/v1/admin/companies
PUT /api/v1/admin/companies/{id}/approve
GET /api/v1/admin/reports/placements

Implement pagination, sorting, searching and filtering where appropriate.

Use consistent API response structures and correct HTTP status codes.

---

# 12. UI/UX DESIGN

Build a premium SaaS-style interface.

Design direction:

- Modern professional design.
- White and light-grey surfaces.
- Navy blue primary colour.
- Subtle blue accents.
- Clean typography.
- Professional dashboard cards.
- Consistent sidebar.
- Responsive navigation.
- Attractive tables.
- Modern forms.
- Interactive charts.
- Consistent spacing.
- Subtle transitions.
- Proper loading indicators.
- Toast notifications.
- Confirmation dialogs.

Use a unified design system across all dashboards.

Do not make the UI look like a generic tutorial project.

Avoid excessive gradients, unnecessary animations and inconsistent layouts.

Make the application responsive on desktop, tablet and mobile.

Ensure accessibility and readable contrast.

---

# 13. SECURITY REQUIREMENTS

Implement:

- Secure password hashing using ASP.NET Core Identity.
- JWT validation.
- Role-based API authorization.
- Backend ownership checks.
- Request validation.
- Secure file upload.
- PDF file validation.
- File size restrictions.
- Safe file storage outside the public web root.
- Controlled resume access.
- Environment-based secrets.
- CORS restrictions.
- Rate limiting on authentication endpoints.
- Proper exception handling.
- Audit logs for important actions.

Never store plain-text passwords.

Never expose private resumes through public URLs.

Never trust a user ID or role supplied by the frontend without verifying it against the authenticated identity.

---

# 14. REPORTING AND ANALYTICS

Create interactive charts using Recharts.

Required reports:

- Department-wise placements.
- Course-wise placements.
- Company-wise recruitment.
- Monthly applications.
- Year-wise placement trends.
- Selected versus rejected candidates.
- Job application statistics.

Implement Excel and PDF exports.

All report data must come from the backend.

---

# 15. DEVELOPMENT RULES

Follow these rules throughout development:

1. First inspect the current workspace.
2. Do not overwrite existing files without inspecting them.
3. Create a detailed implementation plan.
4. Create the frontend and backend separately.
5. Use clean architecture and reusable components.
6. Keep code readable and maintainable.
7. Do not duplicate components.
8. Do not use hardcoded dashboard data in production pages.
9. Connect every major feature to the real backend.
10. Add appropriate loading, error and empty states.
11. Validate forms properly.
12. Keep all API URLs in environment configuration.
13. Add database migrations.
14. Add meaningful seed data for local development.
15. Test every major feature.
16. Fix build errors before moving to the next phase.
17. Never claim a feature is complete without testing it.
18. Maintain a clear README with setup instructions.

---

# 16. TESTING

Implement and execute tests for:

Backend:
- Authentication.
- Role authorization.
- Student profile management.
- Job creation.
- Eligibility checking.
- Duplicate application prevention.
- Application status transitions.
- Interview management.
- Admin approval workflows.

Frontend:
- Login and registration.
- Protected navigation.
- Dashboard loading.
- Form validation.
- Job search.
- Application workflow.
- Role-based page access.

Verify database relationships and migration execution.

Test unauthorized access and cross-company data access.

---

# 17. REQUIRED DELIVERABLES

Create:

1. Complete React frontend.
2. Complete ASP.NET Core Web API.
3. MySQL database migrations.
4. Development seed data.
5. Swagger API documentation.
6. Environment configuration examples.
7. README.md.
8. Database ER diagram.
9. System architecture diagram.
10. Project abstract.
11. Software requirements specification.
12. Data flow diagram.
13. UML use case diagram.
14. Test cases.
15. Installation and setup guide.

---

# 18. EXECUTION INSTRUCTIONS

IMPORTANT:

Do not try to generate the entire project in one unverified code-generation step.

Work phase by phase.

PHASE 1:
- Inspect workspace.
- Confirm tool and SDK versions.
- Create project architecture.
- Prepare database entity design.
- Prepare implementation checklist.
- Create frontend and backend scaffolding.

PHASE 2:
- Configure MySQL.
- Create entities and relationships.
- Configure EF Core.
- Add migrations.
- Implement authentication and roles.
- Test registration and login.

PHASE 3:
- Develop Student Dashboard.
- Develop Recruiter Dashboard.
- Develop Admin Dashboard.
- Implement role-based navigation.

PHASE 4:
- Implement job posting.
- Implement eligibility checking.
- Implement applications.
- Implement interviews.
- Implement placement records.

PHASE 5:
- Implement reports and analytics.
- Implement notifications.
- Implement exports.
- Complete UI responsiveness.

PHASE 6:
- Run frontend and backend.
- Execute automated tests.
- Fix all errors.
- Verify complete workflows.
- Update documentation.

After each phase:
- Summarize completed tasks.
- List files created or changed.
- List remaining tasks.
- Report errors and test results.
- Ask for approval before proceeding to the next major phase.

Start with PHASE 1 only.

First inspect the workspace and present the implementation plan. Do not skip architectural planning or start generating random files.

The final application must be a genuinely functional full-stack application, not a static UI demonstration.

Project branding: CampusConnect.
Developed by SK Creative Corner.