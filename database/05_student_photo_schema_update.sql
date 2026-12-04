-- ============================================================================
-- Incremental Migration: Add Student ProfilePhotoUrl column, views & SP
-- Safe to run multiple times (idempotent) on campusconnect database.
-- ============================================================================

USE `campusconnect`;

SET @col_exists := (
    SELECT COUNT(*)
    FROM `information_schema`.`COLUMNS`
    WHERE `TABLE_SCHEMA` = 'campusconnect'
      AND LOWER(`TABLE_NAME`) = 'students'
      AND LOWER(`COLUMN_NAME`) = 'profilephotourl'
);

SET @ddl := IF(
    @col_exists = 0,
    'ALTER TABLE `students` ADD COLUMN `ProfilePhotoUrl` VARCHAR(300) NULL AFTER `PortfolioUrl`',
    'SELECT ''ProfilePhotoUrl column already exists'' AS Info'
);

PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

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

DROP PROCEDURE IF EXISTS `sp_Student_UpdateProfilePhoto`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_UpdateProfilePhoto`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_ProfilePhotoUrl VARCHAR(300),
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_PreviousPhotoUrl VARCHAR(300);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id`, `ProfilePhotoUrl`
    INTO v_StudentId, v_PreviousPhotoUrl
    FROM `students`
    WHERE `UserId` = p_UserId
    LIMIT 1;

    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    START TRANSACTION;

    UPDATE `students`
    SET `ProfilePhotoUrl` = NULLIF(TRIM(p_ProfilePhotoUrl), '')
    WHERE `Id` = v_StudentId;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (
        p_UserId,
        'UPDATE_STUDENT_PHOTO',
        'Students',
        CAST(v_StudentId AS CHAR),
        IF(NULLIF(TRIM(p_ProfilePhotoUrl), '') IS NULL, 'Student removed profile photo', 'Student updated profile photo'),
        p_IpAddress
    );

    COMMIT;

    SELECT v_PreviousPhotoUrl AS `PreviousProfilePhotoUrl`;
    SELECT * FROM `vw_Student_Profile` WHERE `UserId` = p_UserId LIMIT 1;
END$$
DELIMITER ;
