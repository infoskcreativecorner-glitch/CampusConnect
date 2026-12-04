# CampusConnect Database Schema (`campusconnect`)

Structured MySQL 8.4 LTS schema for **CampusConnect – Smart Campus Placement Management System**.

## Files
1. `01_create_database.sql` — Creates the `campusconnect` database (`utf8mb4` / `utf8mb4_unicode_ci`).
2. `02_create_tables.sql` — Creates all 23 normalized InnoDB tables in dependency order with primary keys, foreign keys, unique constraints, check constraints, indexes, and UTC timestamps (`DATETIME(6)`).

## Table Summary (23 Tables)

### A. Identity, Security, Audit & Notifications (4)
1. `Users` — Core user accounts and roles (`Student`, `Recruiter`, `Admin`)
2. `RefreshTokens` — JWT refresh tokens and revocation metadata
3. `AuditLogs` — System-wide audit trail for sensitive actions
4. `Notifications` — In-app and email notification tracking

### B. Academic Master & Student Profile (8)
5. `Colleges` — Master list of colleges/campuses
6. `Departments` — Academic departments
7. `Courses` — Courses/degrees linked to departments
8. `Students` — Student profiles linked 1-to-1 with `Users`
9. `AcademicRecords` — Qualifications, CGPA/percentage, arrears, and verification status
10. `Skills` — Master catalog of technical and soft skills
11. `StudentSkills` — Unique student-to-skill mappings with proficiency
12. `Resumes` — Multiple uploaded PDF resume versions per student

### C. Companies, Recruiters, Jobs & Eligibility (6)
13. `Companies` — Registered companies and verification workflow
14. `Recruiters` — Recruiter profiles linked to `Users` and `Companies` with approval status
15. `Jobs` — Job postings with moderation lifecycle
16. `JobEligibility` — Scalar job eligibility rules (CGPA, arrears, graduation year, experience)
17. `JobEligiblePrograms` — Eligible departments and courses per job (mandatory/preferred)
18. `JobRequiredSkills` — Required/preferred skills per job

### D. Applications, Interviews & Placements (4)
19. `JobApplications` — Student job applications (unique `(JobId, StudentId)` constraint + resume snapshot)
20. `ApplicationStatusHistory` — Full status transition log with actor and timestamp
21. `Interviews` — Multi-round interview schedules, modes, feedback, and results
22. `Placements` — Final placement offer records linked to valid selected applications

### E. System Configuration (1)
23. `SystemSettings` — Campus-wide configurable placement policies

## Execution
```powershell
& "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe" -h 127.0.0.1 -P 3308 -u root -p -e "SOURCE C:/CampusConnect/database/01_create_database.sql; SOURCE C:/CampusConnect/database/02_create_tables.sql;"
```
