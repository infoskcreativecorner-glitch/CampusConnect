-- ============================================================================
-- Stored Procedures: Student Dashboard, Profile, Academics, Skills & Resumes
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Student_GetDashboardStats`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetDashboardStats`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_PlacementStatus VARCHAR(30);

    SELECT `Id`, CAST(`PlacementStatus` AS CHAR)
    INTO v_StudentId, v_PlacementStatus
    FROM `students`
    WHERE `UserId` = p_UserId
    LIMIT 1;

    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    SELECT
        (SELECT COUNT(*) FROM `jobs` WHERE `Status` = 'Active' AND `ApplicationDeadlineUtc` > UTC_TIMESTAMP(6)) AS `AvailableJobs`,
        (SELECT COUNT(*) FROM `jobapplications` WHERE `StudentId` = v_StudentId) AS `TotalApplications`,
        (SELECT COUNT(*) FROM `jobapplications` WHERE `StudentId` = v_StudentId AND `CurrentStatus` = 'Shortlisted') AS `ShortlistedApplications`,
        (SELECT COUNT(*) FROM `interviews` i
         INNER JOIN `jobapplications` ja ON ja.`Id` = i.`ApplicationId`
         WHERE ja.`StudentId` = v_StudentId AND i.`Status` IN ('Scheduled', 'Rescheduled') AND i.`ScheduledAtUtc` >= UTC_TIMESTAMP(6)) AS `UpcomingInterviews`,
        v_PlacementStatus AS `PlacementStatus`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_GetProfile`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetProfile`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Student_Profile` WHERE `UserId` = p_UserId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_UpdateProfile`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_UpdateProfile`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_FullName VARCHAR(150),
    IN p_PhoneNumber VARCHAR(25),
    IN p_RegisterNumber VARCHAR(60),
    IN p_Gender VARCHAR(30),
    IN p_DateOfBirth DATE,
    IN p_Address VARCHAR(500),
    IN p_LinkedInUrl VARCHAR(255),
    IN p_GitHubUrl VARCHAR(255),
    IN p_PortfolioUrl VARCHAR(255),
    IN p_ExperienceMonths SMALLINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_CleanRegNo VARCHAR(60);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    SET v_CleanRegNo = NULLIF(TRIM(p_RegisterNumber), '');

    IF v_CleanRegNo IS NOT NULL AND EXISTS (
        SELECT 1 FROM `students` WHERE `RegisterNumber` = v_CleanRegNo AND `Id` <> v_StudentId
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_ENTRY: Register number is already assigned to another student.';
    END IF;

    START TRANSACTION;

    UPDATE `users`
    SET
        `FullName` = TRIM(p_FullName),
        `PhoneNumber` = NULLIF(TRIM(p_PhoneNumber), '')
    WHERE `Id` = p_UserId;

    UPDATE `students`
    SET
        `RegisterNumber` = v_CleanRegNo,
        `Gender` = NULLIF(TRIM(p_Gender), ''),
        `DateOfBirth` = p_DateOfBirth,
        `Address` = NULLIF(TRIM(p_Address), ''),
        `LinkedInUrl` = NULLIF(TRIM(p_LinkedInUrl), ''),
        `GitHubUrl` = NULLIF(TRIM(p_GitHubUrl), ''),
        `PortfolioUrl` = NULLIF(TRIM(p_PortfolioUrl), ''),
        `ExperienceMonths` = COALESCE(p_ExperienceMonths, 0)
    WHERE `Id` = v_StudentId;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'UPDATE_STUDENT_PROFILE', 'Students', CAST(v_StudentId AS CHAR), 'Student updated profile', p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Student_Profile` WHERE `UserId` = p_UserId LIMIT 1;
END$$
DELIMITER ;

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

