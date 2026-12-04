-- ============================================================================
-- CampusConnect - Development & Master Seed Data
-- Note: Admin user is seeded via Backend DbSeeder using Identity PasswordHasher
-- ============================================================================

USE `campusconnect`;

-- 1. Colleges
INSERT INTO `colleges` (`Name`, `Code`, `City`, `State`, `Website`, `IsActive`)
VALUES
    ('CampusConnect Institute of Technology', 'CCIT', 'Chennai', 'Tamil Nadu', 'https://ccit.edu.in', 1),
    ('SK College of Arts and Science', 'SKCAS', 'Bengaluru', 'Karnataka', 'https://skcas.edu.in', 1)
ON DUPLICATE KEY UPDATE
    `Name` = VALUES(`Name`),
    `IsActive` = VALUES(`IsActive`);

-- 2. Departments
INSERT INTO `departments` (`Name`, `Code`, `IsActive`)
VALUES
    ('Computer Science and Engineering', 'CSE', 1),
    ('Information Technology', 'IT', 1),
    ('Computer Applications', 'CA', 1),
    ('Electronics and Communication', 'ECE', 1)
ON DUPLICATE KEY UPDATE
    `Name` = VALUES(`Name`),
    `IsActive` = VALUES(`IsActive`);

-- 3. Courses
INSERT INTO `courses` (`DepartmentId`, `Name`, `Code`, `DegreeLevel`, `DurationYears`, `IsActive`)
SELECT d.`Id`, c.`Name`, c.`Code`, c.`DegreeLevel`, c.`DurationYears`, 1
FROM (
    SELECT 'CSE' AS DeptCode, 'B.Tech Computer Science' AS Name, 'BT-CSE' AS Code, 'UG' AS DegreeLevel, 4 AS DurationYears
    UNION ALL SELECT 'CSE', 'B.Sc Computer Science', 'BSC-CS', 'UG', 3
    UNION ALL SELECT 'IT', 'B.Tech Information Technology', 'BT-IT', 'UG', 4
    UNION ALL SELECT 'CA', 'Bachelor of Computer Applications', 'BCA', 'UG', 3
    UNION ALL SELECT 'CA', 'Master of Computer Applications', 'MCA', 'PG', 2
    UNION ALL SELECT 'ECE', 'B.Tech Electronics and Communication', 'BT-ECE', 'UG', 4
) c
INNER JOIN `departments` d ON d.`Code` = c.`DeptCode`
ON DUPLICATE KEY UPDATE
    `Name` = VALUES(`Name`),
    `IsActive` = VALUES(`IsActive`);

-- 4. Skills
INSERT INTO `skills` (`Name`, `Category`, `IsActive`)
VALUES
    ('C#', 'Technical', 1),
    ('ASP.NET Core', 'Technical', 1),
    ('React', 'Technical', 1),
    ('TypeScript', 'Technical', 1),
    ('MySQL', 'Technical', 1),
    ('Python', 'Technical', 1),
    ('Java', 'Technical', 1),
    ('HTML/CSS', 'Technical', 1),
    ('Communication', 'Soft', 1),
    ('Problem Solving', 'Soft', 1)
ON DUPLICATE KEY UPDATE
    `IsActive` = VALUES(`IsActive`);

-- 5. SystemSettings
INSERT INTO `systemsettings` (`SettingKey`, `SettingValue`, `ValueType`, `Description`)
VALUES
    ('AllowMultipleOffers', 'false', 'Boolean', 'Whether already placed students can continue applying to new jobs'),
    ('RequireAdminJobApproval', 'true', 'Boolean', 'Whether recruiter job postings require Admin moderation before becoming Active'),
    ('RequireVerifiedAcademicsForApply', 'false', 'Boolean', 'Whether student academic records must be Admin-verified before applying')
ON DUPLICATE KEY UPDATE
    `Description` = VALUES(`Description`);
