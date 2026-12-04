-- ============================================================================
-- Views: Notifications & Placement Analytics (7 Report Datasets)
-- ============================================================================

USE `campusconnect`;

CREATE OR REPLACE VIEW `vw_Notifications_User` AS
SELECT
    n.`Id`,
    n.`UserId`,
    n.`Title`,
    n.`Message`,
    CAST(n.`Type` AS CHAR) AS `Type`,
    n.`ReferenceType`,
    n.`ReferenceId`,
    n.`IsRead`,
    n.`ReadAtUtc`,
    n.`EmailSent`,
    n.`CreatedAtUtc`
FROM `notifications` n;

-- 1. Department-wise placements
CREATE OR REPLACE VIEW `vw_Analytics_DepartmentPlacements` AS
SELECT
    d.`Id` AS `DepartmentId`,
    d.`Name` AS `DepartmentName`,
    d.`Code` AS `DepartmentCode`,
    COUNT(DISTINCT s.`Id`) AS `TotalStudents`,
    COUNT(DISTINCT CASE WHEN s.`PlacementStatus` = 'Placed' THEN s.`Id` END) AS `PlacedStudents`,
    COALESCE(ROUND(AVG(p.`PackageOffered`), 2), 0) AS `AveragePackage`,
    COALESCE(MAX(p.`PackageOffered`), 0) AS `HighestPackage`
FROM `departments` d
LEFT JOIN `students` s ON s.`DepartmentId` = d.`Id`
LEFT JOIN `placements` p ON p.`StudentId` = s.`Id`
GROUP BY d.`Id`, d.`Name`, d.`Code`;

-- 2. Course-wise placements
CREATE OR REPLACE VIEW `vw_Analytics_CoursePlacements` AS
SELECT
    c.`Id` AS `CourseId`,
    c.`Name` AS `CourseName`,
    c.`Code` AS `CourseCode`,
    d.`Name` AS `DepartmentName`,
    COUNT(DISTINCT s.`Id`) AS `TotalStudents`,
    COUNT(DISTINCT CASE WHEN s.`PlacementStatus` = 'Placed' THEN s.`Id` END) AS `PlacedStudents`
FROM `courses` c
INNER JOIN `departments` d ON d.`Id` = c.`DepartmentId`
LEFT JOIN `students` s ON s.`CourseId` = c.`Id`
GROUP BY c.`Id`, c.`Name`, c.`Code`, d.`Name`;

-- 3. Company-wise recruitment
CREATE OR REPLACE VIEW `vw_Analytics_CompanyRecruitment` AS
SELECT
    comp.`Id` AS `CompanyId`,
    comp.`Name` AS `CompanyName`,
    COUNT(DISTINCT j.`Id`) AS `TotalJobs`,
    COUNT(DISTINCT ja.`Id`) AS `TotalApplications`,
    COUNT(DISTINCT p.`Id`) AS `SelectedCount`,
    COALESCE(MAX(p.`PackageOffered`), 0) AS `HighestPackage`
FROM `companies` comp
LEFT JOIN `jobs` j ON j.`CompanyId` = comp.`Id`
LEFT JOIN `jobapplications` ja ON ja.`JobId` = j.`Id`
LEFT JOIN `placements` p ON p.`CompanyId` = comp.`Id`
GROUP BY comp.`Id`, comp.`Name`;

-- 4. Monthly applications
CREATE OR REPLACE VIEW `vw_Analytics_MonthlyApplications` AS
SELECT
    DATE_FORMAT(ja.`AppliedAtUtc`, '%Y-%m') AS `MonthKey`,
    COUNT(*) AS `TotalApplications`,
    SUM(CASE WHEN ja.`CurrentStatus` = 'Shortlisted' THEN 1 ELSE 0 END) AS `ShortlistedCount`,
    SUM(CASE WHEN ja.`CurrentStatus` = 'Selected' THEN 1 ELSE 0 END) AS `SelectedCount`,
    SUM(CASE WHEN ja.`CurrentStatus` = 'Rejected' THEN 1 ELSE 0 END) AS `RejectedCount`
FROM `jobapplications` ja
GROUP BY DATE_FORMAT(ja.`AppliedAtUtc`, '%Y-%m');

-- 5. Year-wise placement trends
CREATE OR REPLACE VIEW `vw_Analytics_YearlyTrends` AS
SELECT
    s.`GraduationYear`,
    COUNT(DISTINCT s.`Id`) AS `TotalStudents`,
    COUNT(DISTINCT CASE WHEN s.`PlacementStatus` = 'Placed' THEN s.`Id` END) AS `PlacedStudents`,
    COUNT(DISTINCT p.`Id`) AS `TotalOffers`
FROM `students` s
LEFT JOIN `placements` p ON p.`StudentId` = s.`Id`
GROUP BY s.`GraduationYear`;

-- 6. Selected vs Rejected & Application Status Breakdown
CREATE OR REPLACE VIEW `vw_Analytics_SelectionBreakdown` AS
SELECT
    CAST(ja.`CurrentStatus` AS CHAR) AS `Status`,
    COUNT(*) AS `Count`
FROM `jobapplications` ja
GROUP BY ja.`CurrentStatus`;

-- 7. Job application statistics
CREATE OR REPLACE VIEW `vw_Analytics_JobApplicationStats` AS
SELECT
    j.`Id` AS `JobId`,
    j.`Title` AS `JobTitle`,
    c.`Name` AS `CompanyName`,
    CAST(j.`Status` AS CHAR) AS `JobStatus`,
    j.`OpeningsCount`,
    COUNT(ja.`Id`) AS `ApplicantCount`,
    SUM(CASE WHEN ja.`CurrentStatus` = 'Shortlisted' THEN 1 ELSE 0 END) AS `ShortlistedCount`,
    SUM(CASE WHEN ja.`CurrentStatus` = 'Selected' THEN 1 ELSE 0 END) AS `SelectedCount`,
    SUM(CASE WHEN ja.`CurrentStatus` = 'Rejected' THEN 1 ELSE 0 END) AS `RejectedCount`
FROM `jobs` j
INNER JOIN `companies` c ON c.`Id` = j.`CompanyId`
LEFT JOIN `jobapplications` ja ON ja.`JobId` = j.`Id`
GROUP BY j.`Id`, j.`Title`, c.`Name`, j.`Status`, j.`OpeningsCount`;
