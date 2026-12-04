-- ============================================================================
-- Views: Student Profile, Academics, Skills & Resumes
-- ============================================================================

USE `campusconnect`;

CREATE OR REPLACE VIEW `vw_Student_Profile` AS
SELECT
    s.`Id` AS `StudentId`,
    s.`UserId`,
    u.`FullName`,
    u.`Email`,
    u.`PhoneNumber`,
    s.`CollegeId`,
    c.`Name` AS `CollegeName`,
    s.`DepartmentId`,
    d.`Name` AS `DepartmentName`,
    s.`CourseId`,
    cr.`Name` AS `CourseName`,
    s.`RegisterNumber`,
    s.`GraduationYear`,
    CAST(s.`Gender` AS CHAR) AS `Gender`,
    s.`DateOfBirth`,
    s.`Address`,
    s.`LinkedInUrl`,
    s.`GitHubUrl`,
    s.`PortfolioUrl`,
    s.`ProfilePhotoUrl`,
    s.`ExperienceMonths`,
    CAST(s.`PlacementStatus` AS CHAR) AS `PlacementStatus`,
    s.`CreatedAtUtc`,
    s.`UpdatedAtUtc`
FROM `students` s
INNER JOIN `users` u ON u.`Id` = s.`UserId`
INNER JOIN `colleges` c ON c.`Id` = s.`CollegeId`
INNER JOIN `departments` d ON d.`Id` = s.`DepartmentId`
INNER JOIN `courses` cr ON cr.`Id` = s.`CourseId`;

CREATE OR REPLACE VIEW `vw_Student_AcademicRecords` AS
SELECT
    ar.`Id`,
    ar.`StudentId`,
    s.`UserId`,
    CAST(ar.`QualificationLevel` AS CHAR) AS `QualificationLevel`,
    ar.`InstitutionName`,
    ar.`BoardOrUniversity`,
    ar.`CGPA`,
    ar.`Percentage`,
    ar.`ActiveArrears`,
    ar.`TotalBacklogsHistory`,
    ar.`PassingYear`,
    ar.`IsCurrent`,
    ar.`IsVerified`,
    ar.`VerifiedAtUtc`,
    ar.`UpdatedAtUtc`
FROM `academicrecords` ar
INNER JOIN `students` s ON s.`Id` = ar.`StudentId`;

CREATE OR REPLACE VIEW `vw_Student_Skills` AS
SELECT
    ss.`Id`,
    ss.`StudentId`,
    s.`UserId`,
    ss.`SkillId`,
    sk.`Name` AS `SkillName`,
    CAST(sk.`Category` AS CHAR) AS `Category`,
    CAST(ss.`ProficiencyLevel` AS CHAR) AS `ProficiencyLevel`,
    ss.`CreatedAtUtc`
FROM `studentskills` ss
INNER JOIN `students` s ON s.`Id` = ss.`StudentId`
INNER JOIN `skills` sk ON sk.`Id` = ss.`SkillId`;

CREATE OR REPLACE VIEW `vw_Student_Resumes` AS
SELECT
    r.`Id`,
    r.`StudentId`,
    s.`UserId`,
    r.`Title`,
    r.`OriginalFileName`,
    r.`StoredFileName`,
    r.`StoragePath`,
    r.`ContentType`,
    r.`FileSizeBytes`,
    r.`VersionNumber`,
    r.`IsDefault`,
    r.`UploadedAtUtc`
FROM `resumes` r
INNER JOIN `students` s ON s.`Id` = r.`StudentId`;
