-- ============================================================================
-- Stored Procedures: Recruiter Dashboard & Company Profile
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Recruiter_GetDashboardStats`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_GetDashboardStats`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;

    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_CompanyId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Recruiter profile not found.';
    END IF;

    SELECT
        (SELECT COUNT(*) FROM `jobs` WHERE `CompanyId` = v_CompanyId AND `Status` = 'Active') AS `ActiveJobPosts`,
        (SELECT COUNT(*) FROM `jobapplications` ja
         INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
         WHERE j.`CompanyId` = v_CompanyId) AS `TotalApplicants`,
        (SELECT COUNT(*) FROM `jobapplications` ja
         INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
         WHERE j.`CompanyId` = v_CompanyId AND ja.`CurrentStatus` = 'Shortlisted') AS `ShortlistedCandidates`,
        (SELECT COUNT(*) FROM `interviews` i
         INNER JOIN `jobapplications` ja ON ja.`Id` = i.`ApplicationId`
         INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
         WHERE j.`CompanyId` = v_CompanyId AND i.`Status` IN ('Scheduled', 'Rescheduled')) AS `InterviewsScheduled`,
        (SELECT COUNT(*) FROM `jobapplications` ja
         INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
         WHERE j.`CompanyId` = v_CompanyId AND ja.`CurrentStatus` = 'Selected') AS `SelectedCandidates`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_GetCompanyProfile`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_GetCompanyProfile`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Recruiter_CompanyProfile` WHERE `UserId` = p_UserId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_UpdateCompanyProfile`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_UpdateCompanyProfile`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_RecruiterName VARCHAR(150),
    IN p_PhoneNumber VARCHAR(25),
    IN p_Designation VARCHAR(120),
    IN p_CompanyName VARCHAR(200),
    IN p_RegistrationNumber VARCHAR(100),
    IN p_Website VARCHAR(255),
    IN p_Industry VARCHAR(120),
    IN p_Location VARCHAR(200),
    IN p_Description TEXT,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_RecruiterId BIGINT UNSIGNED;
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_CleanRegNo VARCHAR(100);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id`, `CompanyId` INTO v_RecruiterId, v_CompanyId
    FROM `recruiters`
    WHERE `UserId` = p_UserId
    LIMIT 1;

    IF v_RecruiterId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Recruiter profile not found.';
    END IF;

    SET v_CleanRegNo = NULLIF(TRIM(p_RegistrationNumber), '');

    IF v_CleanRegNo IS NOT NULL AND EXISTS (
        SELECT 1 FROM `companies` WHERE `RegistrationNumber` = v_CleanRegNo AND `Id` <> v_CompanyId
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_ENTRY: Company registration number is already in use.';
    END IF;

    START TRANSACTION;

    UPDATE `users`
    SET
        `FullName` = TRIM(p_RecruiterName),
        `PhoneNumber` = NULLIF(TRIM(p_PhoneNumber), '')
    WHERE `Id` = p_UserId;

    UPDATE `recruiters`
    SET `Designation` = TRIM(p_Designation)
    WHERE `Id` = v_RecruiterId;

    UPDATE `companies`
    SET
        `Name` = TRIM(p_CompanyName),
        `RegistrationNumber` = v_CleanRegNo,
        `Website` = NULLIF(TRIM(p_Website), ''),
        `Industry` = NULLIF(TRIM(p_Industry), ''),
        `Location` = NULLIF(TRIM(p_Location), ''),
        `Description` = NULLIF(TRIM(p_Description), '')
    WHERE `Id` = v_CompanyId;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'UPDATE_COMPANY_PROFILE', 'Companies', CAST(v_CompanyId AS CHAR), CONCAT('Updated profile for ', TRIM(p_CompanyName)), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Recruiter_CompanyProfile` WHERE `UserId` = p_UserId LIMIT 1;
END$$
DELIMITER ;
