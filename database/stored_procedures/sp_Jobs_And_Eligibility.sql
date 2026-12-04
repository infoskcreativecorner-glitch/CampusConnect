-- ============================================================================
-- Stored Procedures: Jobs, Moderation & Smart Eligibility Context
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Recruiter_SaveJob`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_SaveJob`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_JobId BIGINT UNSIGNED,
    IN p_Title VARCHAR(200),
    IN p_Description TEXT,
    IN p_JobType VARCHAR(30),
    IN p_WorkMode VARCHAR(30),
    IN p_Location VARCHAR(200),
    IN p_SalaryMin DECIMAL(12,2),
    IN p_SalaryMax DECIMAL(12,2),
    IN p_Currency VARCHAR(10),
    IN p_OpeningsCount INT UNSIGNED,
    IN p_ApplicationDeadlineUtc DATETIME(6),
    IN p_SaveAsDraft TINYINT(1),
    IN p_MinCGPA DECIMAL(4,2),
    IN p_IsCgpaMandatory TINYINT(1),
    IN p_MaxActiveArrears SMALLINT UNSIGNED,
    IN p_IsArrearsMandatory TINYINT(1),
    IN p_TargetGraduationYear SMALLINT UNSIGNED,
    IN p_IsGraduationYearMandatory TINYINT(1),
    IN p_MinExperienceMonths SMALLINT UNSIGNED,
    IN p_IsExperienceMandatory TINYINT(1),
    IN p_EnforceStrictEligibility TINYINT(1),
    IN p_ProgramRulesJson JSON,
    IN p_SkillRulesJson JSON,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_RecruiterId BIGINT UNSIGNED;
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_CompanyVerification VARCHAR(30);
    DECLARE v_RequireModeration VARCHAR(20);
    DECLARE v_NextStatus VARCHAR(30);
    DECLARE v_TargetJobId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT r.`Id`, r.`CompanyId`, CAST(c.`VerificationStatus` AS CHAR)
    INTO v_RecruiterId, v_CompanyId, v_CompanyVerification
    FROM `recruiters` r
    INNER JOIN `companies` c ON c.`Id` = r.`CompanyId`
    WHERE r.`UserId` = p_UserId
    LIMIT 1;

    IF v_RecruiterId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Recruiter profile not found.';
    END IF;

    IF p_SaveAsDraft = 0 AND v_CompanyVerification <> 'Verified' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'COMPANY_NOT_VERIFIED: Your company must be verified by Admin before publishing jobs.';
    END IF;

    SELECT `SettingValue` INTO v_RequireModeration
    FROM `systemsettings`
    WHERE `SettingKey` = 'RequireAdminJobApproval'
    LIMIT 1;

    IF p_SaveAsDraft = 1 THEN
        SET v_NextStatus = 'Draft';
    ELSEIF LOWER(COALESCE(v_RequireModeration, 'true')) = 'false' THEN
        SET v_NextStatus = 'Active';
    ELSE
        SET v_NextStatus = 'PendingApproval';
    END IF;

    START TRANSACTION;

    IF p_JobId IS NULL OR p_JobId = 0 THEN
        INSERT INTO `jobs` (
            `CompanyId`, `PostedByRecruiterId`, `Title`, `Description`, `JobType`, `WorkMode`,
            `Location`, `SalaryMin`, `SalaryMax`, `Currency`, `OpeningsCount`,
            `ApplicationDeadlineUtc`, `Status`
        )
        VALUES (
            v_CompanyId, v_RecruiterId, TRIM(p_Title), TRIM(p_Description), p_JobType, p_WorkMode,
            TRIM(p_Location), p_SalaryMin, p_SalaryMax, COALESCE(NULLIF(TRIM(p_Currency), ''), 'INR'),
            COALESCE(p_OpeningsCount, 1), p_ApplicationDeadlineUtc, v_NextStatus
        );
        SET v_TargetJobId = LAST_INSERT_ID();
    ELSE
        IF NOT EXISTS (SELECT 1 FROM `jobs` WHERE `Id` = p_JobId AND `CompanyId` = v_CompanyId) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Job posting not found for your company.';
        END IF;

        UPDATE `jobs`
        SET
            `Title` = TRIM(p_Title),
            `Description` = TRIM(p_Description),
            `JobType` = p_JobType,
            `WorkMode` = p_WorkMode,
            `Location` = TRIM(p_Location),
            `SalaryMin` = p_SalaryMin,
            `SalaryMax` = p_SalaryMax,
            `Currency` = COALESCE(NULLIF(TRIM(p_Currency), ''), 'INR'),
            `OpeningsCount` = COALESCE(p_OpeningsCount, 1),
            `ApplicationDeadlineUtc` = p_ApplicationDeadlineUtc,
            `Status` = v_NextStatus
        WHERE `Id` = p_JobId AND `CompanyId` = v_CompanyId;
        SET v_TargetJobId = p_JobId;
    END IF;

    INSERT INTO `jobeligibility` (
        `JobId`, `MinCGPA`, `IsCgpaMandatory`, `MaxActiveArrears`, `IsArrearsMandatory`,
        `TargetGraduationYear`, `IsGraduationYearMandatory`, `MinExperienceMonths`,
        `IsExperienceMandatory`, `EnforceStrictEligibility`
    )
    VALUES (
        v_TargetJobId, p_MinCGPA, COALESCE(p_IsCgpaMandatory, 1), p_MaxActiveArrears, COALESCE(p_IsArrearsMandatory, 1),
        p_TargetGraduationYear, COALESCE(p_IsGraduationYearMandatory, 1), COALESCE(p_MinExperienceMonths, 0),
        COALESCE(p_IsExperienceMandatory, 0), COALESCE(p_EnforceStrictEligibility, 1)
    )
    ON DUPLICATE KEY UPDATE
        `MinCGPA` = VALUES(`MinCGPA`),
        `IsCgpaMandatory` = VALUES(`IsCgpaMandatory`),
        `MaxActiveArrears` = VALUES(`MaxActiveArrears`),
        `IsArrearsMandatory` = VALUES(`IsArrearsMandatory`),
        `TargetGraduationYear` = VALUES(`TargetGraduationYear`),
        `IsGraduationYearMandatory` = VALUES(`IsGraduationYearMandatory`),
        `MinExperienceMonths` = VALUES(`MinExperienceMonths`),
        `IsExperienceMandatory` = VALUES(`IsExperienceMandatory`),
        `EnforceStrictEligibility` = VALUES(`EnforceStrictEligibility`);

    DELETE FROM `jobeligibleprograms` WHERE `JobId` = v_TargetJobId;
    IF p_ProgramRulesJson IS NOT NULL AND JSON_LENGTH(p_ProgramRulesJson) > 0 THEN
        INSERT INTO `jobeligibleprograms` (`JobId`, `DepartmentId`, `CourseId`, `IsMandatory`)
        SELECT
            v_TargetJobId,
            jt.`departmentId`,
            jt.`courseId`,
            COALESCE(jt.`isMandatory`, 1)
        FROM JSON_TABLE(
            p_ProgramRulesJson,
            '$[*]' COLUMNS (
                `departmentId` BIGINT UNSIGNED PATH '$.departmentId',
                `courseId` BIGINT UNSIGNED PATH '$.courseId',
                `isMandatory` TINYINT(1) PATH '$.isMandatory'
            )
        ) AS jt
        WHERE jt.`departmentId` IS NOT NULL OR jt.`courseId` IS NOT NULL;
    END IF;

    DELETE FROM `jobrequiredskills` WHERE `JobId` = v_TargetJobId;
    IF p_SkillRulesJson IS NOT NULL AND JSON_LENGTH(p_SkillRulesJson) > 0 THEN
        INSERT INTO `jobrequiredskills` (`JobId`, `SkillId`, `IsMandatory`)
        SELECT
            v_TargetJobId,
            jt.`skillId`,
            COALESCE(jt.`isMandatory`, 1)
        FROM JSON_TABLE(
            p_SkillRulesJson,
            '$[*]' COLUMNS (
                `skillId` BIGINT UNSIGNED PATH '$.skillId',
                `isMandatory` TINYINT(1) PATH '$.isMandatory'
            )
        ) AS jt
        WHERE jt.`skillId` IS NOT NULL;
    END IF;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, IF(p_JobId IS NULL OR p_JobId = 0, 'CREATE_JOB', 'UPDATE_JOB'), 'Jobs', CAST(v_TargetJobId AS CHAR), CONCAT('Job "', TRIM(p_Title), '" saved as ', v_NextStatus), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Jobs_Catalog` WHERE `JobId` = v_TargetJobId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_GetJobs`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_GetJobs`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_Status VARCHAR(30),
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;

    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_CompanyId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Recruiter profile not found.';
    END IF;

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;

    SELECT COUNT(*) AS `TotalCount`
    FROM `vw_Jobs_Catalog`
    WHERE `CompanyId` = v_CompanyId
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `Status` = TRIM(p_Status));

    SELECT *
    FROM `vw_Jobs_Catalog`
    WHERE `CompanyId` = v_CompanyId
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `Status` = TRIM(p_Status))
    ORDER BY `CreatedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_CloseJob`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_CloseJob`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_JobId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;
    IF NOT EXISTS (SELECT 1 FROM `jobs` WHERE `Id` = p_JobId AND `CompanyId` = v_CompanyId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Job posting not found for your company.';
    END IF;

    START TRANSACTION;
    UPDATE `jobs` SET `Status` = 'Closed' WHERE `Id` = p_JobId;
    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'CLOSE_JOB', 'Jobs', CAST(p_JobId AS CHAR), 'Recruiter closed job posting', p_IpAddress);
    COMMIT;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetJobs`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetJobs`(
    IN p_Search VARCHAR(150),
    IN p_Status VARCHAR(30),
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
    FROM `vw_Jobs_Catalog`
    WHERE (v_SearchTerm IS NULL OR `Title` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm OR `Location` LIKE v_SearchTerm)
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `Status` = TRIM(p_Status));

    SELECT *
    FROM `vw_Jobs_Catalog`
    WHERE (v_SearchTerm IS NULL OR `Title` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm OR `Location` LIKE v_SearchTerm)
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `Status` = TRIM(p_Status))
    ORDER BY FIELD(`Status`, 'PendingApproval', 'Active', 'Draft', 'Closed', 'Rejected'), `CreatedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_ModerateJob`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_ModerateJob`(
    IN p_JobId BIGINT UNSIGNED,
    IN p_Decision VARCHAR(30),
    IN p_Notes VARCHAR(500),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_RecruiterUserId BIGINT UNSIGNED;
    DECLARE v_Title VARCHAR(200);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_Decision NOT IN ('Active', 'Rejected', 'Closed') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STATUS: Moderation decision must be Active, Rejected, or Closed.';
    END IF;

    SELECT r.`UserId`, j.`Title`
    INTO v_RecruiterUserId, v_Title
    FROM `jobs` j
    INNER JOIN `recruiters` r ON r.`Id` = j.`PostedByRecruiterId`
    WHERE j.`Id` = p_JobId
    LIMIT 1;

    IF v_Title IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Job posting not found.';
    END IF;

    START TRANSACTION;

    UPDATE `jobs`
    SET
        `Status` = p_Decision,
        `ModerationNotes` = NULLIF(TRIM(p_Notes), ''),
        `ModeratedByUserId` = p_ActorUserId,
        `ModeratedAtUtc` = UTC_TIMESTAMP(6)
    WHERE `Id` = p_JobId;

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    VALUES (
        v_RecruiterUserId,
        CONCAT('Job Posting ', p_Decision),
        CONCAT('Your job posting "', v_Title, '" status is now ', p_Decision, '.'),
        'Approval',
        'Jobs',
        p_JobId
    );

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_ActorUserId, CONCAT('JOB_', UPPER(p_Decision)), 'Jobs', CAST(p_JobId AS CHAR), COALESCE(NULLIF(TRIM(p_Notes), ''), v_Title), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Jobs_Catalog` WHERE `JobId` = p_JobId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_BrowseJobs`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_BrowseJobs`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_Search VARCHAR(150),
    IN p_JobType VARCHAR(30),
    IN p_WorkMode VARCHAR(30),
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;
    DECLARE v_SearchTerm VARCHAR(160);

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;
    SET v_SearchTerm = CASE WHEN p_Search IS NULL OR TRIM(p_Search) = '' THEN NULL ELSE CONCAT('%', TRIM(p_Search), '%') END;

    SELECT COUNT(DISTINCT vc.`JobId`) AS `TotalCount`
    FROM `vw_Jobs_Catalog` vc
    LEFT JOIN `vw_Job_RequiredSkills` jrs ON jrs.`JobId` = vc.`JobId`
    WHERE vc.`Status` = 'Active'
      AND vc.`ApplicationDeadlineUtc` > UTC_TIMESTAMP(6)
      AND (p_JobType IS NULL OR TRIM(p_JobType) = '' OR vc.`JobType` = TRIM(p_JobType))
      AND (p_WorkMode IS NULL OR TRIM(p_WorkMode) = '' OR vc.`WorkMode` = TRIM(p_WorkMode))
      AND (v_SearchTerm IS NULL OR vc.`Title` LIKE v_SearchTerm OR vc.`CompanyName` LIKE v_SearchTerm OR vc.`Location` LIKE v_SearchTerm OR COALESCE(jrs.`SkillName`, '') LIKE v_SearchTerm);

    SELECT
        vc.*,
        EXISTS (SELECT 1 FROM `jobapplications` ja WHERE ja.`JobId` = vc.`JobId` AND ja.`StudentId` = v_StudentId) AS `HasApplied`,
        (SELECT COUNT(*) FROM `jobrequiredskills` rs
         INNER JOIN `studentskills` ss ON ss.`SkillId` = rs.`SkillId`
         WHERE rs.`JobId` = vc.`JobId` AND ss.`StudentId` = v_StudentId) AS `MatchedSkillCount`,
        (SELECT COUNT(*) FROM `jobrequiredskills` rs WHERE rs.`JobId` = vc.`JobId`) AS `TotalRequiredSkills`
    FROM `vw_Jobs_Catalog` vc
    LEFT JOIN `vw_Job_RequiredSkills` jrs ON jrs.`JobId` = vc.`JobId`
    WHERE vc.`Status` = 'Active'
      AND vc.`ApplicationDeadlineUtc` > UTC_TIMESTAMP(6)
      AND (p_JobType IS NULL OR TRIM(p_JobType) = '' OR vc.`JobType` = TRIM(p_JobType))
      AND (p_WorkMode IS NULL OR TRIM(p_WorkMode) = '' OR vc.`WorkMode` = TRIM(p_WorkMode))
      AND (v_SearchTerm IS NULL OR vc.`Title` LIKE v_SearchTerm OR vc.`CompanyName` LIKE v_SearchTerm OR vc.`Location` LIKE v_SearchTerm OR COALESCE(jrs.`SkillName`, '') LIKE v_SearchTerm)
    GROUP BY vc.`JobId`
    ORDER BY `MatchedSkillCount` DESC, vc.`CreatedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Jobs_GetDetail`;
