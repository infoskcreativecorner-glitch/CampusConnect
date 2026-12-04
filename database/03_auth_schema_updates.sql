-- ============================================================================
-- CampusConnect - Auth Schema Extensions
-- Adds password reset token columns to Users idempotently
-- ============================================================================

USE `campusconnect`;

DROP PROCEDURE IF EXISTS `sp_Internal_AddResetColumns`;
DELIMITER $$
CREATE PROCEDURE `sp_Internal_AddResetColumns`()
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'PasswordResetTokenHash'
    ) THEN
        ALTER TABLE `users`
            ADD COLUMN `PasswordResetTokenHash` VARCHAR(255) NULL AFTER `LastLoginAtUtc`,
            ADD COLUMN `PasswordResetExpiresAtUtc` DATETIME(6) NULL AFTER `PasswordResetTokenHash`,
            ADD KEY `idx_users_reset_token` (`PasswordResetTokenHash`);
    END IF;
END$$
DELIMITER ;

CALL `sp_Internal_AddResetColumns`();
DROP PROCEDURE IF EXISTS `sp_Internal_AddResetColumns`;
