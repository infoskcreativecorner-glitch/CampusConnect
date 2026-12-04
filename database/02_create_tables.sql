-- ============================================================================
-- CampusConnect - Smart Campus Placement Management System
-- Step 2: Structured 23-Table Normalized Schema
-- Target Engine: MySQL 8.4 LTS (InnoDB, utf8mb4_unicode_ci, UTC timestamps)
-- ============================================================================

USE `campusconnect`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- SECTION A: IDENTITY, SECURITY, AUDIT & NOTIFICATIONS (4 Tables)
-- ============================================================================

-- 1. Users
CREATE TABLE IF NOT EXISTS `Users` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `Email` VARCHAR(255) NOT NULL,
    `PasswordHash` VARCHAR(512) NOT NULL,
    `FullName` VARCHAR(150) NOT NULL,
    `PhoneNumber` VARCHAR(25) NULL,
    `Role` ENUM('Student', 'Recruiter', 'Admin') NOT NULL,
    `IsActive` TINYINT(1) NOT NULL DEFAULT 1,
    `EmailConfirmed` TINYINT(1) NOT NULL DEFAULT 0,
    `LastLoginAtUtc` DATETIME(6) NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_users_email` (`Email`),
    KEY `idx_users_role_active` (`Role`, `IsActive`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. RefreshTokens
CREATE TABLE IF NOT EXISTS `RefreshTokens` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `UserId` BIGINT UNSIGNED NOT NULL,
    `TokenHash` VARCHAR(255) NOT NULL,
    `ExpiresAtUtc` DATETIME(6) NOT NULL,
    `RevokedAtUtc` DATETIME(6) NULL,
    `ReplacedByTokenHash` VARCHAR(255) NULL,
    `CreatedByIp` VARCHAR(45) NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_refreshtokens_tokenhash` (`TokenHash`),
    KEY `idx_refreshtokens_userid_expires` (`UserId`, `ExpiresAtUtc`),
    CONSTRAINT `fk_refreshtokens_user` FOREIGN KEY (`UserId`) REFERENCES `Users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. AuditLogs
CREATE TABLE IF NOT EXISTS `AuditLogs` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `ActorUserId` BIGINT UNSIGNED NULL,
    `Action` VARCHAR(100) NOT NULL,
    `EntityName` VARCHAR(100) NOT NULL,
    `EntityId` VARCHAR(64) NULL,
    `Details` TEXT NULL,
    `IpAddress` VARCHAR(45) NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    KEY `idx_auditlogs_entity` (`EntityName`, `EntityId`),
    KEY `idx_auditlogs_actor_created` (`ActorUserId`, `CreatedAtUtc`),
    CONSTRAINT `fk_auditlogs_actor` FOREIGN KEY (`ActorUserId`) REFERENCES `Users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Notifications