DROP PROCEDURE IF EXISTS `sp_Student_GetAcademicRecords`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetAcademicRecords`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Student_AcademicRecords`
    WHERE `UserId` = p_UserId
    ORDER BY FIELD(`QualificationLevel`, 'PG', 'UG', 'Diploma', 'Class12', 'Class10');
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetStudentAcademicRecords`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetStudentAcademicRecords`(
    IN p_StudentId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Student_AcademicRecords`
    WHERE `StudentId` = p_StudentId
    ORDER BY FIELD(`QualificationLevel`, 'PG', 'UG', 'Diploma', 'Class12', 'Class10');
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_SaveAcademicRecord`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_SaveAcademicRecord`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_QualificationLevel VARCHAR(20),
    IN p_InstitutionName VARCHAR(200),
    IN p_BoardOrUniversity VARCHAR(200),
    IN p_CGPA DECIMAL(4,2),
    IN p_Percentage DECIMAL(5,2),
    IN p_ActiveArrears SMALLINT UNSIGNED,
    IN p_TotalBacklogsHistory SMALLINT UNSIGNED,
    IN p_PassingYear SMALLINT UNSIGNED,
    IN p_IsCurrent TINYINT(1),
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_ExistingId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_QualificationLevel NOT IN ('Class10', 'Class12', 'Diploma', 'UG', 'PG') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_LEVEL: Invalid qualification level.';
    END IF;

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    START TRANSACTION;

    IF p_IsCurrent = 1 THEN
        UPDATE `academicrecords` SET `IsCurrent` = 0 WHERE `StudentId` = v_StudentId;
    END IF;

    SELECT `Id` INTO v_ExistingId
    FROM `academicrecords`
    WHERE `StudentId` = v_StudentId AND `QualificationLevel` = p_QualificationLevel
    LIMIT 1;

    IF v_ExistingId IS NULL THEN
        INSERT INTO `academicrecords` (
            `StudentId`, `QualificationLevel`, `InstitutionName`, `BoardOrUniversity`,
            `CGPA`, `Percentage`, `ActiveArrears`, `TotalBacklogsHistory`,
            `PassingYear`, `IsCurrent`, `IsVerified`
        )
        VALUES (
            v_StudentId, p_QualificationLevel, TRIM(p_InstitutionName), NULLIF(TRIM(p_BoardOrUniversity), ''),
            p_CGPA, p_Percentage, COALESCE(p_ActiveArrears, 0), COALESCE(p_TotalBacklogsHistory, 0),
            p_PassingYear, COALESCE(p_IsCurrent, 0), 0
        );
        SET v_ExistingId = LAST_INSERT_ID();
    ELSE
        UPDATE `academicrecords`
        SET
            `InstitutionName` = TRIM(p_InstitutionName),
            `BoardOrUniversity` = NULLIF(TRIM(p_BoardOrUniversity), ''),
            `CGPA` = p_CGPA,
            `Percentage` = p_Percentage,
            `ActiveArrears` = COALESCE(p_ActiveArrears, 0),
            `TotalBacklogsHistory` = COALESCE(p_TotalBacklogsHistory, 0),
            `PassingYear` = p_PassingYear,
            `IsCurrent` = COALESCE(p_IsCurrent, 0),
            `IsVerified` = 0,
            `VerifiedByUserId` = NULL,
            `VerifiedAtUtc` = NULL
        WHERE `Id` = v_ExistingId;
    END IF;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'SAVE_ACADEMIC_RECORD', 'AcademicRecords', CAST(v_ExistingId AS CHAR), CONCAT('Saved ', p_QualificationLevel), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Student_AcademicRecords` WHERE `Id` = v_ExistingId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_VerifyAcademicRecord`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_VerifyAcademicRecord`(
    IN p_AcademicRecordId BIGINT UNSIGNED,
    IN p_IsVerified TINYINT(1),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_StudentUserId BIGINT UNSIGNED;
    DECLARE v_Level VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT s.`UserId`, CAST(ar.`QualificationLevel` AS CHAR)
    INTO v_StudentUserId, v_Level
    FROM `academicrecords` ar
    INNER JOIN `students` s ON s.`Id` = ar.`StudentId`
    WHERE ar.`Id` = p_AcademicRecordId
    LIMIT 1;

    IF v_StudentUserId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Academic record not found.';
    END IF;

    START TRANSACTION;

    UPDATE `academicrecords`
    SET
        `IsVerified` = p_IsVerified,
        `VerifiedByUserId` = IF(p_IsVerified = 1, p_ActorUserId, NULL),
        `VerifiedAtUtc` = IF(p_IsVerified = 1, UTC_TIMESTAMP(6), NULL)
    WHERE `Id` = p_AcademicRecordId;

    INSERT INTO `notifications` (`UserId`, `Title`, `Message`, `Type`, `ReferenceType`, `ReferenceId`)
    VALUES (
        v_StudentUserId,
        IF(p_IsVerified = 1, 'Academic Record Verified', 'Academic Verification Updated'),
        CONCAT('Your ', v_Level, ' academic record verification status is now: ', IF(p_IsVerified = 1, 'Verified', 'Unverified'), '.'),
        'Approval',
        'AcademicRecords',
        p_AcademicRecordId
    );

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_ActorUserId, IF(p_IsVerified = 1, 'VERIFY_ACADEMIC', 'UNVERIFY_ACADEMIC'), 'AcademicRecords', CAST(p_AcademicRecordId AS CHAR), CONCAT('Level ', v_Level), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Student_AcademicRecords` WHERE `Id` = p_AcademicRecordId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_GetSkills`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetSkills`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Student_Skills`
    WHERE `UserId` = p_UserId
    ORDER BY `Category`, `SkillName`;

    SELECT `Id`, `Name`, CAST(`Category` AS CHAR) AS `Category`
    FROM `skills`
    WHERE `IsActive` = 1
    ORDER BY `Category`, `Name`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_AddSkill`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_AddSkill`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_SkillId BIGINT UNSIGNED,
    IN p_ProficiencyLevel VARCHAR(20)
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_RecordId BIGINT UNSIGNED;

    IF p_ProficiencyLevel NOT IN ('Beginner', 'Intermediate', 'Advanced') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_LEVEL: Proficiency must be Beginner, Intermediate, or Advanced.';
    END IF;

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM `skills` WHERE `Id` = p_SkillId AND `IsActive` = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Selected skill is unavailable.';
    END IF;

    IF EXISTS (SELECT 1 FROM `studentskills` WHERE `StudentId` = v_StudentId AND `SkillId` = p_SkillId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DUPLICATE_ENTRY: This skill is already added to your profile.';
    END IF;

    INSERT INTO `studentskills` (`StudentId`, `SkillId`, `ProficiencyLevel`)
    VALUES (v_StudentId, p_SkillId, p_ProficiencyLevel);

    SET v_RecordId = LAST_INSERT_ID();
    SELECT * FROM `vw_Student_Skills` WHERE `Id` = v_RecordId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_RemoveSkill`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_RemoveSkill`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_SkillId BIGINT UNSIGNED
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    DELETE FROM `studentskills`
    WHERE `StudentId` = v_StudentId AND `SkillId` = p_SkillId;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_GetResumes`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetResumes`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Student_Resumes`
    WHERE `UserId` = p_UserId
    ORDER BY `IsDefault` DESC, `VersionNumber` DESC, `UploadedAtUtc` DESC;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_AddResume`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_AddResume`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_Title VARCHAR(150),
    IN p_OriginalFileName VARCHAR(255),
    IN p_StoredFileName VARCHAR(255),
    IN p_StoragePath VARCHAR(500),
    IN p_ContentType VARCHAR(100),
    IN p_FileSizeBytes BIGINT UNSIGNED,
    IN p_IsDefault TINYINT(1),
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_NextVersion INT UNSIGNED;
    DECLARE v_ResumeId BIGINT UNSIGNED;
    DECLARE v_MakeDefault TINYINT(1);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    SELECT COALESCE(MAX(`VersionNumber`), 0) + 1 INTO v_NextVersion
    FROM `resumes`
    WHERE `StudentId` = v_StudentId;

    SET v_MakeDefault = IF(v_NextVersion = 1, 1, COALESCE(p_IsDefault, 0));

    START TRANSACTION;

    IF v_MakeDefault = 1 THEN
        UPDATE `resumes` SET `IsDefault` = 0 WHERE `StudentId` = v_StudentId;
    END IF;

    INSERT INTO `resumes` (
        `StudentId`, `Title`, `OriginalFileName`, `StoredFileName`,
        `StoragePath`, `ContentType`, `FileSizeBytes`, `VersionNumber`, `IsDefault`
    )
    VALUES (
        v_StudentId, TRIM(p_Title), p_OriginalFileName, p_StoredFileName,
        p_StoragePath, p_ContentType, p_FileSizeBytes, v_NextVersion, v_MakeDefault
    );

    SET v_ResumeId = LAST_INSERT_ID();

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'UPLOAD_RESUME', 'Resumes', CAST(v_ResumeId AS CHAR), CONCAT('Uploaded v', v_NextVersion, ': ', TRIM(p_Title)), p_IpAddress);

    COMMIT;

    SELECT * FROM `vw_Student_Resumes` WHERE `Id` = v_ResumeId LIMIT 1;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_SetDefaultResume`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_SetDefaultResume`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_ResumeId BIGINT UNSIGNED
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    IF v_StudentId IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Student profile not found.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM `resumes` WHERE `Id` = p_ResumeId AND `StudentId` = v_StudentId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Resume not found.';
    END IF;

    START TRANSACTION;
    UPDATE `resumes` SET `IsDefault` = 0 WHERE `StudentId` = v_StudentId;
    UPDATE `resumes` SET `IsDefault` = 1 WHERE `Id` = p_ResumeId AND `StudentId` = v_StudentId;
    COMMIT;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_DeleteResume`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_DeleteResume`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_ResumeId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE v_StudentId BIGINT UNSIGNED;
    DECLARE v_StoragePath VARCHAR(500);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT `Id` INTO v_StudentId FROM `students` WHERE `UserId` = p_UserId LIMIT 1;
    SELECT `StoragePath` INTO v_StoragePath FROM `resumes` WHERE `Id` = p_ResumeId AND `StudentId` = v_StudentId LIMIT 1;

    IF v_StoragePath IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: Resume not found.';
    END IF;

    IF EXISTS (SELECT 1 FROM `jobapplications` WHERE `ResumeId` = p_ResumeId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESUME_IN_USE: This resume version is linked to an existing job application and cannot be deleted.';
    END IF;

    START TRANSACTION;

    DELETE FROM `resumes` WHERE `Id` = p_ResumeId AND `StudentId` = v_StudentId;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'DELETE_RESUME', 'Resumes', CAST(p_ResumeId AS CHAR), 'Deleted unused resume', p_IpAddress);

    COMMIT;

    SELECT v_StoragePath AS `DeletedStoragePath`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Student_GetResumeForDownload`;
DELIMITER $$
CREATE PROCEDURE `sp_Student_GetResumeForDownload`(
    IN p_ResumeId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Student_Resumes` WHERE `Id` = p_ResumeId LIMIT 1;
END$$
DELIMITER ;
