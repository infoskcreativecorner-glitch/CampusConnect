-- ============================================================================
-- Views: Authentication & Account Context
-- ============================================================================

USE `campusconnect`;

CREATE OR REPLACE VIEW `vw_Auth_UserAccount` AS
SELECT
    u.`Id` AS `UserId`,
    u.`Email`,
    u.`PasswordHash`,
    u.`FullName`,
    u.`PhoneNumber`,
    CAST(u.`Role` AS CHAR) AS `Role`,
    u.`IsActive`,
    u.`EmailConfirmed`,
    u.`LastLoginAtUtc`,
    u.`PasswordResetTokenHash`,
    u.`PasswordResetExpiresAtUtc`,
    s.`Id` AS `StudentId`,
    s.`CollegeId`,
    s.`DepartmentId`,
    s.`CourseId`,
    s.`GraduationYear`,
    s.`ProfilePhotoUrl`,
    CAST(s.`PlacementStatus` AS CHAR) AS `PlacementStatus`,
    r.`Id` AS `RecruiterId`,
    r.`CompanyId`,
    CAST(r.`ApprovalStatus` AS CHAR) AS `RecruiterApprovalStatus`,
    c.`Name` AS `CompanyName`,
    CAST(c.`VerificationStatus` AS CHAR) AS `CompanyVerificationStatus`
FROM `users` u
LEFT JOIN `students` s ON s.`UserId` = u.`Id`
LEFT JOIN `recruiters` r ON r.`UserId` = u.`Id`
LEFT JOIN `companies` c ON c.`Id` = r.`CompanyId`;