DELIMITER $$
CREATE PROCEDURE `sp_Jobs_GetDetail`(
    IN p_JobId BIGINT UNSIGNED,
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;

    IF p_UserId IS NOT NULL THEN
        SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    END IF;

    SELECT
        vc.*,
        IF(v_StudentId IS NULL, 0, EXISTS (SELECT 1 FROM `jobapplications` ja WHERE ja.`JobId` = vc.`JobId` AND ja.`StudentId` = v_StudentId)) AS `HasApplied`
    FROM `vw_Jobs_Catalog` vc
    WHERE vc.`JobId` = p_JobId
    LIMIT 1;

    SELECT * FROM `vw_Job_EligiblePrograms` WHERE `JobId` = p_JobId;
    SELECT * FROM `vw_Job_RequiredSkills` WHERE `JobId` = p_JobId;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Eligibility_GetContext`;
DELIMITER $$
CREATE PROCEDURE `sp_Eligibility_GetContext`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_JobId BIGINT UNSIGNED
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_RequireVerified VARCHAR(20);
    DECLARE v_AllowMultiple VARCHAR(20);

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    SELECT `SettingValue` INTO v_RequireVerified FROM `systemsettings` WHERE `SettingKey` = 'RequireVerifiedAcademicsForApply' LIMIT 1;
    SELECT `SettingValue` INTO v_AllowMultiple FROM `systemsettings` WHERE `SettingKey` = 'AllowMultipleOffers' LIMIT 1;

    -- Set 1: Student profile + current academic record + policy flags
    SELECT
        s.`Id` AS `StudentId`,
        s.`DepartmentId`,
        d.`Name` AS `DepartmentName`,
        s.`CourseId`,
        cr.`Name` AS `CourseName`,
        s.`GraduationYear`,
        s.`ExperienceMonths`,
        CAST(s.`PlacementStatus` AS CHAR) AS `PlacementStatus`,
        ar.`Id` AS `AcademicRecordId`,
        CAST(ar.`QualificationLevel` AS CHAR) AS `QualificationLevel`,
        ar.`CGPA`,
        ar.`ActiveArrears`,
        COALESCE(ar.`IsVerified`, 0) AS `AcademicsVerified`,
        COALESCE(v_RequireVerified, 'false') AS `RequireVerifiedAcademics`,
        COALESCE(v_AllowMultiple, 'false') AS `AllowMultipleOffers`
    FROM `students` s
    INNER JOIN `departments` d ON d.`Id` = s.`DepartmentId`
    INNER JOIN `courses` cr ON cr.`Id` = s.`CourseId`
    LEFT JOIN `academicrecords` ar ON ar.`StudentId` = s.`Id` AND ar.`IsCurrent` = 1
    WHERE s.`Id` = v_StudentId
    LIMIT 1;

    -- Set 2: Student skills
    SELECT `SkillId`, `SkillName` FROM `vw_Student_Skills` WHERE `StudentId` = v_StudentId;

    -- Set 3: Job & scalar eligibility
    SELECT * FROM `vw_Jobs_Catalog` WHERE `JobId` = p_JobId LIMIT 1;

    -- Set 4: Eligible programs
    SELECT * FROM `vw_Job_EligiblePrograms` WHERE `JobId` = p_JobId;

    -- Set 5: Required skills
    SELECT * FROM `vw_Job_RequiredSkills` WHERE `JobId` = p_JobId;
END$$
DELIMITER ;
