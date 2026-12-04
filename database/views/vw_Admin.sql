-- ============================================================================
-- Views: Admin Dashboard Metrics, Entities & Master Views
-- ============================================================================

USE `campusconnect`;

CREATE OR REPLACE VIEW `vw_Admin_DashboardStats` AS
SELECT
    (SELECT COUNT(*) FROM `students` s INNER JOIN `users` u ON u.`Id` = s.`UserId`) AS `TotalStudents`,
    (SELECT COUNT(*) FROM `companies`) AS `RegisteredCompanies`,
    (SELECT COUNT(*) FROM `recruiters` WHERE `ApprovalStatus` = 'Pending') AS `PendingRecruiterApprovals`,
    (SELECT COUNT(*) FROM `jobs` WHERE `Status` = 'Active') AS `ActiveJobPostings`,
    (SELECT COUNT(*) FROM `jobapplications`) AS `TotalApplications`,
    (SELECT COUNT(*) FROM `students` WHERE `PlacementStatus` = 'Placed') AS `TotalPlacedStudents`,
    (SELECT COUNT(*) FROM `students` WHERE `PlacementStatus` = 'Unplaced') AS `UnplacedStudents`;

CREATE OR REPLACE VIEW `vw_Admin_Students` AS
SELECT
    s.`Id` AS `StudentId`,
    u.`Id` AS `UserId`,
    u.`FullName`,
    u.`Email`,
    u.`PhoneNumber`,
    u.`IsActive`,
    s.`RegisterNumber`,
    s.`GraduationYear`,
    CAST(s.`PlacementStatus` AS CHAR) AS `PlacementStatus`,
    c.`Id` AS `CollegeId`,
    c.`Name` AS `CollegeName`,
    d.`Id` AS `DepartmentId`,
    d.`Name` AS `DepartmentName`,
    cr.`Id` AS `CourseId`,
    cr.`Name` AS `CourseName`,
    ar.`CGPA`,
    ar.`ActiveArrears`,
    COALESCE(ar.`IsVerified`, 0) AS `AcademicsVerified`,
    u.`CreatedAtUtc`
FROM `students` s
INNER JOIN `users` u ON u.`Id` = s.`UserId`
INNER JOIN `colleges` c ON c.`Id` = s.`CollegeId`
INNER JOIN `departments` d ON d.`Id` = s.`DepartmentId`
INNER JOIN `courses` cr ON cr.`Id` = s.`CourseId`
LEFT JOIN `academicrecords` ar ON ar.`StudentId` = s.`Id` AND ar.`IsCurrent` = 1;

CREATE OR REPLACE VIEW `vw_Admin_Recruiters` AS
SELECT
    r.`Id` AS `RecruiterId`,
    u.`Id` AS `UserId`,
    u.`FullName`,
    r.`OfficialEmail`,
    u.`PhoneNumber`,
    u.`IsActive`,
    r.`Designation`,
    CAST(r.`ApprovalStatus` AS CHAR) AS `ApprovalStatus`,
    r.`ApprovalNotes`,
    r.`ApprovedAtUtc`,
    comp.`Id` AS `CompanyId`,
    comp.`Name` AS `CompanyName`,
    comp.`Website` AS `CompanyWebsite`,
    CAST(comp.`VerificationStatus` AS CHAR) AS `CompanyVerificationStatus`,
    r.`CreatedAtUtc`
FROM `recruiters` r
INNER JOIN `users` u ON u.`Id` = r.`UserId`
INNER JOIN `companies` comp ON comp.`Id` = r.`CompanyId`;

CREATE OR REPLACE VIEW `vw_Admin_Companies` AS
SELECT
    comp.`Id` AS `CompanyId`,
    comp.`Name`,
    comp.`RegistrationNumber`,
    comp.`Website`,
    comp.`Industry`,
    comp.`Location`,
    CAST(comp.`VerificationStatus` AS CHAR) AS `VerificationStatus`,
    comp.`VerificationNotes`,
    comp.`VerifiedAtUtc`,
    (SELECT COUNT(*) FROM `recruiters` r WHERE r.`CompanyId` = comp.`Id`) AS `RecruiterCount`,
    (SELECT COUNT(*) FROM `jobs` j WHERE j.`CompanyId` = comp.`Id`) AS `JobCount`,
    comp.`CreatedAtUtc`
FROM `companies` comp;

CREATE OR REPLACE VIEW `vw_Admin_Departments` AS
SELECT
    d.`Id`,
    d.`Name`,
    d.`Code`,
    d.`IsActive`,
    (SELECT COUNT(*) FROM `courses` c WHERE c.`DepartmentId` = d.`Id`) AS `CourseCount`,
    (SELECT COUNT(*) FROM `students` s WHERE s.`DepartmentId` = d.`Id`) AS `StudentCount`,
    d.`CreatedAtUtc`,
    d.`UpdatedAtUtc`
FROM `departments` d;

CREATE OR REPLACE VIEW `vw_Admin_Courses` AS
SELECT
    c.`Id`,
    c.`DepartmentId`,
    d.`Name` AS `DepartmentName`,
    c.`Name`,
    c.`Code`,
    CAST(c.`DegreeLevel` AS CHAR) AS `DegreeLevel`,
    c.`DurationYears`,
    c.`IsActive`,
    c.`CreatedAtUtc`,
    c.`UpdatedAtUtc`
FROM `courses` c
INNER JOIN `departments` d ON d.`Id` = c.`DepartmentId`;

CREATE OR REPLACE VIEW `vw_Admin_Skills` AS
SELECT
    sk.`Id`,
    sk.`Name`,
    CAST(sk.`Category` AS CHAR) AS `Category`,
    sk.`IsActive`,
    (SELECT COUNT(*) FROM `studentskills` ss WHERE ss.`SkillId` = sk.`Id`) AS `StudentUsageCount`,
    sk.`CreatedAtUtc`
FROM `skills` sk;
