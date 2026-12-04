-- ============================================================================
-- Stored Procedures: Applications, Status History, Interviews & Placements
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Applications_Create`;
DELIMITER $$
CREATE PROCEDURE `sp_Applications_Create`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_JobId BIGINT UNSIGNED,
    IN p_ResumeId BIGINT UNSIGNED,
    IN p_IsEligible TINYINT(1),
    IN p_CoverNote TEXT,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_PlacementStatus VARCHAR(30);
    DECLARE v_AllowMultiple VARCHAR(20);
    DECLARE v_JobStatus VARCHAR(30);
    DECLARE v_Deadline DATETIME(6);
    DECLARE v_JobTitle VARCHAR(200);
    DECLARE v_RecruiterUserId BIGINT UNSIGNED;
    DECLARE v_AppId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id`, CAST(`PlacementStatus` AS CHAR) INTO v_StudentId, v_PlacementStatus
    FROM `students` WHERE `UserId` = p_UserId LIMIT 1;

    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    SELECT `SettingValue` INTO v_AllowMultiple FROM `systemsettings` WHERE `SettingKey` = 'AllowMultipleOffers' LIMIT 1;
    IF v_PlacementStatus = 'Placed' AND LOWER(COALESCE(v_AllowMultiple, 'false')) = 'false' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ALREADY_PLACED: Placed students cannot apply to additional jobs under campus policy.';
    END IF;

    SELECT CAST(j.`Status` AS CHAR), j.`ApplicationDeadlineUtc`, j.`Title`, r.`UserId`
    INTO v_JobStatus, v_Deadline, v_JobTitle, v_RecruiterUserId
    FROM `jobs` j
    INNER JOIN `recruiters` r ON r.`Id` = j.`PostedByRecruiterId`
    WHERE j.`Id` = p_JobId
    LIMIT 1;

    IF v_JobStatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Job posting not found.';
    END IF;

    IF v_JobStatus <> 'Active' OR v_Deadline <= UTC_TIMESTAMP(6) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'JOB_CLOSED: This job is no longer accepting applications.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM `resumes` WHERE `Id` = p_ResumeId AND `StudentId` = v_StudentId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RESUME: Selected resume does not belong to your account.';
    END IF;

    IF EXISTS (SELECT 1 FROM `jobapplications` WHERE `JobId` = p_JobId AND `StudentId` = v_StudentId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_ENTRY: You have already applied to this job.';
    END IF;

    START TRANSACTION;

    INSERT INTO `jobapplications` (`JobId`, `StudentId`, `ResumeId`, `CurrentStatus`, `IsEligibleAtApply`, `CoverNote`)
    VALUES (p_JobId, v_StudentId, p_ResumeId, 'Applied', p_IsEligible, NULLIF(TRIM(p_CoverNote), ''));

    SET v_AppId = LAST_INSERT_ID();

    INSERT INTO `applicationstatushistory` (`ApplicationId`, `FromStatus`, `ToStatus`, `ChangedByUserId`, `Remarks`)
    VALUES (v_AppId, NULL, 'Applied', p_UserId, 'Student submitted job application');

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    VALUES (v_RecruiterUserId, 'New Job Application', CONCAT('A candidate applied for "', v_JobTitle, '".'), 'Application', 'JobApplications', v_AppId);

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'APPLY_JOB', 'JobApplications', CAST(v_AppId AS CHAR), CONCAT('Applied to JobId=', p_JobId), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Applications_Details` WHERE `ApplicationId` = v_AppId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_GetApplications`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetApplications`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_Status VARCHAR(30),
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;

    SELECT COUNT(*) AS `TotalCount`
    FROM `vw_Applications_Details`
    WHERE `StudentUserId` = p_UserId
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `CurrentStatus` = TRIM(p_Status));

    SELECT *
    FROM `vw_Applications_Details`
    WHERE `StudentUserId` = p_UserId
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `CurrentStatus` = TRIM(p_Status))
    ORDER BY `AppliedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Applications_GetDetail`;
DELIMITER $$
CREATE PROCEDURE `sp_Applications_GetDetail`(
    IN p_ApplicationId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Applications_Details` WHERE `ApplicationId` = p_ApplicationId LIMIT 1;

    SELECT
        ash.`Id`,
        ash.`ApplicationId`,
        CAST(ash.`FromStatus` AS CHAR) AS `FromStatus`,
        CAST(ash.`ToStatus` AS CHAR) AS `ToStatus`,
        u.`FullName` AS `ChangedByName`,
        ash.`Remarks`,
        ash.`ChangedAtUtc`
    FROM `applicationstatushistory` ash
    INNER JOIN `users` u ON u.`Id` = ash.`ChangedByUserId`
    WHERE ash.`ApplicationId` = p_ApplicationId
    ORDER BY ash.`ChangedAtUtc` ASC;

    SELECT * FROM `vw_Interviews_Details` WHERE `ApplicationId` = p_ApplicationId ORDER BY `RoundNumber` ASC;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_GetApplications`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_GetApplications`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_JobId BIGINT UNSIGNED,
    IN p_Status VARCHAR(30),
    IN p_Search VARCHAR(150),
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;
    DECLARE v_SearchTerm VARCHAR(160);

    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_CompanyId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Recruiter profile not found.';
    END IF;

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;
    SET v_SearchTerm = CASE WHEN p_Search IS NULL OR TRIM(p_Search) = '' THEN NULL ELSE CONCAT('%', TRIM(p_Search), '%') END;

    SELECT COUNT(*) AS `TotalCount`
    FROM `vw_Applications_Details`
    WHERE `CompanyId` = v_CompanyId
      AND (p_JobId IS NULL OR `JobId` = p_JobId)
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `CurrentStatus` = TRIM(p_Status))
      AND (v_SearchTerm IS NULL OR `StudentName` LIKE v_SearchTerm OR `StudentEmail` LIKE v_SearchTerm OR `JobTitle` LIKE v_SearchTerm);

    SELECT *
    FROM `vw_Applications_Details`
    WHERE `CompanyId` = v_CompanyId
      AND (p_JobId IS NULL OR `JobId` = p_JobId)
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `CurrentStatus` = TRIM(p_Status))
      AND (v_SearchTerm IS NULL OR `StudentName` LIKE v_SearchTerm OR `StudentEmail` LIKE v_SearchTerm OR `JobTitle` LIKE v_SearchTerm)
    ORDER BY `AppliedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_UpdateApplicationStatus`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_UpdateApplicationStatus`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_ApplicationId BIGINT UNSIGNED,
    IN p_NewStatus VARCHAR(30),
    IN p_Remarks VARCHAR(500),
    IN p_RejectionReason VARCHAR(500),
    IN p_PackageOffered DECIMAL(12,2),
    IN p_OfferDate DATE,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_AppCompanyId BIGINT UNSIGNED;
    DECLARE v_CurrentStatus VARCHAR(30);
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_StudentUserId BIGINT UNSIGNED;
    DECLARE v_JobId BIGINT UNSIGNED;
    DECLARE v_JobTitle VARCHAR(200);
    DECLARE v_Currency VARCHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;

    SELECT j.`CompanyId`, CAST(ja.`CurrentStatus` AS CHAR), ja.`StudentId`, s.`UserId`, ja.`JobId`, j.`Title`, j.`Currency`
    INTO v_AppCompanyId, v_CurrentStatus, v_StudentId, v_StudentUserId, v_JobId, v_JobTitle, v_Currency
    FROM `jobapplications` ja
    INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
    INNER JOIN `students` s ON s.`Id` = ja.`StudentId`
    WHERE ja.`Id` = p_ApplicationId
    LIMIT 1;

    IF v_AppCompanyId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Application not found.';
    END IF;

    IF v_AppCompanyId <> v_CompanyId THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FORBIDDEN: You cannot modify another company''s application.';
    END IF;

    IF p_NewStatus NOT IN ('UnderReview', 'Shortlisted', 'InterviewScheduled', 'Selected', 'Rejected') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STATUS: Invalid target application status.';
    END IF;

    IF v_CurrentStatus IN ('Selected', 'Rejected') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TRANSITION: Finalized applications cannot change status.';
    END IF;

    IF p_NewStatus = 'Rejected' AND (p_RejectionReason IS NULL OR TRIM(p_RejectionReason) = '') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REJECTION_REASON_REQUIRED: A rejection reason is required.';
    END IF;

    START TRANSACTION;

    UPDATE `jobapplications`
    SET
        `CurrentStatus` = p_NewStatus,
        `RejectionReason` = IF(p_NewStatus = 'Rejected', TRIM(p_RejectionReason), `RejectionReason`)
    WHERE `Id` = p_ApplicationId;

    INSERT INTO `applicationstatushistory` (`ApplicationId`, `FromStatus`, `ToStatus`, `ChangedByUserId`, `Remarks`)
    VALUES (
        p_ApplicationId,
        v_CurrentStatus,
        p_NewStatus,
        p_UserId,
        COALESCE(NULLIF(TRIM(p_Remarks), ''), IF(p_NewStatus = 'Rejected', TRIM(p_RejectionReason), CONCAT('Updated to ', p_NewStatus)))
    );

    IF p_NewStatus = 'Selected' THEN
        INSERT INTO `placements` (`ApplicationId`, `StudentId`, `CompanyId`, `JobId`, `PackageOffered`, `Currency`, `OfferDate`, `OfferStatus`, `RecordedByUserId`)
        VALUES (p_ApplicationId, v_StudentId, v_CompanyId, v_JobId, p_PackageOffered, v_Currency, COALESCE(p_OfferDate, UTC_DATE()), 'Offered', p_UserId)
        ON DUPLICATE KEY UPDATE
            `PackageOffered` = VALUES(`PackageOffered`),
            `OfferDate` = VALUES(`OfferDate`);

        UPDATE `students` SET `PlacementStatus` = 'Placed' WHERE `Id` = v_StudentId;
    END IF;

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    VALUES (
        v_StudentUserId,
        CONCAT('Application Status: ', p_NewStatus),
        CONCAT('Your application for "', v_JobTitle, '" is now ', p_NewStatus, '.'),
        IF(p_NewStatus = 'Selected', 'Placement', 'Application'),
        'JobApplications',
        p_ApplicationId
    );

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, CONCAT('APPLICATION_', UPPER(p_NewStatus)), 'JobApplications', CAST(p_ApplicationId AS CHAR), CONCAT(v_CurrentStatus, ' -> ', p_NewStatus), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Applications_Details` WHERE `ApplicationId` = p_ApplicationId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_GetResumeForApplication`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_GetResumeForApplication`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_ResumeId BIGINT UNSIGNED
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;
    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;

    SELECT r.`Id`, s.`UserId` AS `OwnerUserId`, r.`OriginalFileName`, r.`StoragePath`, r.`ContentType`
    FROM `resumes` r
    INNER JOIN `students` s ON s.`Id` = r.`StudentId`
    INNER JOIN `jobapplications` ja ON ja.`ResumeId` = r.`Id`
    INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
    WHERE r.`Id` = p_ResumeId AND j.`CompanyId` = v_CompanyId
    LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Interviews_Schedule`;
DELIMITER $$
CREATE PROCEDURE `sp_Interviews_Schedule`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_ApplicationId BIGINT UNSIGNED,
    IN p_RoundName VARCHAR(100),
    IN p_ScheduledAtUtc DATETIME(6),
    IN p_DurationMinutes SMALLINT UNSIGNED,
    IN p_Mode VARCHAR(20),
    IN p_MeetingLinkOrVenue VARCHAR(500),
    IN p_Instructions TEXT,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_AppCompanyId BIGINT UNSIGNED;
    DECLARE v_CurrentStatus VARCHAR(30);
    DECLARE v_StudentUserId BIGINT UNSIGNED;
    DECLARE v_JobTitle VARCHAR(200);
    DECLARE v_NextRound TINYINT UNSIGNED;
    DECLARE v_InterviewId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;

    SELECT j.`CompanyId`, CAST(ja.`CurrentStatus` AS CHAR), s.`UserId`, j.`Title`
    INTO v_AppCompanyId, v_CurrentStatus, v_StudentUserId, v_JobTitle
    FROM `jobapplications` ja
    INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
    INNER JOIN `students` s ON s.`Id` = ja.`StudentId`
    WHERE ja.`Id` = p_ApplicationId
    LIMIT 1;

    IF v_AppCompanyId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Application not found.';
    END IF;

    IF v_AppCompanyId <> v_CompanyId THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FORBIDDEN: You cannot schedule interviews for another company''s application.';
    END IF;

    IF v_CurrentStatus IN ('Selected', 'Rejected') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TRANSITION: Cannot schedule interview for finalized application.';
    END IF;

    SELECT COALESCE(MAX(`RoundNumber`), 0) + 1 INTO v_NextRound
    FROM `interviews` WHERE `ApplicationId` = p_ApplicationId;

    START TRANSACTION;

    INSERT INTO `interviews` (
        `ApplicationId`, `RoundNumber`, `RoundName`, `ScheduledAtUtc`, `DurationMinutes`,
        `Mode`, `MeetingLinkOrVenue`, `Instructions`, `Status`, `Result`, `ScheduledByUserId`
    )
    VALUES (
        p_ApplicationId, v_NextRound, TRIM(p_RoundName), p_ScheduledAtUtc, COALESCE(p_DurationMinutes, 45),
        p_Mode, TRIM(p_MeetingLinkOrVenue), NULLIF(TRIM(p_Instructions), ''), 'Scheduled', 'Pending', p_UserId
    );

    SET v_InterviewId = LAST_INSERT_ID();

    IF v_CurrentStatus <> 'InterviewScheduled' THEN
        UPDATE `jobapplications` SET `CurrentStatus` = 'InterviewScheduled' WHERE `Id` = p_ApplicationId;
        INSERT INTO `applicationstatushistory` (`ApplicationId`, `FromStatus`, `ToStatus`, `ChangedByUserId`, `Remarks`)
        VALUES (p_ApplicationId, v_CurrentStatus, 'InterviewScheduled', p_UserId, CONCAT('Scheduled Round ', v_NextRound, ': ', TRIM(p_RoundName)));
    END IF;

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    VALUES (
        v_StudentUserId,
        CONCAT('Interview Scheduled – Round ', v_NextRound),
        CONCAT(TRIM(p_RoundName), ' for "', v_JobTitle, '" has been scheduled.'),
        'Interview',
        'Interviews',
        v_InterviewId
    );

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'SCHEDULE_INTERVIEW', 'Interviews', CAST(v_InterviewId AS CHAR), CONCAT('AppId=', p_ApplicationId, ', Round=', v_NextRound), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Interviews_Details` WHERE `InterviewId` = v_InterviewId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Interviews_Update`;
DELIMITER $$
CREATE PROCEDURE `sp_Interviews_Update`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_InterviewId BIGINT UNSIGNED,
    IN p_ScheduledAtUtc DATETIME(6),
    IN p_DurationMinutes SMALLINT UNSIGNED,
    IN p_Mode VARCHAR(20),
    IN p_MeetingLinkOrVenue VARCHAR(500),
    IN p_Instructions TEXT,
    IN p_Status VARCHAR(30),
    IN p_Feedback TEXT,
    IN p_Result VARCHAR(20),
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;
    DECLARE v_InterviewCompanyId BIGINT UNSIGNED;
    DECLARE v_StudentUserId BIGINT UNSIGNED;
    DECLARE v_JobTitle VARCHAR(200);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;

    SELECT j.`CompanyId`, s.`UserId`, j.`Title`
    INTO v_InterviewCompanyId, v_StudentUserId, v_JobTitle
    FROM `interviews` i
    INNER JOIN `jobapplications` ja ON ja.`Id` = i.`ApplicationId`
    INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
    INNER JOIN `students` s ON s.`Id` = ja.`StudentId`
    WHERE i.`Id` = p_InterviewId
    LIMIT 1;

    IF v_InterviewCompanyId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Interview not found.';
    END IF;

    IF v_InterviewCompanyId <> v_CompanyId THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FORBIDDEN: You cannot modify another company''s interview.';
    END IF;

    START TRANSACTION;

    UPDATE `interviews`
    SET
        `ScheduledAtUtc` = COALESCE(p_ScheduledAtUtc, `ScheduledAtUtc`),
        `DurationMinutes` = COALESCE(p_DurationMinutes, `DurationMinutes`),
        `Mode` = COALESCE(NULLIF(TRIM(p_Mode), ''), `Mode`),
        `MeetingLinkOrVenue` = COALESCE(NULLIF(TRIM(p_MeetingLinkOrVenue), ''), `MeetingLinkOrVenue`),
        `Instructions` = p_Instructions,
        `Status` = COALESCE(NULLIF(TRIM(p_Status), ''), `Status`),
        `Feedback` = p_Feedback,
        `Result` = COALESCE(NULLIF(TRIM(p_Result), ''), `Result`)
    WHERE `Id` = p_InterviewId;

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    VALUES (
        v_StudentUserId,
        'Interview Updated',
        CONCAT('Your interview details/result for "', v_JobTitle, '" were updated (Status: ', COALESCE(p_Status, 'Updated'), ').'),
        'Interview',
        'Interviews',
        p_InterviewId
    );

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'UPDATE_INTERVIEW', 'Interviews', CAST(p_InterviewId AS CHAR), CONCAT('Status=', COALESCE(p_Status, ''), ', Result=', COALESCE(p_Result, '')), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Interviews_Details` WHERE `InterviewId` = p_InterviewId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_GetInterviews`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetInterviews`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Interviews_Details`
    WHERE `StudentUserId` = p_UserId
    ORDER BY `ScheduledAtUtc` ASC;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Recruiter_GetInterviews`;
