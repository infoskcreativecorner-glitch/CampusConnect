-- ============================================================================
-- Stored Procedures: Admin Dashboard, Approvals, Verification & Masters
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Admin_GetDashboardStats`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetDashboardStats`()
BEGIN
    SELECT * FROM `vw_Admin_DashboardStats` LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetStudents`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetStudents`(
    IN p_Search VARCHAR(150),
    IN p_DepartmentId BIGINT UNSIGNED,
    IN p_IsActive TINYINT,
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;
    DECLARE v_SearchTerm VARCHAR(160);

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;
    SET v_SearchTerm = CASE WHEN p_Search IS NULL OR TRIM(p_Search) = '' THEN NULL ELSE CONCAT('%', TRIM(p_Search), '%') END;

    SELECT COUNT(*) AS `TotalCount`
    FROM `vw_Admin_Students`
    WHERE (v_SearchTerm IS NULL OR `FullName` LIKE v_SearchTerm OR `Email` LIKE v_SearchTerm OR COALESCE(`RegisterNumber`, '') LIKE v_SearchTerm)
      AND (p_DepartmentId IS NULL OR `DepartmentId` = p_DepartmentId)
      AND (p_IsActive IS NULL OR `IsActive` = p_IsActive);

    SELECT *
    FROM `vw_Admin_Students`
    WHERE (v_SearchTerm IS NULL OR `FullName` LIKE v_SearchTerm OR `Email` LIKE v_SearchTerm OR COALESCE(`RegisterNumber`, '') LIKE v_SearchTerm)
      AND (p_DepartmentId IS NULL OR `DepartmentId` = p_DepartmentId)
      AND (p_IsActive IS NULL OR `IsActive` = p_IsActive)
    ORDER BY `CreatedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_ToggleUserActive`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_ToggleUserActive`(
    IN p_TargetUserId BIGINT UNSIGNED,
    IN p_IsActive TINYINT(1),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_Role VARCHAR(30);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT CAST(`Role` AS CHAR) INTO v_Role FROM `users` WHERE `Id` = p_TargetUserId LIMIT 1;

    IF v_Role IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: User account not found.';
    END IF;

    IF p_TargetUserId = p_ActorUserId AND p_IsActive = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_OPERATION: Admin cannot deactivate their own account.';
    END IF;

    START TRANSACTION;

    UPDATE `users`
    SET `IsActive` = p_IsActive
    WHERE `Id` = p_TargetUserId;

    IF p_IsActive = 0 THEN
        UPDATE `refreshtokens`
        SET `RevokedAtUtc` = UTC_TIMESTAMP(6)
        WHERE `UserId` = p_TargetUserId AND `RevokedAtUtc` IS NULL;
    END IF;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (
        p_ActorUserId,
        IF(p_IsActive = 1, 'USER_ACTIVATED', 'USER_DEACTIVATED'),
        'Users',
        CAST(p_TargetUserId AS CHAR),
        CONCAT('Set IsActive=', p_IsActive, ' for role ', v_Role),
        p_IpAddress
    );

    COMMIT;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetRecruiters`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetRecruiters`(
    IN p_Search VARCHAR(150),
    IN p_ApprovalStatus VARCHAR(30),
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;
    DECLARE v_SearchTerm VARCHAR(160);

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;
    SET v_SearchTerm = CASE WHEN p_Search IS NULL OR TRIM(p_Search) = '' THEN NULL ELSE CONCAT('%', TRIM(p_Search), '%') END;

    SELECT COUNT(*) AS `TotalCount`
    FROM `vw_Admin_Recruiters`
    WHERE (v_SearchTerm IS NULL OR `FullName` LIKE v_SearchTerm OR `OfficialEmail` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm)
      AND (p_ApprovalStatus IS NULL OR TRIM(p_ApprovalStatus) = '' OR `ApprovalStatus` = TRIM(p_ApprovalStatus));

    SELECT *
    FROM `vw_Admin_Recruiters`
    WHERE (v_SearchTerm IS NULL OR `FullName` LIKE v_SearchTerm OR `OfficialEmail` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm)
      AND (p_ApprovalStatus IS NULL OR TRIM(p_ApprovalStatus) = '' OR `ApprovalStatus` = TRIM(p_ApprovalStatus))
    ORDER BY FIELD(`ApprovalStatus`, 'Pending', 'Approved', 'Rejected'), `CreatedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_UpdateRecruiterApproval`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_UpdateRecruiterApproval`(
    IN p_RecruiterId BIGINT UNSIGNED,
    IN p_ApprovalStatus VARCHAR(30),
    IN p_Notes VARCHAR(500),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_UserId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_ApprovalStatus NOT IN ('Approved', 'Rejected') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STATUS: Approval status must be Approved or Rejected.';
    END IF;

    SELECT `UserId` INTO v_UserId FROM `recruiters` WHERE `Id` = p_RecruiterId LIMIT 1;

    IF v_UserId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Recruiter record not found.';
    END IF;

    START TRANSACTION;

    UPDATE `recruiters`
    SET
        `ApprovalStatus` = p_ApprovalStatus,
        `ApprovalNotes` = NULLIF(TRIM(p_Notes), ''),
        `ApprovedByUserId` = p_ActorUserId,
        `ApprovedAtUtc` = UTC_TIMESTAMP(6)
    WHERE `Id` = p_RecruiterId;

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    VALUES (
        v_UserId,
        CONCAT('Recruiter Account ', p_ApprovalStatus),
        IF(p_ApprovalStatus = 'Approved',
            'Your CampusConnect recruiter account has been approved by the Placement Admin.',
            CONCAT('Your recruiter registration was rejected. ', COALESCE(NULLIF(TRIM(p_Notes), ''), ''))),
        'Approval',
        'Recruiters',
        p_RecruiterId
    );

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (
        p_ActorUserId,
        CONCAT('RECRUITER_', UPPER(p_ApprovalStatus)),
        'Recruiters',
        CAST(p_RecruiterId AS CHAR),
        COALESCE(NULLIF(TRIM(p_Notes), ''), CONCAT('Recruiter ', p_ApprovalStatus)),
        p_IpAddress
    );

    COMMIT;

    SELECT * FROM `vw_Admin_Recruiters` WHERE `RecruiterId` = p_RecruiterId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetCompanies`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetCompanies`(
    IN p_Search VARCHAR(150),
    IN p_VerificationStatus VARCHAR(30),
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;
    DECLARE v_SearchTerm VARCHAR(160);

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;
    SET v_SearchTerm = CASE WHEN p_Search IS NULL OR TRIM(p_Search) = '' THEN NULL ELSE CONCAT('%', TRIM(p_Search), '%') END;

    SELECT COUNT(*) AS `TotalCount`
    FROM `vw_Admin_Companies`
    WHERE (v_SearchTerm IS NULL OR `Name` LIKE v_SearchTerm OR COALESCE(`Industry`, '') LIKE v_SearchTerm OR COALESCE(`Location`, '') LIKE v_SearchTerm)
      AND (p_VerificationStatus IS NULL OR TRIM(p_VerificationStatus) = '' OR `VerificationStatus` = TRIM(p_VerificationStatus));

    SELECT *
    FROM `vw_Admin_Companies`
    WHERE (v_SearchTerm IS NULL OR `Name` LIKE v_SearchTerm OR COALESCE(`Industry`, '') LIKE v_SearchTerm OR COALESCE(`Location`, '') LIKE v_SearchTerm)
      AND (p_VerificationStatus IS NULL OR TRIM(p_VerificationStatus) = '' OR `VerificationStatus` = TRIM(p_VerificationStatus))
    ORDER BY FIELD(`VerificationStatus`, 'Pending', 'Verified', 'Rejected'), `CreatedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_UpdateCompanyVerification`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_UpdateCompanyVerification`(
    IN p_CompanyId BIGINT UNSIGNED,
    IN p_VerificationStatus VARCHAR(30),
    IN p_Notes VARCHAR(500),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_CompanyName VARCHAR(200);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_VerificationStatus NOT IN ('Verified', 'Rejected') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STATUS: Verification status must be Verified or Rejected.';
    END IF;

    SELECT `Name` INTO v_CompanyName FROM `companies` WHERE `Id` = p_CompanyId LIMIT 1;

    IF v_CompanyName IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Company record not found.';
    END IF;

    START TRANSACTION;

    UPDATE `companies`
    SET
        `VerificationStatus` = p_VerificationStatus,
        `VerificationNotes` = NULLIF(TRIM(p_Notes), ''),
        `VerifiedByUserId` = p_ActorUserId,
        `VerifiedAtUtc` = UTC_TIMESTAMP(6)
    WHERE `Id` = p_CompanyId;

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    SELECT
        r.`UserId`,
        CONCAT('Company Verification ', p_VerificationStatus),
        CONCAT('Company "', v_CompanyName, '" has been marked as ', p_VerificationStatus, '.'),
        'Approval',
        'Companies',
        p_CompanyId
    FROM `recruiters` r
    WHERE r.`CompanyId` = p_CompanyId;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (
        p_ActorUserId,
        CONCAT('COMPANY_', UPPER(p_VerificationStatus)),
        'Companies',
        CAST(p_CompanyId AS CHAR),
        COALESCE(NULLIF(TRIM(p_Notes), ''), CONCAT('Company ', p_VerificationStatus)),
        p_IpAddress
    );

    COMMIT;

    SELECT * FROM `vw_Admin_Companies` WHERE `CompanyId` = p_CompanyId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetDepartments`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetDepartments`()
BEGIN
    SELECT * FROM `vw_Admin_Departments` ORDER BY `Name`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_SaveDepartment`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_SaveDepartment`(
    IN p_Id BIGINT UNSIGNED,
    IN p_Name VARCHAR(150),
    IN p_Code VARCHAR(30),
    IN p_IsActive TINYINT(1),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_TargetId BIGINT UNSIGNED;
    DECLARE v_CleanName VARCHAR(150);
    DECLARE v_CleanCode VARCHAR(30);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_CleanName = TRIM(p_Name);
    SET v_CleanCode = UPPER(TRIM(p_Code));

    IF EXISTS (
        SELECT 1 FROM `departments`
        WHERE (`Name` = v_CleanName OR `Code` = v_CleanCode)
          AND (p_Id IS NULL OR `Id` <> p_Id)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_ENTRY: Department name or code already exists.';
    END IF;

    START TRANSACTION;

    IF p_Id IS NULL OR p_Id = 0 THEN
        INSERT INTO `departments` (`Name`, `Code`, `IsActive`)
        VALUES (v_CleanName, v_CleanCode, COALESCE(p_IsActive, 1));
        SET v_TargetId = LAST_INSERT_ID();
    ELSE
        IF NOT EXISTS (SELECT 1 FROM `departments` WHERE `Id` = p_Id) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Department not found.';
        END IF;

        UPDATE `departments`
        SET `Name` = v_CleanName, `Code` = v_CleanCode, `IsActive` = COALESCE(p_IsActive, 1)
        WHERE `Id` = p_Id;
        SET v_TargetId = p_Id;
    END IF;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_ActorUserId, IF(p_Id IS NULL OR p_Id = 0, 'CREATE_DEPARTMENT', 'UPDATE_DEPARTMENT'), 'Departments', CAST(v_TargetId AS CHAR), CONCAT(v_CleanCode, ' - ', v_CleanName), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Admin_Departments` WHERE `Id` = v_TargetId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetCourses`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetCourses`()
BEGIN
    SELECT * FROM `vw_Admin_Courses` ORDER BY `DepartmentName`, `Name`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_SaveCourse`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_SaveCourse`(
    IN p_Id BIGINT UNSIGNED,
    IN p_DepartmentId BIGINT UNSIGNED,
    IN p_Name VARCHAR(150),
    IN p_Code VARCHAR(30),
    IN p_DegreeLevel VARCHAR(20),
    IN p_DurationYears TINYINT UNSIGNED,
    IN p_IsActive TINYINT(1),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_TargetId BIGINT UNSIGNED;
    DECLARE v_CleanName VARCHAR(150);
    DECLARE v_CleanCode VARCHAR(30);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_CleanName = TRIM(p_Name);
    SET v_CleanCode = UPPER(TRIM(p_Code));

    IF NOT EXISTS (SELECT 1 FROM `departments` WHERE `Id` = p_DepartmentId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_DEPARTMENT: Department does not exist.';
    END IF;

    IF p_DegreeLevel NOT IN ('Diploma', 'UG', 'PG', 'PhD') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_DEGREE: DegreeLevel must be Diploma, UG, PG, or PhD.';
    END IF;

    IF EXISTS (
        SELECT 1 FROM `courses`
        WHERE (`Code` = v_CleanCode OR (`DepartmentId` = p_DepartmentId AND `Name` = v_CleanName))
          AND (p_Id IS NULL OR `Id` <> p_Id)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_ENTRY: Course code or name already exists in this department.';
    END IF;

    START TRANSACTION;

    IF p_Id IS NULL OR p_Id = 0 THEN
        INSERT INTO `courses` (`DepartmentId`, `Name`, `Code`, `DegreeLevel`, `DurationYears`, `IsActive`)
        VALUES (p_DepartmentId, v_CleanName, v_CleanCode, p_DegreeLevel, p_DurationYears, COALESCE(p_IsActive, 1));
        SET v_TargetId = LAST_INSERT_ID();
    ELSE
        IF NOT EXISTS (SELECT 1 FROM `courses` WHERE `Id` = p_Id) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Course not found.';
        END IF;

        UPDATE `courses`
        SET `DepartmentId` = p_DepartmentId, `Name` = v_CleanName, `Code` = v_CleanCode, `DegreeLevel` = p_DegreeLevel, `DurationYears` = p_DurationYears, `IsActive` = COALESCE(p_IsActive, 1)
        WHERE `Id` = p_Id;
        SET v_TargetId = p_Id;
    END IF;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_ActorUserId, IF(p_Id IS NULL OR p_Id = 0, 'CREATE_COURSE', 'UPDATE_COURSE'), 'Courses', CAST(v_TargetId AS CHAR), CONCAT(v_CleanCode, ' - ', v_CleanName), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Admin_Courses` WHERE `Id` = v_TargetId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetSkills`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetSkills`()
BEGIN
    SELECT * FROM `vw_Admin_Skills` ORDER BY `Category`, `Name`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_SaveSkill`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_SaveSkill`(
    IN p_Id BIGINT UNSIGNED,
    IN p_Name VARCHAR(100),
    IN p_Category VARCHAR(20),
    IN p_IsActive TINYINT(1),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_TargetId BIGINT UNSIGNED;
    DECLARE v_CleanName VARCHAR(100);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_CleanName = TRIM(p_Name);

    IF p_Category NOT IN ('Technical', 'Soft') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CATEGORY: Skill category must be Technical or Soft.';
    END IF;

    IF EXISTS (
        SELECT 1 FROM `skills`
        WHERE LOWER(`Name`) = LOWER(v_CleanName)
          AND (p_Id IS NULL OR `Id` <> p_Id)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_ENTRY: Skill name already exists.';
    END IF;

    START TRANSACTION;

    IF p_Id IS NULL OR p_Id = 0 THEN
        INSERT INTO `skills` (`Name`, `Category`, `IsActive`)
        VALUES (v_CleanName, p_Category, COALESCE(p_IsActive, 1));
        SET v_TargetId = LAST_INSERT_ID();
    ELSE
        IF NOT EXISTS (SELECT 1 FROM `skills` WHERE `Id` = p_Id) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Skill not found.';
        END IF;

        UPDATE `skills`
        SET `Name` = v_CleanName, `Category` = p_Category, `IsActive` = COALESCE(p_IsActive, 1)
        WHERE `Id` = p_Id;
        SET v_TargetId = p_Id;
    END IF;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_ActorUserId, IF(p_Id IS NULL OR p_Id = 0, 'CREATE_SKILL', 'UPDATE_SKILL'), 'Skills', CAST(v_TargetId AS CHAR), CONCAT(p_Category, ': ', v_CleanName), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Admin_Skills` WHERE `Id` = v_TargetId LIMIT 1;
END$$
DELIMITER ;
