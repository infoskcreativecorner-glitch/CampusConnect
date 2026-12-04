-- ============================================================================
-- Stored Procedures: Notifications, Analytics Reports & System Settings
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Notifications_GetMy`;
DELIMITER $$
CREATE PROCEDURE `sp_Notifications_GetMy`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_PageNumber INT,
    IN p_PageSize INT
)
BEGIN
    DECLARE v_Offset INT;
    DECLARE v_Limit INT;

    SET v_Limit = LEAST(GREATEST(COALESCE(p_PageSize, 15), 1), 100);
    SET v_Offset = (GREATEST(COALESCE(p_PageNumber, 1), 1) - 1) * v_Limit;

    SELECT
        COUNT(*) AS `TotalCount`,
        SUM(CASE WHEN `IsRead` = 0 THEN 1 ELSE 0 END) AS `UnreadCount`
    FROM `vw_Notifications_User`
    WHERE `UserId` = p_UserId;

    SELECT *
    FROM `vw_Notifications_User`
    WHERE `UserId` = p_UserId
    ORDER BY `CreatedAtUtc` DESC
    LIMIT v_Limit OFFSET v_Offset;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Notifications_MarkRead`;
DELIMITER $$
CREATE PROCEDURE `sp_Notifications_MarkRead`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_NotificationId BIGINT UNSIGNED
)
BEGIN
    UPDATE `notifications`
    SET `IsRead` = 1, `ReadAtUtc` = UTC_TIMESTAMP(6)
    WHERE `Id` = p_NotificationId AND `UserId` = p_UserId AND `IsRead` = 0;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Notifications_MarkAllRead`;
DELIMITER $$
CREATE PROCEDURE `sp_Notifications_MarkAllRead`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    UPDATE `notifications`
    SET `IsRead` = 1, `ReadAtUtc` = UTC_TIMESTAMP(6)
    WHERE `UserId` = p_UserId AND `IsRead` = 0;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetPlacementAnalytics`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetPlacementAnalytics`()
BEGIN
    SELECT * FROM `vw_Analytics_DepartmentPlacements` ORDER BY `DepartmentName`;
    SELECT * FROM `vw_Analytics_CoursePlacements` ORDER BY `DepartmentName`, `CourseName`;
    SELECT * FROM `vw_Analytics_CompanyRecruitment` ORDER BY `SelectedCount` DESC, `TotalApplications` DESC;
    SELECT * FROM `vw_Analytics_MonthlyApplications` ORDER BY `MonthKey` ASC;
    SELECT * FROM `vw_Analytics_YearlyTrends` ORDER BY `GraduationYear` ASC;
    SELECT * FROM `vw_Analytics_SelectionBreakdown`;
    SELECT * FROM `vw_Analytics_JobApplicationStats` ORDER BY `ApplicantCount` DESC;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetPlacementExportData`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetPlacementExportData`()
BEGIN
    SELECT * FROM `vw_Admin_DashboardStats` LIMIT 1;
    SELECT * FROM `vw_Analytics_DepartmentPlacements` ORDER BY `DepartmentName`;
    SELECT * FROM `vw_Placements_Details` ORDER BY `OfferDate` DESC;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_GetSystemSettings`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_GetSystemSettings`()
BEGIN
    SELECT
        `Id`,
        `SettingKey`,
        `SettingValue`,
        CAST(`ValueType` AS CHAR) AS `ValueType`,
        `Description`,
        `UpdatedAtUtc`
    FROM `systemsettings`
    ORDER BY `SettingKey`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Admin_UpdateSystemSetting`;
DELIMITER $$
CREATE PROCEDURE `sp_Admin_UpdateSystemSetting`(
    IN p_SettingKey VARCHAR(100),
    IN p_SettingValue VARCHAR(500),
    IN p_ActorUserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM `systemsettings` WHERE `SettingKey` = p_SettingKey) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_FOUND: System setting key not found.';
    END IF;

    START TRANSACTION;

    UPDATE `systemsettings`
    SET
        `SettingValue` = TRIM(p_SettingValue),
        `UpdatedByUserId` = p_ActorUserId
    WHERE `SettingKey` = p_SettingKey;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_ActorUserId, 'UPDATE_SYSTEM_SETTING', 'SystemSettings', p_SettingKey, CONCAT(p_SettingKey, ' = ', TRIM(p_SettingValue)), p_IpAddress);

    COMMIT;

    SELECT
        `Id`,
        `SettingKey`,
        `SettingValue`,
        CAST(`ValueType` AS CHAR) AS `ValueType`,
        `Description`,
        `UpdatedAtUtc`
    FROM `systemsettings`
    WHERE `SettingKey` = p_SettingKey
    LIMIT 1;
END$$
DELIMITER ;