DELIMITER $$
CREATE PROCEDURE `sp_Recruiter_GetInterviews`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_JobId BIGINT UNSIGNED,
    IN p_Status VARCHAR(30)
)
BEGIN
    DECLARE v_CompanyId BIGINT UNSIGNED;
    SELECT `CompanyId` INTO v_CompanyId FROM `recruiters` WHERE `UserId` = p_UserId LIMIT 1;

    SELECT * FROM `vw_Interviews_Details`
    WHERE `CompanyId` = v_CompanyId
      AND (p_JobId IS NULL OR `JobId` = p_JobId)
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `Status` = TRIM(p_Status))
    ORDER BY `ScheduledAtUtc` ASC;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetApplications`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetApplications`(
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
    FROM `vw_Applications_Details`
    WHERE (v_SearchTerm IS NULL OR `StudentName` LIKE v_SearchTerm OR `JobTitle` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm)
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `CurrentStatus` = TRIM(p_Status));

    SELECT *
    FROM `vw_Applications_Details`
    WHERE (v_SearchTerm IS NULL OR `StudentName` LIKE v_SearchTerm OR `JobTitle` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm)
      AND (p_Status IS NULL OR TRIM(p_Status) = '' OR `CurrentStatus` = TRIM(p_Status))
    ORDER BY `AppliedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetInterviews`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetInterviews`(
    IN p_Status VARCHAR(30),
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 10), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;

    SELECT COUNT(*) AS `TotalCount`
    FROM `vw_Interviews_Details`
    WHERE (p_Status IS NULL OR TRIM(p_Status) = '' OR `Status` = TRIM(p_Status));

    SELECT *
    FROM `vw_Interviews_Details`
    WHERE (p_Status IS NULL OR TRIM(p_Status) = '' OR `Status` = TRIM(p_Status))
    ORDER BY `ScheduledAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_GetPlacements`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetPlacements`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Placements_Details`
    WHERE `StudentUserId` = p_UserId
    ORDER BY `OfferDate` DESC;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetPlacements`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetPlacements`(
    IN p_Search VARCHAR(150),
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
    FROM `vw_Placements_Details`
    WHERE (v_SearchTerm IS NULL OR `StudentName` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm OR `JobTitle` LIKE v_SearchTerm);

    SELECT *
    FROM `vw_Placements_Details`
    WHERE (v_SearchTerm IS NULL OR `StudentName` LIKE v_SearchTerm OR `CompanyName` LIKE v_SearchTerm OR `JobTitle` LIKE v_SearchTerm)
    ORDER BY `OfferDate` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;
