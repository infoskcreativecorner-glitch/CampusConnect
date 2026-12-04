-- ============================================================================
-- Stored Procedures: System Health & Master Lookups
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_System_HealthCheck`;
DELIMITER $$
CREATE PROCEDURE `sp_System_HealthCheck`()
BEGIN
    SELECT
        1 AS `IsConnected`,
        DATABASE() AS `DatabaseName`,
        (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()) AS `TableCount`,
        UTC_TIMESTAMP(6) AS `ServerUtcTime`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Master_GetRegistrationOptions`;
DELIMITER $$
CREATE PROCEDURE `sp_Master_GetRegistrationOptions`()
BEGIN
    SELECT * FROM `vw_Master_ActiveColleges`;
    SELECT * FROM `vw_Master_ActiveDepartments`;
    SELECT * FROM `vw_Master_ActiveCourses`;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_Master_GetJobMetadataLookups`;
DELIMITER $$
CREATE PROCEDURE `sp_Master_GetJobMetadataLookups`()
BEGIN
    SELECT * FROM `vw_Master_ActiveDepartments`;
    SELECT * FROM `vw_Master_ActiveCourses`;
    SELECT `Id`, `Name`, CAST(`Category` AS CHAR) AS `Category`
    FROM `skills`
    WHERE `IsActive` = 1
    ORDER BY `Category`, `Name`;
END$$
DELIMITER ;
