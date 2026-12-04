-- ============================================================================
-- Stored Procedures: Authentication, Registration, Refresh Tokens & Seed
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Auth_GetUserForLogin`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_GetUserForLogin`(
    IN p_Email VARCHAR(255)
)
BEGIN
    SELECT *
    FROM `vw_Auth_UserAccount`
    WHERE LOWER(`Email`) = LOWER(TRIM(p_Email))
    LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_GetUserById`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_GetUserById`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Auth_UserAccount`
    WHERE `UserId` = p_UserId
    LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_RegisterStudent`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_RegisterStudent`(
    IN p_FullName VARCHAR(150),
    IN p_Email VARCHAR(255),
    IN p_PasswordHash VARCHAR(512),
    IN p_PhoneNumber VARCHAR(25),
    IN p_CollegeId BIGINT UNSIGNED,
    IN p_DepartmentId BIGINT UNSIGNED,
    IN p_CourseId BIGINT UNSIGNED,
    IN p_GraduationYear SMALLINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_UserId BIGINT UNSIGNED;
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_CleanEmail VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_CleanEmail = LOWER(TRIM(p_Email));

    IF EXISTS (SELECT 1 FROM `users` WHERE LOWER(`Email`) = v_CleanEmail) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_EMAIL: An account with this email already exists.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM `colleges` WHERE `Id` = p_CollegeId AND `IsActive` = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_COLLEGE: Selected college does not exist or is inactive.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM `departments` WHERE `Id` = p_DepartmentId AND `IsActive` = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_DEPARTMENT: Selected department does not exist or is inactive.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM `courses` WHERE `Id` = p_CourseId AND `DepartmentId` = p_DepartmentId AND `IsActive` = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_COURSE: Selected course does not belong to the chosen department.';
    END IF;

    START TRANSACTION;

    INSERT INTO `users` (`Email`, `PasswordHash`, `FullName`, `PhoneNumber`, `Role`, `IsActive`, `EmailConfirmed`)
    VALUES (v_CleanEmail, p_PasswordHash, TRIM(p_FullName), TRIM(p_PhoneNumber), 'Student', 1, 0);

    SET v_UserId = LAST_INSERT_ID();

    INSERT INTO `students` (`UserId`, `CollegeId`, `DepartmentId`, `CourseId`, `GraduationYear`, `PlacementStatus`)
    VALUES (v_UserId, p_CollegeId, p_DepartmentId, p_CourseId, p_GraduationYear, 'Unplaced');

    SET v_StudentId = LAST_INSERT_ID();

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (v_UserId, 'REGISTER_STUDENT', 'Students', CAST(v_StudentId AS CHAR), CONCAT('Student registered: ', v_CleanEmail), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Auth_UserAccount` WHERE `UserId` = v_UserId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_RegisterRecruiter`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_RegisterRecruiter`(
    IN p_RecruiterName VARCHAR(150),
    IN p_OfficialEmail VARCHAR(255),
    IN p_PasswordHash VARCHAR(512),
    IN p_Phone VARCHAR(25),
    IN p_CompanyName VARCHAR(200),
    IN p_Designation VARCHAR(120),
    IN p_CompanyWebsite VARCHAR(255),
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_UserId BIGINT UNSIGNED;
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_RecruiterId BIGINT UNSIGNED;
    DECLARE v_CleanEmail VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_CleanEmail = LOWER(TRIM(p_OfficialEmail));

    IF EXISTS (SELECT 1 FROM `users` WHERE LOWER(`Email`) = v_CleanEmail)
       OR EXISTS (SELECT 1 FROM `recruiters` WHERE LOWER(`OfficialEmail`) = v_CleanEmail) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_EMAIL: An account with this official email already exists.';
    END IF;

    START TRANSACTION;

    SELECT `Id` INTO v_CompanyId
    FROM `companies`
    WHERE LOWER(`Name`) = LOWER(TRIM(p_CompanyName))
    LIMIT 1;

    IF v_CompanyId IS NULL THEN
        INSERT INTO `companies` (`Name`, `Website`, `VerificationStatus`)
        VALUES (TRIM(p_CompanyName), TRIM(p_CompanyWebsite), 'Pending');
        SET v_CompanyId = LAST_INSERT_ID();
    END IF;

    INSERT INTO `users` (`Email`, `PasswordHash`, `FullName`, `PhoneNumber`, `Role`, `IsActive`, `EmailConfirmed`)
    VALUES (v_CleanEmail, p_PasswordHash, TRIM(p_RecruiterName), TRIM(p_Phone), 'Recruiter', 1, 0);

    SET v_UserId = LAST_INSERT_ID();

    INSERT INTO `recruiters` (`UserId`, `CompanyId`, `Designation`, `OfficialEmail`, `ApprovalStatus`)
    VALUES (v_UserId, v_CompanyId, TRIM(p_Designation), v_CleanEmail, 'Pending');

    SET v_RecruiterId = LAST_INSERT_ID();

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (v_UserId, 'REGISTER_RECRUITER', 'Recruiters', CAST(v_RecruiterId AS CHAR), CONCAT('Pending recruiter registered for ', TRIM(p_CompanyName)), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Auth_UserAccount` WHERE `UserId` = v_UserId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_UpdateLastLogin`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_UpdateLastLogin`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    UPDATE `users`
    SET `LastLoginAtUtc` = UTC_TIMESTAMP(6)
    WHERE `Id` = p_UserId;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'USER_LOGIN', 'Users', CAST(p_UserId AS CHAR), 'Successful login', p_IpAddress);
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_SaveRefreshToken`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_SaveRefreshToken`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_TokenHash VARCHAR(255),
    IN p_ExpiresAtUtc DATETIME(6),
    IN p_CreatedByIp VARCHAR(45)
)
BEGIN
    INSERT INTO `refreshtokens` (`UserId`, `TokenHash`, `ExpiresAtUtc`, `CreatedByIp`)
    VALUES (p_UserId, p_TokenHash, p_ExpiresAtUtc, p_CreatedByIp);
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_GetRefreshToken`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_GetRefreshToken`(
    IN p_TokenHash VARCHAR(255)
)
BEGIN
    SELECT
        rt.`Id` AS `RefreshTokenId`,
        rt.`UserId`,
        rt.`TokenHash`,
        rt.`ExpiresAtUtc`,
        rt.`RevokedAtUtc`,
        rt.`ReplacedByTokenHash`,
        v.`Email`,
        v.`FullName`,
        v.`Role`,
        v.`IsActive`,
        v.`RecruiterApprovalStatus`
    FROM `refreshtokens` rt
    INNER JOIN `vw_Auth_UserAccount` v ON v.`UserId` = rt.`UserId`
    WHERE rt.`TokenHash` = p_TokenHash
    LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_RevokeRefreshToken`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_RevokeRefreshToken`(
    IN p_TokenHash VARCHAR(255),
    IN p_ReplacedByTokenHash VARCHAR(255)
)
BEGIN
    UPDATE `refreshtokens`
    SET
        `RevokedAtUtc` = UTC_TIMESTAMP(6),
        `ReplacedByTokenHash` = p_ReplacedByTokenHash
    WHERE `TokenHash` = p_TokenHash AND `RevokedAtUtc` IS NULL;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_RevokeAllUserTokens`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_RevokeAllUserTokens`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    UPDATE `refreshtokens`
    SET `RevokedAtUtc` = UTC_TIMESTAMP(6)
    WHERE `UserId` = p_UserId AND `RevokedAtUtc` IS NULL;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'USER_LOGOUT', 'Users', CAST(p_UserId AS CHAR), 'Refresh tokens revoked', p_IpAddress);
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_SetPasswordResetToken`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_SetPasswordResetToken`(
    IN p_Email VARCHAR(255),
    IN p_ResetTokenHash VARCHAR(255),
    IN p_ExpiresAtUtc DATETIME(6),
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_UserId BIGINT UNSIGNED;

    SELECT `Id` INTO v_UserId
    FROM `users`
    WHERE LOWER(`Email`) = LOWER(TRIM(p_Email)) AND `IsActive` = 1
    LIMIT 1;

    IF v_UserId IS NOT NULL THEN
        UPDATE `users`
        SET
            `PasswordResetTokenHash` = p_ResetTokenHash,
            `PasswordResetExpiresAtUtc` = p_ExpiresAtUtc
        WHERE `Id` = v_UserId;

        INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
        VALUES (v_UserId, 'PASSWORD_RESET_REQUESTED', 'Users', CAST(v_UserId AS CHAR), 'Password reset token generated', p_IpAddress);
    END IF;

    SELECT v_UserId AS `UserId`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_ResetPassword`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_ResetPassword`(
    IN p_ResetTokenHash VARCHAR(255),
    IN p_NewPasswordHash VARCHAR(512),
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_UserId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id` INTO v_UserId
    FROM `users`
    WHERE `PasswordResetTokenHash` = p_ResetTokenHash
      AND `PasswordResetExpiresAtUtc` > UTC_TIMESTAMP(6)
      AND `IsActive` = 1
    LIMIT 1;

    IF v_UserId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RESET_TOKEN: Reset token is invalid or expired.';
    END IF;

    START TRANSACTION;

    UPDATE `users`
    SET
        `PasswordHash` = p_NewPasswordHash,
        `PasswordResetTokenHash` = NULL,
        `PasswordResetExpiresAtUtc` = NULL
    WHERE `Id` = v_UserId;

    UPDATE `refreshtokens`
    SET `RevokedAtUtc` = UTC_TIMESTAMP(6)
    WHERE `UserId` = v_UserId AND `RevokedAtUtc` IS NULL;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (v_UserId, 'PASSWORD_RESET_COMPLETED', 'Users', CAST(v_UserId AS CHAR), 'Password updated and tokens revoked', p_IpAddress);

    COMMIT;

    SELECT v_UserId AS `UserId`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Auth_SeedAdminUser`;
DELIMITER $$
CREATE PROCEDURE `sp_Auth_SeedAdminUser`(
    IN p_FullName VARCHAR(150),
    IN p_Email VARCHAR(255),
    IN p_PasswordHash VARCHAR(512),
    IN p_PhoneNumber VARCHAR(25)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `users` WHERE LOWER(`Email`) = LOWER(TRIM(p_Email))) THEN
        INSERT INTO `users` (`Email`, `PasswordHash`, `FullName`, `PhoneNumber`, `Role`, `IsActive`, `EmailConfirmed`)
        VALUES (LOWER(TRIM(p_Email)), p_PasswordHash, TRIM(p_FullName), TRIM(p_PhoneNumber), 'Admin', 1, 1);
    END IF;
END$$
DELIMITER ;
