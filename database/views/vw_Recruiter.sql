-- ============================================================================
-- Views: Recruiter Profile & Company Context
-- ============================================================================

USE `campusconnect`;

CREATE OR REPLACE VIEW `vw_Recruiter_CompanyProfile` AS
SELECT
    r.`Id` AS `RecruiterId`,
    r.`UserId`,
    u.`FullName` AS `RecruiterName`,
    r.`OfficialEmail`,
    u.`PhoneNumber`,
    r.`Designation`,
    CAST(r.`ApprovalStatus` AS CHAR) AS `ApprovalStatus`,
    c.`Id` AS `CompanyId`,
    c.`Name` AS `CompanyName`,
    c.`RegistrationNumber`,
    c.`Website`,
    c.`Industry`,
    c.`Location`,
    c.`Description`,
    CAST(c.`VerificationStatus` AS CHAR) AS `VerificationStatus`,
    c.`VerificationNotes`,
    c.`UpdatedAtUtc`
FROM `recruiters` r
INNER JOIN `users` u ON u.`Id` = r.`UserId`
INNER JOIN `companies` c ON c.`Id` = r.`CompanyId`;