CREATE TABLE IF NOT EXISTS `Notifications` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `UserId` BIGINT UNSIGNED NOT NULL,
    `Title` VARCHAR(200) NOT NULL,
    `Message` TEXT NOT NULL,
    `Type` ENUM('Application', 'Interview', 'Approval', 'Placement', 'System') NOT NULL DEFAULT 'System',
    `ReferenceType` VARCHAR(50) NULL,
    `ReferenceId` BIGINT UNSIGNED NULL,
    `IsRead` TINYINT(1) NOT NULL DEFAULT 0,
    `ReadAtUtc` DATETIME(6) NULL,
    `EmailSent` TINYINT(1) NOT NULL DEFAULT 0,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    KEY `idx_notifications_user_read` (`UserId`, `IsRead`, `CreatedAtUtc`),
    CONSTRAINT `fk_notifications_user` FOREIGN KEY (`UserId`) REFERENCES `Users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SECTION B: ACADEMIC MASTER & STUDENT PROFILE (8 Tables)
-- ============================================================================

-- 5. Colleges
CREATE TABLE IF NOT EXISTS `Colleges` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `Name` VARCHAR(200) NOT NULL,
    `Code` VARCHAR(50) NOT NULL,
    `City` VARCHAR(100) NULL,
    `State` VARCHAR(100) NULL,
    `Website` VARCHAR(255) NULL,
    `IsActive` TINYINT(1) NOT NULL DEFAULT 1,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_colleges_code` (`Code`),
    KEY `idx_colleges_active_name` (`IsActive`, `Name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Departments
CREATE TABLE IF NOT EXISTS `Departments` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `Name` VARCHAR(150) NOT NULL,
    `Code` VARCHAR(30) NOT NULL,
    `IsActive` TINYINT(1) NOT NULL DEFAULT 1,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_departments_name` (`Name`),
    UNIQUE KEY `uk_departments_code` (`Code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Courses
CREATE TABLE IF NOT EXISTS `Courses` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `DepartmentId` BIGINT UNSIGNED NOT NULL,
    `Name` VARCHAR(150) NOT NULL,
    `Code` VARCHAR(30) NOT NULL,
    `DegreeLevel` ENUM('Diploma', 'UG', 'PG', 'PhD') NOT NULL DEFAULT 'UG',
    `DurationYears` TINYINT UNSIGNED NOT NULL DEFAULT 3,
    `IsActive` TINYINT(1) NOT NULL DEFAULT 1,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_courses_code` (`Code`),
    UNIQUE KEY `uk_courses_dept_name` (`DepartmentId`, `Name`),
    KEY `idx_courses_dept_active` (`DepartmentId`, `IsActive`),
    CONSTRAINT `fk_courses_department` FOREIGN KEY (`DepartmentId`) REFERENCES `Departments` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Students
CREATE TABLE IF NOT EXISTS `Students` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `UserId` BIGINT UNSIGNED NOT NULL,
    `CollegeId` BIGINT UNSIGNED NOT NULL,
    `DepartmentId` BIGINT UNSIGNED NOT NULL,
    `CourseId` BIGINT UNSIGNED NOT NULL,
    `RegisterNumber` VARCHAR(60) NULL,
    `GraduationYear` SMALLINT UNSIGNED NOT NULL,
    `Gender` ENUM('Male', 'Female', 'Other', 'PreferNotToSay') NULL,
    `DateOfBirth` DATE NULL,
    `Address` VARCHAR(500) NULL,
    `LinkedInUrl` VARCHAR(255) NULL,
    `GitHubUrl` VARCHAR(255) NULL,
    `PortfolioUrl` VARCHAR(255) NULL,
    `ProfilePhotoUrl` VARCHAR(300) NULL,
    `ExperienceMonths` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `PlacementStatus` ENUM('Unplaced', 'Placed', 'OptedOut') NOT NULL DEFAULT 'Unplaced',
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_students_userid` (`UserId`),
    UNIQUE KEY `uk_students_regno` (`RegisterNumber`),
    KEY `idx_students_dept_course_year` (`DepartmentId`, `CourseId`, `GraduationYear`),
    KEY `idx_students_placement_status` (`PlacementStatus`),
    CONSTRAINT `fk_students_user` FOREIGN KEY (`UserId`) REFERENCES `Users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_students_college` FOREIGN KEY (`CollegeId`) REFERENCES `Colleges` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_students_department` FOREIGN KEY (`DepartmentId`) REFERENCES `Departments` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_students_course` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. AcademicRecords
CREATE TABLE IF NOT EXISTS `AcademicRecords` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `StudentId` BIGINT UNSIGNED NOT NULL,
    `QualificationLevel` ENUM('Class10', 'Class12', 'Diploma', 'UG', 'PG') NOT NULL,
    `InstitutionName` VARCHAR(200) NOT NULL,
    `BoardOrUniversity` VARCHAR(200) NULL,
    `CGPA` DECIMAL(4,2) NULL,
    `Percentage` DECIMAL(5,2) NULL,
    `ActiveArrears` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `TotalBacklogsHistory` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `PassingYear` SMALLINT UNSIGNED NULL,
    `IsCurrent` TINYINT(1) NOT NULL DEFAULT 0,
    `IsVerified` TINYINT(1) NOT NULL DEFAULT 0,
    `VerifiedByUserId` BIGINT UNSIGNED NULL,
    `VerifiedAtUtc` DATETIME(6) NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_academic_student_level` (`StudentId`, `QualificationLevel`),
    KEY `idx_academic_verified` (`StudentId`, `IsVerified`, `IsCurrent`),
    CONSTRAINT `chk_academic_cgpa` CHECK (`CGPA` IS NULL OR (`CGPA` >= 0.00 AND `CGPA` <= 10.00)),
    CONSTRAINT `chk_academic_percentage` CHECK (`Percentage` IS NULL OR (`Percentage` >= 0.00 AND `Percentage` <= 100.00)),
    CONSTRAINT `fk_academic_student` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_academic_verifiedby` FOREIGN KEY (`VerifiedByUserId`) REFERENCES `Users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. Skills
CREATE TABLE IF NOT EXISTS `Skills` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `Name` VARCHAR(100) NOT NULL,
    `Category` ENUM('Technical', 'Soft') NOT NULL DEFAULT 'Technical',
    `IsActive` TINYINT(1) NOT NULL DEFAULT 1,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_skills_name` (`Name`),
    KEY `idx_skills_category_active` (`Category`, `IsActive`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. StudentSkills
CREATE TABLE IF NOT EXISTS `StudentSkills` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `StudentId` BIGINT UNSIGNED NOT NULL,
    `SkillId` BIGINT UNSIGNED NOT NULL,
    `ProficiencyLevel` ENUM('Beginner', 'Intermediate', 'Advanced') NOT NULL DEFAULT 'Intermediate',
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_studentskills_student_skill` (`StudentId`, `SkillId`),
    KEY `idx_studentskills_skillid` (`SkillId`),
    CONSTRAINT `fk_studentskills_student` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_studentskills_skill` FOREIGN KEY (`SkillId`) REFERENCES `Skills` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. Resumes
CREATE TABLE IF NOT EXISTS `Resumes` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `StudentId` BIGINT UNSIGNED NOT NULL,
    `Title` VARCHAR(150) NOT NULL,
    `OriginalFileName` VARCHAR(255) NOT NULL,
    `StoredFileName` VARCHAR(255) NOT NULL,
    `StoragePath` VARCHAR(500) NOT NULL,
    `ContentType` VARCHAR(100) NOT NULL DEFAULT 'application/pdf',
    `FileSizeBytes` BIGINT UNSIGNED NOT NULL,
    `VersionNumber` INT UNSIGNED NOT NULL DEFAULT 1,
    `IsDefault` TINYINT(1) NOT NULL DEFAULT 0,
    `UploadedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_resumes_storedname` (`StoredFileName`),
    KEY `idx_resumes_student_default` (`StudentId`, `IsDefault`),
    CONSTRAINT `fk_resumes_student` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SECTION C: COMPANIES, RECRUITERS, JOBS & ELIGIBILITY (6 Tables)
-- ============================================================================

-- 13. Companies
CREATE TABLE IF NOT EXISTS `Companies` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `Name` VARCHAR(200) NOT NULL,
    `RegistrationNumber` VARCHAR(100) NULL,
    `Website` VARCHAR(255) NULL,
    `Industry` VARCHAR(120) NULL,
    `Location` VARCHAR(200) NULL,
    `Description` TEXT NULL,
    `LogoPath` VARCHAR(500) NULL,
    `VerificationStatus` ENUM('Pending', 'Verified', 'Rejected') NOT NULL DEFAULT 'Pending',
    `VerificationNotes` VARCHAR(500) NULL,
    `VerifiedByUserId` BIGINT UNSIGNED NULL,
    `VerifiedAtUtc` DATETIME(6) NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_companies_regno` (`RegistrationNumber`),
    KEY `idx_companies_status_name` (`VerificationStatus`, `Name`),
    CONSTRAINT `fk_companies_verifiedby` FOREIGN KEY (`VerifiedByUserId`) REFERENCES `Users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. Recruiters
CREATE TABLE IF NOT EXISTS `Recruiters` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `UserId` BIGINT UNSIGNED NOT NULL,
    `CompanyId` BIGINT UNSIGNED NOT NULL,
    `Designation` VARCHAR(120) NOT NULL,
    `OfficialEmail` VARCHAR(255) NOT NULL,
    `ApprovalStatus` ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
    `ApprovalNotes` VARCHAR(500) NULL,
    `ApprovedByUserId` BIGINT UNSIGNED NULL,
    `ApprovedAtUtc` DATETIME(6) NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_recruiters_userid` (`UserId`),
    UNIQUE KEY `uk_recruiters_officialemail` (`OfficialEmail`),
    KEY `idx_recruiters_company_status` (`CompanyId`, `ApprovalStatus`),
    CONSTRAINT `fk_recruiters_user` FOREIGN KEY (`UserId`) REFERENCES `Users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_recruiters_company` FOREIGN KEY (`CompanyId`) REFERENCES `Companies` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_recruiters_approvedby` FOREIGN KEY (`ApprovedByUserId`) REFERENCES `Users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. Jobs
CREATE TABLE IF NOT EXISTS `Jobs` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `CompanyId` BIGINT UNSIGNED NOT NULL,
    `PostedByRecruiterId` BIGINT UNSIGNED NOT NULL,
    `Title` VARCHAR(200) NOT NULL,
    `Description` TEXT NOT NULL,
    `JobType` ENUM('FullTime', 'Internship', 'PartTime', 'Contract') NOT NULL DEFAULT 'FullTime',
    `WorkMode` ENUM('OnSite', 'Hybrid', 'Remote') NOT NULL DEFAULT 'OnSite',
    `Location` VARCHAR(200) NOT NULL,
    `SalaryMin` DECIMAL(12,2) NULL,
    `SalaryMax` DECIMAL(12,2) NULL,
    `Currency` VARCHAR(10) NOT NULL DEFAULT 'INR',
    `OpeningsCount` INT UNSIGNED NOT NULL DEFAULT 1,
    `ApplicationDeadlineUtc` DATETIME(6) NOT NULL,
    `Status` ENUM('Draft', 'PendingApproval', 'Active', 'Closed', 'Rejected') NOT NULL DEFAULT 'PendingApproval',
    `ModerationNotes` VARCHAR(500) NULL,
    `ModeratedByUserId` BIGINT UNSIGNED NULL,
    `ModeratedAtUtc` DATETIME(6) NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    KEY `idx_jobs_status_deadline` (`Status`, `ApplicationDeadlineUtc`),
    KEY `idx_jobs_company_status` (`CompanyId`, `Status`),
    KEY `idx_jobs_recruiter` (`PostedByRecruiterId`),
    CONSTRAINT `chk_jobs_salary` CHECK (`SalaryMin` IS NULL OR `SalaryMax` IS NULL OR `SalaryMax` >= `SalaryMin`),
    CONSTRAINT `fk_jobs_company` FOREIGN KEY (`CompanyId`) REFERENCES `Companies` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_jobs_recruiter` FOREIGN KEY (`PostedByRecruiterId`) REFERENCES `Recruiters` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_jobs_moderatedby` FOREIGN KEY (`ModeratedByUserId`) REFERENCES `Users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 16. JobEligibility
CREATE TABLE IF NOT EXISTS `JobEligibility` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `JobId` BIGINT UNSIGNED NOT NULL,
    `MinCGPA` DECIMAL(4,2) NULL,
    `IsCgpaMandatory` TINYINT(1) NOT NULL DEFAULT 1,
    `MaxActiveArrears` SMALLINT UNSIGNED NULL,
    `IsArrearsMandatory` TINYINT(1) NOT NULL DEFAULT 1,
    `TargetGraduationYear` SMALLINT UNSIGNED NULL,
    `IsGraduationYearMandatory` TINYINT(1) NOT NULL DEFAULT 1,
    `MinExperienceMonths` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `IsExperienceMandatory` TINYINT(1) NOT NULL DEFAULT 0,
    `EnforceStrictEligibility` TINYINT(1) NOT NULL DEFAULT 1,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_jobeligibility_jobid` (`JobId`),
    CONSTRAINT `chk_jobeligibility_cgpa` CHECK (`MinCGPA` IS NULL OR (`MinCGPA` >= 0.00 AND `MinCGPA` <= 10.00)),
    CONSTRAINT `fk_jobeligibility_job` FOREIGN KEY (`JobId`) REFERENCES `Jobs` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 17. JobEligiblePrograms (Departments & Courses criteria per job)
CREATE TABLE IF NOT EXISTS `JobEligiblePrograms` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `JobId` BIGINT UNSIGNED NOT NULL,
    `DepartmentId` BIGINT UNSIGNED NULL,
    `CourseId` BIGINT UNSIGNED NULL,
    `IsMandatory` TINYINT(1) NOT NULL DEFAULT 1,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    KEY `idx_jobeligibleprograms_jobid` (`JobId`),
    KEY `idx_jobeligibleprograms_deptid` (`DepartmentId`),
    KEY `idx_jobeligibleprograms_courseid` (`CourseId`),
    CONSTRAINT `chk_jobeligibleprograms_target` CHECK (`DepartmentId` IS NOT NULL OR `CourseId` IS NOT NULL),
    CONSTRAINT `fk_jobeligibleprograms_job` FOREIGN KEY (`JobId`) REFERENCES `Jobs` (`Id`) ON DELETE CASCADE,
    CONSTRAINT `fk_jobeligibleprograms_department` FOREIGN KEY (`DepartmentId`) REFERENCES `Departments` (`Id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_jobeligibleprograms_course` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`Id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 18. JobRequiredSkills
CREATE TABLE IF NOT EXISTS `JobRequiredSkills` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `JobId` BIGINT UNSIGNED NOT NULL,
    `SkillId` BIGINT UNSIGNED NOT NULL,
    `IsMandatory` TINYINT(1) NOT NULL DEFAULT 1,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_jobrequiredskills_job_skill` (`JobId`, `SkillId`),
    KEY `idx_jobrequiredskills_skillid` (`SkillId`),
    CONSTRAINT `fk_jobrequiredskills_job` FOREIGN KEY (`JobId`) REFERENCES `Jobs` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_jobrequiredskills_skill` FOREIGN KEY (`SkillId`) REFERENCES `Skills` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SECTION D: APPLICATIONS, INTERVIEWS & PLACEMENTS (4 Tables)
-- ============================================================================

-- 19. JobApplications
CREATE TABLE IF NOT EXISTS `JobApplications` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `JobId` BIGINT UNSIGNED NOT NULL,
    `StudentId` BIGINT UNSIGNED NOT NULL,
    `ResumeId` BIGINT UNSIGNED NOT NULL,
    `CurrentStatus` ENUM('Applied', 'UnderReview', 'Shortlisted', 'InterviewScheduled', 'Selected', 'Rejected') NOT NULL DEFAULT 'Applied',
    `IsEligibleAtApply` TINYINT(1) NOT NULL DEFAULT 1,
    `CoverNote` TEXT NULL,
    `RejectionReason` VARCHAR(500) NULL,
    `AppliedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_jobapplications_job_student` (`JobId`, `StudentId`),
    KEY `idx_jobapplications_student_status` (`StudentId`, `CurrentStatus`),
    KEY `idx_jobapplications_status_applied` (`CurrentStatus`, `AppliedAtUtc`),
    CONSTRAINT `fk_jobapplications_job` FOREIGN KEY (`JobId`) REFERENCES `Jobs` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_jobapplications_student` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_jobapplications_resume` FOREIGN KEY (`ResumeId`) REFERENCES `Resumes` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 20. ApplicationStatusHistory
CREATE TABLE IF NOT EXISTS `ApplicationStatusHistory` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `ApplicationId` BIGINT UNSIGNED NOT NULL,
    `FromStatus` ENUM('Applied', 'UnderReview', 'Shortlisted', 'InterviewScheduled', 'Selected', 'Rejected') NULL,
    `ToStatus` ENUM('Applied', 'UnderReview', 'Shortlisted', 'InterviewScheduled', 'Selected', 'Rejected') NOT NULL,
    `ChangedByUserId` BIGINT UNSIGNED NOT NULL,
    `Remarks` VARCHAR(500) NULL,
    `ChangedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    KEY `idx_statushistory_app_changed` (`ApplicationId`, `ChangedAtUtc`),
    CONSTRAINT `fk_statushistory_application` FOREIGN KEY (`ApplicationId`) REFERENCES `JobApplications` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_statushistory_changedby` FOREIGN KEY (`ChangedByUserId`) REFERENCES `Users` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 21. Interviews
CREATE TABLE IF NOT EXISTS `Interviews` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `ApplicationId` BIGINT UNSIGNED NOT NULL,
    `RoundNumber` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `RoundName` VARCHAR(100) NOT NULL,
    `ScheduledAtUtc` DATETIME(6) NOT NULL,
    `DurationMinutes` SMALLINT UNSIGNED NOT NULL DEFAULT 45,
    `Mode` ENUM('Online', 'Offline') NOT NULL,
    `MeetingLinkOrVenue` VARCHAR(500) NOT NULL,
    `Instructions` TEXT NULL,
    `Status` ENUM('Scheduled', 'Completed', 'Cancelled', 'Rescheduled') NOT NULL DEFAULT 'Scheduled',
    `Feedback` TEXT NULL,
    `Result` ENUM('Pending', 'Passed', 'Failed') NOT NULL DEFAULT 'Pending',
    `ScheduledByUserId` BIGINT UNSIGNED NOT NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_interviews_app_round` (`ApplicationId`, `RoundNumber`),
    KEY `idx_interviews_scheduled_status` (`ScheduledAtUtc`, `Status`),
    CONSTRAINT `fk_interviews_application` FOREIGN KEY (`ApplicationId`) REFERENCES `JobApplications` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_interviews_scheduledby` FOREIGN KEY (`ScheduledByUserId`) REFERENCES `Users` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 22. Placements
CREATE TABLE IF NOT EXISTS `Placements` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `ApplicationId` BIGINT UNSIGNED NOT NULL,
    `StudentId` BIGINT UNSIGNED NOT NULL,
    `CompanyId` BIGINT UNSIGNED NOT NULL,
    `JobId` BIGINT UNSIGNED NOT NULL,
    `PackageOffered` DECIMAL(12,2) NULL,
    `Currency` VARCHAR(10) NOT NULL DEFAULT 'INR',
    `OfferDate` DATE NOT NULL,
    `JoiningDate` DATE NULL,
    `OfferStatus` ENUM('Offered', 'Accepted', 'Declined', 'Joined') NOT NULL DEFAULT 'Offered',
    `RecordedByUserId` BIGINT UNSIGNED NOT NULL,
    `CreatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_placements_applicationid` (`ApplicationId`),
    KEY `idx_placements_student` (`StudentId`),
    KEY `idx_placements_company` (`CompanyId`),
    KEY `idx_placements_offerdate` (`OfferDate`),
    CONSTRAINT `fk_placements_application` FOREIGN KEY (`ApplicationId`) REFERENCES `JobApplications` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_placements_student` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_placements_company` FOREIGN KEY (`CompanyId`) REFERENCES `Companies` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_placements_job` FOREIGN KEY (`JobId`) REFERENCES `Jobs` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_placements_recordedby` FOREIGN KEY (`RecordedByUserId`) REFERENCES `Users` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SECTION E: SYSTEM CONFIGURATION (1 Table)
-- ============================================================================

-- 23. SystemSettings
CREATE TABLE IF NOT EXISTS `SystemSettings` (
    `Id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `SettingKey` VARCHAR(100) NOT NULL,
    `SettingValue` VARCHAR(500) NOT NULL,
    `ValueType` ENUM('String', 'Integer', 'Boolean', 'Json') NOT NULL DEFAULT 'String',
    `Description` VARCHAR(300) NULL,
    `UpdatedByUserId` BIGINT UNSIGNED NULL,
    `UpdatedAtUtc` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`Id`),
    UNIQUE KEY `uk_systemsettings_key` (`SettingKey`),
    CONSTRAINT `fk_systemsettings_updatedby` FOREIGN KEY (`UpdatedByUserId`) REFERENCES `Users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
