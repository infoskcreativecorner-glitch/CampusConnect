-- ============================================================================
-- Views: Registration Master Lookups
-- ============================================================================

USE `campusconnect`;

CREATE OR REPLACE VIEW `vw_Master_ActiveColleges` AS
SELECT `Id`, `Name`, `Code`, `City`, `State`
FROM `colleges`
WHERE `IsActive` = 1
ORDER BY `Name`;

CREATE OR REPLACE VIEW `vw_Master_ActiveDepartments` AS
SELECT `Id`, `Name`, `Code`
FROM `departments`
WHERE `IsActive` = 1
ORDER BY `Name`;

CREATE OR REPLACE VIEW `vw_Master_ActiveCourses` AS
SELECT c.`Id`, c.`DepartmentId`, c.`Name`, c.`Code`, CAST(c.`DegreeLevel` AS CHAR) AS `DegreeLevel`, c.`DurationYears`
FROM `courses` c
INNER JOIN `departments` d ON d.`Id` = c.`DepartmentId`
WHERE c.`IsActive` = 1 AND d.`IsActive` = 1
ORDER BY c.`Name`;
