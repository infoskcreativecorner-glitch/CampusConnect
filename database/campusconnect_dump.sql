-- MySQL dump 10.13  Distrib 8.4.13, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: campusconnect
-- ------------------------------------------------------
-- Server version	8.4.13

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `campusconnect`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `campusconnect` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `campusconnect`;

--
-- Table structure for table `academicrecords`
--

DROP TABLE IF EXISTS `academicrecords`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `academicrecords` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `StudentId` bigint unsigned NOT NULL,
  `QualificationLevel` enum('Class10','Class12','Diploma','UG','PG') COLLATE utf8mb4_unicode_ci NOT NULL,
  `InstitutionName` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `BoardOrUniversity` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CGPA` decimal(4,2) DEFAULT NULL,
  `Percentage` decimal(5,2) DEFAULT NULL,
  `ActiveArrears` smallint unsigned NOT NULL DEFAULT '0',
  `TotalBacklogsHistory` smallint unsigned NOT NULL DEFAULT '0',
  `PassingYear` smallint unsigned DEFAULT NULL,
  `IsCurrent` tinyint(1) NOT NULL DEFAULT '0',
  `IsVerified` tinyint(1) NOT NULL DEFAULT '0',
  `VerifiedByUserId` bigint unsigned DEFAULT NULL,
  `VerifiedAtUtc` datetime(6) DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_academic_student_level` (`StudentId`,`QualificationLevel`),
  KEY `idx_academic_verified` (`StudentId`,`IsVerified`,`IsCurrent`),
  KEY `fk_academic_verifiedby` (`VerifiedByUserId`),
  CONSTRAINT `fk_academic_student` FOREIGN KEY (`StudentId`) REFERENCES `students` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_academic_verifiedby` FOREIGN KEY (`VerifiedByUserId`) REFERENCES `users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_academic_cgpa` CHECK (((`CGPA` is null) or ((`CGPA` >= 0.00) and (`CGPA` <= 10.00)))),
  CONSTRAINT `chk_academic_percentage` CHECK (((`Percentage` is null) or ((`Percentage` >= 0.00) and (`Percentage` <= 100.00))))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `academicrecords`
--

LOCK TABLES `academicrecords` WRITE;
/*!40000 ALTER TABLE `academicrecords` DISABLE KEYS */;
INSERT INTO `academicrecords` VALUES (1,1,'UG','CampusConnect Institute','Anna University',8.45,84.50,0,0,2026,1,1,1,'2026-12-03 09:55:15.902444','2026-12-03 15:25:15.801040','2026-12-03 15:25:15.902444');
/*!40000 ALTER TABLE `academicrecords` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `applicationstatushistory`
--

DROP TABLE IF EXISTS `applicationstatushistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `applicationstatushistory` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ApplicationId` bigint unsigned NOT NULL,
  `FromStatus` enum('Applied','UnderReview','Shortlisted','InterviewScheduled','Selected','Rejected') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ToStatus` enum('Applied','UnderReview','Shortlisted','InterviewScheduled','Selected','Rejected') COLLATE utf8mb4_unicode_ci NOT NULL,
  `ChangedByUserId` bigint unsigned NOT NULL,
  `Remarks` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ChangedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  KEY `idx_statushistory_app_changed` (`ApplicationId`,`ChangedAtUtc`),
  KEY `fk_statushistory_changedby` (`ChangedByUserId`),
  CONSTRAINT `fk_statushistory_application` FOREIGN KEY (`ApplicationId`) REFERENCES `jobapplications` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_statushistory_changedby` FOREIGN KEY (`ChangedByUserId`) REFERENCES `users` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `applicationstatushistory`
--

LOCK TABLES `applicationstatushistory` WRITE;
/*!40000 ALTER TABLE `applicationstatushistory` DISABLE KEYS */;
INSERT INTO `applicationstatushistory` VALUES (1,1,NULL,'Applied',2,'Student submitted job application','2026-12-03 18:20:22.160510'),(2,1,'Applied','Shortlisted',3,'Strong profile','2026-12-03 18:20:22.506971'),(3,1,'Shortlisted','InterviewScheduled',3,'Scheduled Round 1: Technical Round 1','2026-12-03 18:20:22.554963'),(4,1,'InterviewScheduled','Selected',3,'Offer extended','2026-12-03 18:20:22.624604');
/*!40000 ALTER TABLE `applicationstatushistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auditlogs`
--

DROP TABLE IF EXISTS `auditlogs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auditlogs` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ActorUserId` bigint unsigned DEFAULT NULL,
  `Action` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `EntityName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `EntityId` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Details` text COLLATE utf8mb4_unicode_ci,
  `IpAddress` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  KEY `idx_auditlogs_entity` (`EntityName`,`EntityId`),
  KEY `idx_auditlogs_actor_created` (`ActorUserId`,`CreatedAtUtc`),
  CONSTRAINT `fk_auditlogs_actor` FOREIGN KEY (`ActorUserId`) REFERENCES `users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=62 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auditlogs`
--

LOCK TABLES `auditlogs` WRITE;
/*!40000 ALTER TABLE `auditlogs` DISABLE KEYS */;
INSERT INTO `auditlogs` VALUES (1,2,'REGISTER_STUDENT','Students','1','Student registered: student.1796285652@ccit.edu.in','127.0.0.1','2026-12-03 13:44:12.414642'),(2,2,'USER_LOGIN','Users','2','Successful login','127.0.0.1','2026-12-03 13:44:12.574076'),(3,3,'REGISTER_RECRUITER','Recruiters','1','Pending recruiter registered for ABC Technologies 1796285652','127.0.0.1','2026-12-03 13:44:12.739010'),(4,1,'USER_LOGIN','Users','1','Successful login','127.0.0.1','2026-12-03 13:44:13.003949'),(5,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 15:00:20.376379'),(6,1,'USER_LOGIN','Users','1','Successful login','::1','2026-12-03 15:01:11.134988'),(7,1,'USER_LOGIN','Users','1','Successful login','127.0.0.1','2026-12-03 15:17:08.538383'),(8,1,'RECRUITER_APPROVED','Recruiters','1','Verified via Admin API test','127.0.0.1','2026-12-03 15:17:09.237447'),(9,1,'COMPANY_VERIFIED','Companies','1','Verified via Admin API test','127.0.0.1','2026-12-03 15:17:09.281442'),(10,3,'USER_LOGIN','Users','3','Successful login','127.0.0.1','2026-12-03 15:17:09.416844'),(11,2,'USER_LOGIN','Users','2','Successful login','127.0.0.1','2026-12-03 15:25:15.311089'),(12,2,'UPDATE_STUDENT_PROFILE','Students','1','Student updated profile','127.0.0.1','2026-12-03 15:25:15.714138'),(13,2,'SAVE_ACADEMIC_RECORD','AcademicRecords','1','Saved UG','127.0.0.1','2026-12-03 15:25:15.804961'),(14,1,'USER_LOGIN','Users','1','Successful login','127.0.0.1','2026-12-03 15:25:15.887299'),(15,1,'VERIFY_ACADEMIC','AcademicRecords','1','Level UG','127.0.0.1','2026-12-03 15:25:15.904370'),(16,2,'UPLOAD_RESUME','Resumes','1','Uploaded v1: Main Resume','127.0.0.1','2026-12-03 15:25:16.153202'),(17,3,'USER_LOGIN','Users','3','Successful login','127.0.0.1','2026-12-03 15:25:16.328559'),(18,3,'UPDATE_COMPANY_PROFILE','Companies','1','Updated profile for ABC Technologies','127.0.0.1','2026-12-03 15:25:16.374746'),(19,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 18:07:35.764370'),(20,2,'UPDATE_STUDENT_PROFILE','Students','1','Student updated profile','::1','2026-12-03 18:07:53.429825'),(21,3,'USER_LOGIN','Users','3','Successful login','::1','2026-12-03 18:08:30.375623'),(22,1,'USER_LOGIN','Users','1','Successful login','::1','2026-12-03 18:09:28.442641'),(23,1,'USER_LOGIN','Users','1','Successful login','::1','2026-12-03 18:10:28.337383'),(24,3,'USER_LOGIN','Users','3','Successful login','::1','2026-12-03 18:11:14.427513'),(25,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 18:11:30.801305'),(26,3,'USER_LOGIN','Users','3','Successful login','127.0.0.1','2026-12-03 18:19:36.916801'),(27,3,'CREATE_JOB','Jobs','1','Job \"Junior .NET Developer\" saved as PendingApproval','127.0.0.1','2026-12-03 18:19:37.329407'),(28,1,'USER_LOGIN','Users','1','Successful login','127.0.0.1','2026-12-03 18:19:37.465241'),(29,1,'JOB_ACTIVE','Jobs','1','Approved for placement drive','127.0.0.1','2026-12-03 18:19:37.500107'),(30,2,'USER_LOGIN','Users','2','Successful login','127.0.0.1','2026-12-03 18:19:37.587372'),(31,2,'USER_LOGIN','Users','2','Successful login','127.0.0.1','2026-12-03 18:20:21.127603'),(32,3,'USER_LOGIN','Users','3','Successful login','127.0.0.1','2026-12-03 18:20:21.588238'),(33,3,'CREATE_JOB','Jobs','2','Job \"Full-Stack Software Engineer\" saved as PendingApproval','127.0.0.1','2026-12-03 18:20:21.938615'),(34,1,'USER_LOGIN','Users','1','Successful login','127.0.0.1','2026-12-03 18:20:22.041314'),(35,1,'JOB_ACTIVE','Jobs','2','Approved','127.0.0.1','2026-12-03 18:20:22.066492'),(36,2,'APPLY_JOB','JobApplications','1','Applied to JobId=2','127.0.0.1','2026-12-03 18:20:22.172832'),(37,3,'APPLICATION_SHORTLISTED','JobApplications','1','Applied -> Shortlisted','127.0.0.1','2026-12-03 18:20:22.507225'),(38,3,'SCHEDULE_INTERVIEW','Interviews','1','AppId=1, Round=1','127.0.0.1','2026-12-03 18:20:22.555291'),(39,3,'UPDATE_INTERVIEW','Interviews','1','Status=Completed, Result=Passed','127.0.0.1','2026-12-03 18:20:22.608637'),(40,3,'APPLICATION_SELECTED','JobApplications','1','InterviewScheduled -> Selected','127.0.0.1','2026-12-03 18:20:22.633487'),(41,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 18:25:32.042919'),(42,2,'UPLOAD_RESUME','Resumes','2','Uploaded v2: Knaishka','::1','2026-12-03 18:26:00.165356'),(43,2,'USER_LOGIN','Users','2','Successful login','127.0.0.1','2026-12-03 18:30:04.715024'),(44,1,'USER_LOGIN','Users','1','Successful login','127.0.0.1','2026-12-03 18:30:05.242617'),(45,1,'UPDATE_SYSTEM_SETTING','SystemSettings','AllowMultipleOffers','AllowMultipleOffers = false','127.0.0.1','2026-12-03 18:30:10.900292'),(46,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 21:45:25.925308'),(47,1,'USER_LOGIN','Users','1','Successful login','::1','2026-12-03 21:45:34.336607'),(48,3,'USER_LOGIN','Users','3','Successful login','::1','2026-12-03 21:46:16.606291'),(49,1,'USER_LOGIN','Users','1','Successful login','::1','2026-12-03 21:48:48.900108'),(50,3,'USER_LOGIN','Users','3','Successful login','::1','2026-12-03 21:49:42.514484'),(51,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 21:49:57.159856'),(52,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 21:52:19.349227'),(53,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 22:08:17.720871'),(54,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 22:10:49.964693'),(55,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 22:11:19.532033'),(56,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-03 22:16:01.551553'),(57,2,'UPDATE_STUDENT_PHOTO','Students','1','Student updated profile photo','::1','2026-12-03 22:22:24.731444'),(58,2,'UPDATE_STUDENT_PROFILE','Students','1','Student updated profile','::1','2026-12-03 22:22:29.090719'),(59,1,'USER_LOGIN','Users','1','Successful login','::1','2026-12-03 22:23:23.258469'),(60,1,'USER_LOGIN','Users','1','Successful login','::1','2026-12-04 10:00:18.742876'),(61,2,'USER_LOGIN','Users','2','Successful login','::1','2026-12-04 10:00:43.718145');
/*!40000 ALTER TABLE `auditlogs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `colleges`
--

DROP TABLE IF EXISTS `colleges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `colleges` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `Name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `City` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `State` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Website` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_colleges_code` (`Code`),
  KEY `idx_colleges_active_name` (`IsActive`,`Name`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `colleges`
--

LOCK TABLES `colleges` WRITE;
/*!40000 ALTER TABLE `colleges` DISABLE KEYS */;
INSERT INTO `colleges` VALUES (1,'CampusConnect Institute of Technology','CCIT','Chennai','Tamil Nadu','https://ccit.edu.in',1,'2026-12-03 13:38:09.981640','2026-12-03 13:38:09.981640'),(2,'SK College of Arts and Science','SKCAS','Bengaluru','Karnataka','https://skcas.edu.in',1,'2026-12-03 13:38:09.981640','2026-12-03 13:38:09.981640');
/*!40000 ALTER TABLE `colleges` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `companies`
--

DROP TABLE IF EXISTS `companies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `companies` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `Name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `RegistrationNumber` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Website` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Industry` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Location` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Description` text COLLATE utf8mb4_unicode_ci,
  `LogoPath` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `VerificationStatus` enum('Pending','Verified','Rejected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `VerificationNotes` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `VerifiedByUserId` bigint unsigned DEFAULT NULL,
  `VerifiedAtUtc` datetime(6) DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_companies_regno` (`RegistrationNumber`),
  KEY `idx_companies_status_name` (`VerificationStatus`,`Name`),
  KEY `fk_companies_verifiedby` (`VerifiedByUserId`),
  CONSTRAINT `fk_companies_verifiedby` FOREIGN KEY (`VerifiedByUserId`) REFERENCES `users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `companies`
--

LOCK TABLES `companies` WRITE;
/*!40000 ALTER TABLE `companies` DISABLE KEYS */;
INSERT INTO `companies` VALUES (1,'ABC Technologies','CIN12345','https://abctech.com','IT Services','Chennai','Hiring campus graduates',NULL,'Verified','Verified via Admin API test',1,'2026-12-03 09:47:09.276402','2026-12-03 13:44:12.737948','2026-12-03 15:25:16.372088');
/*!40000 ALTER TABLE `companies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `courses`
--

DROP TABLE IF EXISTS `courses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courses` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `DepartmentId` bigint unsigned NOT NULL,
  `Name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `DegreeLevel` enum('Diploma','UG','PG','PhD') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UG',
  `DurationYears` tinyint unsigned NOT NULL DEFAULT '3',
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_courses_code` (`Code`),
  UNIQUE KEY `uk_courses_dept_name` (`DepartmentId`,`Name`),
  KEY `idx_courses_dept_active` (`DepartmentId`,`IsActive`),
  CONSTRAINT `fk_courses_department` FOREIGN KEY (`DepartmentId`) REFERENCES `departments` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `courses`
--

LOCK TABLES `courses` WRITE;
/*!40000 ALTER TABLE `courses` DISABLE KEYS */;
INSERT INTO `courses` VALUES (1,1,'B.Tech Computer Science','BT-CSE','UG',4,1,'2026-12-03 13:38:10.017676','2026-12-03 13:38:10.017676'),(2,1,'B.Sc Computer Science','BSC-CS','UG',3,1,'2026-12-03 13:38:10.017676','2026-12-03 13:38:10.017676'),(3,2,'B.Tech Information Technology','BT-IT','UG',4,1,'2026-12-03 13:38:10.017676','2026-12-03 13:38:10.017676'),(4,3,'Bachelor of Computer Applications','BCA','UG',3,1,'2026-12-03 13:38:10.017676','2026-12-03 13:38:10.017676'),(5,3,'Master of Computer Applications','MCA','PG',2,1,'2026-12-03 13:38:10.017676','2026-12-03 13:38:10.017676'),(6,4,'B.Tech Electronics and Communication','BT-ECE','UG',4,1,'2026-12-03 13:38:10.017676','2026-12-03 13:38:10.017676');
/*!40000 ALTER TABLE `courses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `departments`
--

DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departments` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `Name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_departments_name` (`Name`),
  UNIQUE KEY `uk_departments_code` (`Code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `departments`
--

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;
INSERT INTO `departments` VALUES (1,'Computer Science and Engineering','CSE',1,'2026-12-03 13:38:10.006685','2026-12-03 13:38:10.006685'),(2,'Information Technology','IT',1,'2026-12-03 13:38:10.006685','2026-12-03 13:38:10.006685'),(3,'Computer Applications','CA',1,'2026-12-03 13:38:10.006685','2026-12-03 13:38:10.006685'),(4,'Electronics and Communication','ECE',1,'2026-12-03 13:38:10.006685','2026-12-03 13:38:10.006685');
/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `interviews`
--

DROP TABLE IF EXISTS `interviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `interviews` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ApplicationId` bigint unsigned NOT NULL,
  `RoundNumber` tinyint unsigned NOT NULL DEFAULT '1',
  `RoundName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ScheduledAtUtc` datetime(6) NOT NULL,
  `DurationMinutes` smallint unsigned NOT NULL DEFAULT '45',
  `Mode` enum('Online','Offline') COLLATE utf8mb4_unicode_ci NOT NULL,
  `MeetingLinkOrVenue` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Instructions` text COLLATE utf8mb4_unicode_ci,
  `Status` enum('Scheduled','Completed','Cancelled','Rescheduled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Scheduled',
  `Feedback` text COLLATE utf8mb4_unicode_ci,
  `Result` enum('Pending','Passed','Failed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `ScheduledByUserId` bigint unsigned NOT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_interviews_app_round` (`ApplicationId`,`RoundNumber`),
  KEY `idx_interviews_scheduled_status` (`ScheduledAtUtc`,`Status`),
  KEY `fk_interviews_scheduledby` (`ScheduledByUserId`),
  CONSTRAINT `fk_interviews_application` FOREIGN KEY (`ApplicationId`) REFERENCES `jobapplications` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_interviews_scheduledby` FOREIGN KEY (`ScheduledByUserId`) REFERENCES `users` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `interviews`
--

LOCK TABLES `interviews` WRITE;
/*!40000 ALTER TABLE `interviews` DISABLE KEYS */;
INSERT INTO `interviews` VALUES (1,1,1,'Technical Round 1','2026-12-12 10:00:00.000000',45,'Online','https://meet.google.com/abc-defg-hij',NULL,'Completed','Great .NET and SQL fundamentals','Passed',3,'2026-12-03 18:20:22.545856','2026-12-03 18:20:22.608218');
/*!40000 ALTER TABLE `interviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobapplications`
--

DROP TABLE IF EXISTS `jobapplications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobapplications` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `JobId` bigint unsigned NOT NULL,
  `StudentId` bigint unsigned NOT NULL,
  `ResumeId` bigint unsigned NOT NULL,
  `CurrentStatus` enum('Applied','UnderReview','Shortlisted','InterviewScheduled','Selected','Rejected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Applied',
  `IsEligibleAtApply` tinyint(1) NOT NULL DEFAULT '1',
  `CoverNote` text COLLATE utf8mb4_unicode_ci,
  `RejectionReason` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `AppliedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_jobapplications_job_student` (`JobId`,`StudentId`),
  KEY `idx_jobapplications_student_status` (`StudentId`,`CurrentStatus`),
  KEY `idx_jobapplications_status_applied` (`CurrentStatus`,`AppliedAtUtc`),
  KEY `fk_jobapplications_resume` (`ResumeId`),
  CONSTRAINT `fk_jobapplications_job` FOREIGN KEY (`JobId`) REFERENCES `jobs` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_jobapplications_resume` FOREIGN KEY (`ResumeId`) REFERENCES `resumes` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_jobapplications_student` FOREIGN KEY (`StudentId`) REFERENCES `students` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobapplications`
--

LOCK TABLES `jobapplications` WRITE;
/*!40000 ALTER TABLE `jobapplications` DISABLE KEYS */;
INSERT INTO `jobapplications` VALUES (1,2,1,1,'Selected',1,'Excited to apply!',NULL,'2026-12-03 18:20:22.157531','2026-12-03 18:20:22.623282');
/*!40000 ALTER TABLE `jobapplications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobeligibility`
--

DROP TABLE IF EXISTS `jobeligibility`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobeligibility` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `JobId` bigint unsigned NOT NULL,
  `MinCGPA` decimal(4,2) DEFAULT NULL,
  `IsCgpaMandatory` tinyint(1) NOT NULL DEFAULT '1',
  `MaxActiveArrears` smallint unsigned DEFAULT NULL,
  `IsArrearsMandatory` tinyint(1) NOT NULL DEFAULT '1',
  `TargetGraduationYear` smallint unsigned DEFAULT NULL,
  `IsGraduationYearMandatory` tinyint(1) NOT NULL DEFAULT '1',
  `MinExperienceMonths` smallint unsigned NOT NULL DEFAULT '0',
  `IsExperienceMandatory` tinyint(1) NOT NULL DEFAULT '0',
  `EnforceStrictEligibility` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_jobeligibility_jobid` (`JobId`),
  CONSTRAINT `fk_jobeligibility_job` FOREIGN KEY (`JobId`) REFERENCES `jobs` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_jobeligibility_cgpa` CHECK (((`MinCGPA` is null) or ((`MinCGPA` >= 0.00) and (`MinCGPA` <= 10.00))))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobeligibility`
--

LOCK TABLES `jobeligibility` WRITE;
/*!40000 ALTER TABLE `jobeligibility` DISABLE KEYS */;
INSERT INTO `jobeligibility` VALUES (1,1,7.50,1,0,1,2026,1,0,0,1,'2026-12-03 18:19:37.311305','2026-12-03 18:19:37.311305'),(2,2,7.50,1,0,1,2026,1,0,0,1,'2026-12-03 18:20:21.937338','2026-12-03 18:20:21.937338');
/*!40000 ALTER TABLE `jobeligibility` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobeligibleprograms`
--

DROP TABLE IF EXISTS `jobeligibleprograms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobeligibleprograms` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `JobId` bigint unsigned NOT NULL,
  `DepartmentId` bigint unsigned DEFAULT NULL,
  `CourseId` bigint unsigned DEFAULT NULL,
  `IsMandatory` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  KEY `idx_jobeligibleprograms_jobid` (`JobId`),
  KEY `idx_jobeligibleprograms_deptid` (`DepartmentId`),
  KEY `idx_jobeligibleprograms_courseid` (`CourseId`),
  CONSTRAINT `fk_jobeligibleprograms_course` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`Id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_jobeligibleprograms_department` FOREIGN KEY (`DepartmentId`) REFERENCES `departments` (`Id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_jobeligibleprograms_job` FOREIGN KEY (`JobId`) REFERENCES `jobs` (`Id`) ON DELETE CASCADE,
  CONSTRAINT `chk_jobeligibleprograms_target` CHECK (((`DepartmentId` is not null) or (`CourseId` is not null)))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobeligibleprograms`
--

LOCK TABLES `jobeligibleprograms` WRITE;
/*!40000 ALTER TABLE `jobeligibleprograms` DISABLE KEYS */;
INSERT INTO `jobeligibleprograms` VALUES (1,1,1,NULL,1,'2026-12-03 18:19:37.324541'),(2,2,3,NULL,1,'2026-12-03 18:20:21.937653');
/*!40000 ALTER TABLE `jobeligibleprograms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobrequiredskills`
--

DROP TABLE IF EXISTS `jobrequiredskills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobrequiredskills` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `JobId` bigint unsigned NOT NULL,
  `SkillId` bigint unsigned NOT NULL,
  `IsMandatory` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_jobrequiredskills_job_skill` (`JobId`,`SkillId`),
  KEY `idx_jobrequiredskills_skillid` (`SkillId`),
  CONSTRAINT `fk_jobrequiredskills_job` FOREIGN KEY (`JobId`) REFERENCES `jobs` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_jobrequiredskills_skill` FOREIGN KEY (`SkillId`) REFERENCES `skills` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobrequiredskills`
--

LOCK TABLES `jobrequiredskills` WRITE;
/*!40000 ALTER TABLE `jobrequiredskills` DISABLE KEYS */;
INSERT INTO `jobrequiredskills` VALUES (1,1,9,1,'2026-12-03 18:19:37.329247'),(2,2,9,1,'2026-12-03 18:20:21.938428');
/*!40000 ALTER TABLE `jobrequiredskills` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `CompanyId` bigint unsigned NOT NULL,
  `PostedByRecruiterId` bigint unsigned NOT NULL,
  `Title` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `JobType` enum('FullTime','Internship','PartTime','Contract') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'FullTime',
  `WorkMode` enum('OnSite','Hybrid','Remote') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'OnSite',
  `Location` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `SalaryMin` decimal(12,2) DEFAULT NULL,
  `SalaryMax` decimal(12,2) DEFAULT NULL,
  `Currency` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INR',
  `OpeningsCount` int unsigned NOT NULL DEFAULT '1',
  `ApplicationDeadlineUtc` datetime(6) NOT NULL,
  `Status` enum('Draft','PendingApproval','Active','Closed','Rejected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PendingApproval',
  `ModerationNotes` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ModeratedByUserId` bigint unsigned DEFAULT NULL,
  `ModeratedAtUtc` datetime(6) DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  KEY `idx_jobs_status_deadline` (`Status`,`ApplicationDeadlineUtc`),
  KEY `idx_jobs_company_status` (`CompanyId`,`Status`),
  KEY `idx_jobs_recruiter` (`PostedByRecruiterId`),
  KEY `fk_jobs_moderatedby` (`ModeratedByUserId`),
  CONSTRAINT `fk_jobs_company` FOREIGN KEY (`CompanyId`) REFERENCES `companies` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_jobs_moderatedby` FOREIGN KEY (`ModeratedByUserId`) REFERENCES `users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_jobs_recruiter` FOREIGN KEY (`PostedByRecruiterId`) REFERENCES `recruiters` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_jobs_salary` CHECK (((`SalaryMin` is null) or (`SalaryMax` is null) or (`SalaryMax` >= `SalaryMin`)))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
INSERT INTO `jobs` VALUES (1,1,1,'Junior .NET Developer','Build enterprise ASP.NET Core and React applications for campus clients.','FullTime','OnSite','Chennai',500000.00,700000.00,'INR',3,'2026-12-31 18:00:00.000000','Active','Approved for placement drive',1,'2026-12-03 12:49:37.491341','2026-12-03 18:19:37.304143','2026-12-03 18:19:37.491341'),(2,1,1,'Full-Stack Software Engineer','Develop React and ASP.NET Core modules for CampusConnect clients.','FullTime','Hybrid','Chennai',550000.00,800000.00,'INR',2,'2026-12-31 18:00:00.000000','Active','Approved',1,'2026-12-03 12:50:22.065018','2026-12-03 18:20:21.935902','2026-12-03 18:20:22.065018');
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `UserId` bigint unsigned NOT NULL,
  `Title` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `Type` enum('Application','Interview','Approval','Placement','System') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'System',
  `ReferenceType` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ReferenceId` bigint unsigned DEFAULT NULL,
  `IsRead` tinyint(1) NOT NULL DEFAULT '0',
  `ReadAtUtc` datetime(6) DEFAULT NULL,
  `EmailSent` tinyint(1) NOT NULL DEFAULT '0',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  KEY `idx_notifications_user_read` (`UserId`,`IsRead`,`CreatedAtUtc`),
  CONSTRAINT `fk_notifications_user` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (1,3,'Recruiter Account Approved','Your CampusConnect recruiter account has been approved by the Placement Admin.','Approval','Recruiters',1,0,NULL,0,'2026-12-03 15:17:09.224322'),(2,3,'Company Verification Verified','Company \"ABC Technologies 1796285652\" has been marked as Verified.','Approval','Companies',1,0,NULL,0,'2026-12-03 15:17:09.280790'),(3,2,'Academic Record Verified','Your UG academic record verification status is now: Verified.','Approval','AcademicRecords',1,0,NULL,0,'2026-12-03 15:25:15.902633'),(4,3,'Job Posting Active','Your job posting \"Junior .NET Developer\" status is now Active.','Approval','Jobs',1,0,NULL,0,'2026-12-03 18:19:37.491708'),(5,3,'Job Posting Active','Your job posting \"Full-Stack Software Engineer\" status is now Active.','Approval','Jobs',2,0,NULL,0,'2026-12-03 18:20:22.065338'),(6,3,'New Job Application','A candidate applied for \"Full-Stack Software Engineer\".','Application','JobApplications',1,0,NULL,0,'2026-12-03 18:20:22.172601'),(7,2,'Application Status: Shortlisted','Your application for \"Full-Stack Software Engineer\" is now Shortlisted.','Application','JobApplications',1,0,NULL,0,'2026-12-03 18:20:22.507147'),(8,2,'Interview Scheduled ÔÇô Round 1','Technical Round 1 for \"Full-Stack Software Engineer\" has been scheduled.','Interview','Interviews',1,0,NULL,0,'2026-12-03 18:20:22.555187'),(9,2,'Interview Updated','Your interview details/result for \"Full-Stack Software Engineer\" were updated (Status: Completed).','Interview','Interviews',1,0,NULL,0,'2026-12-03 18:20:22.608532'),(10,2,'Application Status: Selected','Your application for \"Full-Stack Software Engineer\" is now Selected.','Placement','JobApplications',1,1,'2026-12-03 13:00:05.146128',0,'2026-12-03 18:20:22.633380');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `placements`
--

DROP TABLE IF EXISTS `placements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `placements` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ApplicationId` bigint unsigned NOT NULL,
  `StudentId` bigint unsigned NOT NULL,
  `CompanyId` bigint unsigned NOT NULL,
  `JobId` bigint unsigned NOT NULL,
  `PackageOffered` decimal(12,2) DEFAULT NULL,
  `Currency` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INR',
  `OfferDate` date NOT NULL,
  `JoiningDate` date DEFAULT NULL,
  `OfferStatus` enum('Offered','Accepted','Declined','Joined') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Offered',
  `RecordedByUserId` bigint unsigned NOT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_placements_applicationid` (`ApplicationId`),
  KEY `idx_placements_student` (`StudentId`),
  KEY `idx_placements_company` (`CompanyId`),
  KEY `idx_placements_offerdate` (`OfferDate`),
  KEY `fk_placements_job` (`JobId`),
  KEY `fk_placements_recordedby` (`RecordedByUserId`),
  CONSTRAINT `fk_placements_application` FOREIGN KEY (`ApplicationId`) REFERENCES `jobapplications` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_placements_company` FOREIGN KEY (`CompanyId`) REFERENCES `companies` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_placements_job` FOREIGN KEY (`JobId`) REFERENCES `jobs` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_placements_recordedby` FOREIGN KEY (`RecordedByUserId`) REFERENCES `users` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_placements_student` FOREIGN KEY (`StudentId`) REFERENCES `students` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `placements`
--

LOCK TABLES `placements` WRITE;
/*!40000 ALTER TABLE `placements` DISABLE KEYS */;
INSERT INTO `placements` VALUES (1,1,1,1,2,720000.00,'INR','2026-12-03',NULL,'Offered',3,'2026-12-03 18:20:22.625483','2026-12-03 18:20:22.625483');
/*!40000 ALTER TABLE `placements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recruiters`
--

DROP TABLE IF EXISTS `recruiters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recruiters` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `UserId` bigint unsigned NOT NULL,
  `CompanyId` bigint unsigned NOT NULL,
  `Designation` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `OfficialEmail` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ApprovalStatus` enum('Pending','Approved','Rejected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `ApprovalNotes` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ApprovedByUserId` bigint unsigned DEFAULT NULL,
  `ApprovedAtUtc` datetime(6) DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_recruiters_userid` (`UserId`),
  UNIQUE KEY `uk_recruiters_officialemail` (`OfficialEmail`),
  KEY `idx_recruiters_company_status` (`CompanyId`,`ApprovalStatus`),
  KEY `fk_recruiters_approvedby` (`ApprovedByUserId`),
  CONSTRAINT `fk_recruiters_approvedby` FOREIGN KEY (`ApprovedByUserId`) REFERENCES `users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_recruiters_company` FOREIGN KEY (`CompanyId`) REFERENCES `companies` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_recruiters_user` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recruiters`
--

LOCK TABLES `recruiters` WRITE;
/*!40000 ALTER TABLE `recruiters` DISABLE KEYS */;
INSERT INTO `recruiters` VALUES (1,3,1,'Talent Lead','recruiter.1796285652@abctech.com','Approved','Verified via Admin API test',1,'2026-12-03 09:47:09.218205','2026-12-03 13:44:12.738895','2026-12-03 15:25:16.371835');
/*!40000 ALTER TABLE `recruiters` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `refreshtokens`
--

DROP TABLE IF EXISTS `refreshtokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `refreshtokens` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `UserId` bigint unsigned NOT NULL,
  `TokenHash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ExpiresAtUtc` datetime(6) NOT NULL,
  `RevokedAtUtc` datetime(6) DEFAULT NULL,
  `ReplacedByTokenHash` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CreatedByIp` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_refreshtokens_tokenhash` (`TokenHash`),
  KEY `idx_refreshtokens_userid_expires` (`UserId`,`ExpiresAtUtc`),
  CONSTRAINT `fk_refreshtokens_user` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `refreshtokens`
--

LOCK TABLES `refreshtokens` WRITE;
/*!40000 ALTER TABLE `refreshtokens` DISABLE KEYS */;
INSERT INTO `refreshtokens` VALUES (1,2,'793C2520EAD4A01239B25566CD03CE2ACA9E7A81225CBB8C64944B415A9DD02C','2026-12-10 08:14:12.549129','2026-12-03 08:14:12.650866','4D8258D6B3CB45D8DD66D8749D50F0A3AEE759D591BD50DAFD71098C825664FD','127.0.0.1','2026-12-03 13:44:12.554692'),(2,2,'4D8258D6B3CB45D8DD66D8749D50F0A3AEE759D591BD50DAFD71098C825664FD','2026-12-10 08:14:12.649190',NULL,NULL,'127.0.0.1','2026-12-03 13:44:12.657324'),(3,1,'31DE3060778592E49390B6CC75D4CBC0B3B32376CBB37C914EF0192CCD6407B9','2026-12-10 08:14:12.995511',NULL,NULL,'127.0.0.1','2026-12-03 13:44:12.996597'),(4,2,'1C1E0C279D7B2DA32718D3417C0DB3335D6193D7B95F031E6E423C3DE476F7B3','2026-12-10 09:30:20.183996','2026-12-03 09:30:51.950174',NULL,'::1','2026-12-03 15:00:20.200301'),(5,1,'FFD786CA0FECA74317CA6042654A2AAFAF9D7EFCA0A94D0FDADEDCBE1C96052D','2026-12-10 09:31:11.073862','2026-12-03 09:31:23.192211',NULL,'::1','2026-12-03 15:01:11.080317'),(6,1,'FE71DACF2FF333EB2584DA8FC2F0463E6695DF54950A30FECA01D4E6A473292B','2026-12-10 09:47:08.422438',NULL,NULL,'127.0.0.1','2026-12-03 15:17:08.436301'),(7,3,'A20AF8AA0795972CA4BDB9E752E755BE5E8CBD0021D0CF81B8EBBF085FA0C440','2026-12-10 09:47:09.368288',NULL,NULL,'127.0.0.1','2026-12-03 15:17:09.369316'),(8,2,'CB0E749D0650CB02A65C55EA4A7BB3E3EE0D2BB2D4BDF444B44A2BBB1883868A','2026-12-10 09:55:15.260653',NULL,NULL,'127.0.0.1','2026-12-03 15:25:15.266018'),(9,1,'321FB36A44FD6F8BA381B4BCFE9B19CA7E0B35EBD4816D09E04EF311E8D62DCF','2026-12-10 09:55:15.873584',NULL,NULL,'127.0.0.1','2026-12-03 15:25:15.874392'),(10,3,'2F5D4E19082E2AE8C9DA4DC1853549B715FA480C507CBF5C8C151A784FAFABE8','2026-12-10 09:55:16.316885',NULL,NULL,'127.0.0.1','2026-12-03 15:25:16.317806'),(11,2,'97848C9B8C1AC8AE07B4A1633C9676FD008B884A5CC3A7D6C53E093A3CF96F6F','2026-12-10 12:37:35.088895','2026-12-03 12:38:21.377993',NULL,'::1','2026-12-03 18:07:35.103783'),(12,3,'A58FE32C9D1494E69D43E1D163DD0861E87E7E17669B16EED378370FC8C0F5EB','2026-12-10 12:38:30.315469','2026-12-03 12:38:41.991867',NULL,'::1','2026-12-03 18:08:30.316424'),(13,1,'A32EA163828C143902B500BACE014F86A488A166776E5E845B6B1C660ABBFB3C','2026-12-10 12:39:28.400698','2026-12-03 12:40:00.447171',NULL,'::1','2026-12-03 18:09:28.406484'),(14,1,'F137D4DB3A0CD0EFFC0BB0FABE017F121C0CF4AA85EEFC5C523842F622C62A42','2026-12-10 12:40:28.301158','2026-12-03 12:41:02.722910',NULL,'::1','2026-12-03 18:10:28.303254'),(15,3,'9D13C7EAC76FEC3B862F6512BA731CE79B2312F30A3E354B2D831582BEC31386','2026-12-10 12:41:14.406145','2026-12-03 12:41:27.886758',NULL,'::1','2026-12-03 18:11:14.407260'),(16,2,'04EAB2E4BB7CFAEDB4E9154AC023135CDA8E59DEC4913EE7BB9D3AAF76B5EDDE','2026-12-10 12:41:30.787443','2026-12-03 12:41:59.069102',NULL,'::1','2026-12-03 18:11:30.788304'),(17,3,'FE0F3EA976432C4E7501B9C840F4E08CE576E43282B7D3B1F842ABC8F90A8F52','2026-12-10 12:49:36.845783',NULL,NULL,'127.0.0.1','2026-12-03 18:19:36.853428'),(18,1,'3812DB4A4533584CAF938F1B99E2E61D341A7A680B4BBE4B4A790D4BAFCA38BF','2026-12-10 12:49:37.450199',NULL,NULL,'127.0.0.1','2026-12-03 18:19:37.451067'),(19,2,'F63517A678D6FFC3A2D6BAA554211E178C1EEE38B2A76D1C465C10D7E2A17EED','2026-12-10 12:49:37.575334',NULL,NULL,'127.0.0.1','2026-12-03 18:19:37.576255'),(20,2,'EDE13063A063CE5DABEC0B45C8A653A12A7E56338F5F833B85E44A636C8309D1','2026-12-10 12:50:21.094833',NULL,NULL,'127.0.0.1','2026-12-03 18:20:21.099548'),(21,3,'6104F6C9DBBC8B4FCCE2C464263B1E8D6C6C0AFA8A61840EA5CF0E259CAD0609','2026-12-10 12:50:21.572324',NULL,NULL,'127.0.0.1','2026-12-03 18:20:21.574547'),(22,1,'85D84D97BC3E2F4981A485439F1BCA8D391916C721D0393C929A8B8C38EE9354','2026-12-10 12:50:22.025979',NULL,NULL,'127.0.0.1','2026-12-03 18:20:22.026885'),(23,2,'37FC378F21E0FD9A184A8D854131A41A004824B92E5AD769C1FAE53A2669F6F4','2026-12-10 12:55:31.997012','2026-12-03 13:01:04.375712',NULL,'::1','2026-12-03 18:25:32.003256'),(24,2,'04DD3EBBB901F1AE0936E79DAA9209EE4E7060856D5D22E4F8AFF8E4254732FD','2026-12-10 13:00:04.665844',NULL,NULL,'127.0.0.1','2026-12-03 18:30:04.672981'),(25,1,'84289B73319CB58055E0A6B7CB6C9A5026994C8E101A9AEE216F6E73A8105E07','2026-12-10 13:00:05.230905',NULL,NULL,'127.0.0.1','2026-12-03 18:30:05.231833'),(26,2,'1396AE86BB2926C377EE92B71D54D12CBD60E91960C1B2AE8047699FDE2E3C7D','2026-12-10 16:15:25.778013','2026-12-03 16:15:30.347915',NULL,'::1','2026-12-03 21:45:25.793294'),(27,1,'54047EC4D1B41ED290630BA8A05B59D19D7C12A529F8D5C6AA9A5C5300FA5CE4','2026-12-10 16:15:34.318331','2026-12-03 16:16:11.701497',NULL,'::1','2026-12-03 21:45:34.319314'),(28,3,'850B9CBBBF3B7B09CDE757806984AB6B9B2B14158CD4E1AA974B69B74EE32B43','2026-12-10 16:16:16.482449','2026-12-03 16:16:23.044720',NULL,'::1','2026-12-03 21:46:16.483223'),(29,1,'F17B698BB3881068899CB69CE05985B9C18217DC5A591E65AB4F5E3E406C5133','2026-12-10 16:18:48.875159','2026-12-03 16:19:39.084630',NULL,'::1','2026-12-03 21:48:48.877493'),(30,3,'E2FC9C4C3A3AAF143595956B1F76AE38539FC4C245FA30B5C53976BCA4D681D1','2026-12-10 16:19:42.492961','2026-12-03 16:19:53.746075',NULL,'::1','2026-12-03 21:49:42.494449'),(31,2,'8191B9295DD03F71664F52C9D7918C56EC00627C5FC4EBF3232B6FDD40E9AC35','2026-12-10 16:19:57.145862','2026-12-03 16:20:37.058716',NULL,'::1','2026-12-03 21:49:57.147280'),(32,2,'DFA8CDBE949DCEFEA3AB7E6018BBC0F47BF8A24278AF3DA1E53A370D8D121ABB','2026-12-10 16:22:19.328272','2026-12-03 16:31:29.545064',NULL,'::1','2026-12-03 21:52:19.330458'),(33,2,'1D4FD0E33FD6CFDF705A647290601F2651C9BB4C1A3D167353E7AA27AAFC1755','2026-12-10 16:38:17.679719','2026-12-03 16:40:39.258318',NULL,'::1','2026-12-03 22:08:17.684224'),(34,2,'599D88CB120906D79957A9DDEE2F06D8487B0AAA512D95024CE8D7A42F317245','2026-12-10 16:40:49.937111','2026-12-03 16:40:54.184668',NULL,'::1','2026-12-03 22:10:49.940249'),(35,2,'7CC6D5FDC46AED6FC7A370B8C5F4B5F1BA18AE8BE46480E152DC9B59AF3A60D6','2026-12-10 16:41:19.503257','2026-12-03 16:45:01.969090',NULL,'::1','2026-12-03 22:11:19.506960'),(36,2,'2AF7F29319C4BB96CED9349B2F39C34B90E9ACAE37783637F035AA2BFB062CD6','2026-12-10 16:46:01.510392','2026-12-03 16:53:14.649103',NULL,'::1','2026-12-03 22:16:01.512868'),(37,1,'C1B62B2CC8C56604F6408D46875273C529DF9264DBA6803A9437CA17DB8B24E6','2026-12-10 16:53:22.943749',NULL,NULL,'::1','2026-12-03 22:23:22.947011'),(38,1,'E1707038180B9F8F6967FDA6271CF09CAEA4B2C958D009B9004EE00EC9505468','2026-12-11 04:30:18.673959','2026-12-04 04:30:38.156582',NULL,'::1','2026-12-04 10:00:18.683081'),(39,2,'279B744FF8B33FE931BEA362A76DB61135769291374C006DB115C39526DCE471','2026-12-11 04:30:43.705751','2026-12-04 04:32:06.556699',NULL,'::1','2026-12-04 10:00:43.706513');
/*!40000 ALTER TABLE `refreshtokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resumes`
--

DROP TABLE IF EXISTS `resumes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resumes` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `StudentId` bigint unsigned NOT NULL,
  `Title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `OriginalFileName` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `StoredFileName` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `StoragePath` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ContentType` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'application/pdf',
  `FileSizeBytes` bigint unsigned NOT NULL,
  `VersionNumber` int unsigned NOT NULL DEFAULT '1',
  `IsDefault` tinyint(1) NOT NULL DEFAULT '0',
  `UploadedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_resumes_storedname` (`StoredFileName`),
  KEY `idx_resumes_student_default` (`StudentId`,`IsDefault`),
  CONSTRAINT `fk_resumes_student` FOREIGN KEY (`StudentId`) REFERENCES `students` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resumes`
--

LOCK TABLES `resumes` WRITE;
/*!40000 ALTER TABLE `resumes` DISABLE KEYS */;
INSERT INTO `resumes` VALUES (1,1,'Main Resume','cc_test_resume.pdf','ea5c98d751384d139e5bf62131861e42.pdf','C:\\CampusConnect\\backend\\CampusConnect.API\\Storage/Resumes\\ea5c98d751384d139e5bf62131861e42.pdf','application/pdf',32,1,1,'2026-12-03 15:25:16.152395'),(2,1,'Knaishka','cc_test_resume.pdf','9258f42764154e249609be6a4937f787.pdf','C:\\CampusConnect\\backend\\CampusConnect.API\\Storage/Resumes\\9258f42764154e249609be6a4937f787.pdf','application/pdf',32,2,0,'2026-12-03 18:26:00.163032');
/*!40000 ALTER TABLE `resumes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `skills`
--

DROP TABLE IF EXISTS `skills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `skills` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Category` enum('Technical','Soft') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Technical',
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_skills_name` (`Name`),
  KEY `idx_skills_category_active` (`Category`,`IsActive`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `skills`
--

LOCK TABLES `skills` WRITE;
/*!40000 ALTER TABLE `skills` DISABLE KEYS */;
INSERT INTO `skills` VALUES (1,'C#','Technical',1,'2026-12-03 13:38:10.026688'),(2,'ASP.NET Core','Technical',1,'2026-12-03 13:38:10.026688'),(3,'React','Technical',1,'2026-12-03 13:38:10.026688'),(4,'TypeScript','Technical',1,'2026-12-03 13:38:10.026688'),(5,'MySQL','Technical',1,'2026-12-03 13:38:10.026688'),(6,'Python','Technical',1,'2026-12-03 13:38:10.026688'),(7,'Java','Technical',1,'2026-12-03 13:38:10.026688'),(8,'HTML/CSS','Technical',1,'2026-12-03 13:38:10.026688'),(9,'Communication','Soft',1,'2026-12-03 13:38:10.026688'),(10,'Problem Solving','Soft',1,'2026-12-03 13:38:10.026688');
/*!40000 ALTER TABLE `skills` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `students`
--

DROP TABLE IF EXISTS `students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `UserId` bigint unsigned NOT NULL,
  `CollegeId` bigint unsigned NOT NULL,
  `DepartmentId` bigint unsigned NOT NULL,
  `CourseId` bigint unsigned NOT NULL,
  `RegisterNumber` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `GraduationYear` smallint unsigned NOT NULL,
  `Gender` enum('Male','Female','Other','PreferNotToSay') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `DateOfBirth` date DEFAULT NULL,
  `Address` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `LinkedInUrl` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `GitHubUrl` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `PortfolioUrl` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ProfilePhotoUrl` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ExperienceMonths` smallint unsigned NOT NULL DEFAULT '0',
  `PlacementStatus` enum('Unplaced','Placed','OptedOut') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Unplaced',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_students_userid` (`UserId`),
  UNIQUE KEY `uk_students_regno` (`RegisterNumber`),
  KEY `idx_students_dept_course_year` (`DepartmentId`,`CourseId`,`GraduationYear`),
  KEY `idx_students_placement_status` (`PlacementStatus`),
  KEY `fk_students_college` (`CollegeId`),
  KEY `fk_students_course` (`CourseId`),
  CONSTRAINT `fk_students_college` FOREIGN KEY (`CollegeId`) REFERENCES `colleges` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_students_course` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_students_department` FOREIGN KEY (`DepartmentId`) REFERENCES `departments` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_students_user` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `students`
--

LOCK TABLES `students` WRITE;
/*!40000 ALTER TABLE `students` DISABLE KEYS */;
INSERT INTO `students` VALUES (1,2,1,3,4,'23CS001',2026,'Female','2004-05-15','Chennai','https://linkedin.com/in/test','https://github.com/test',NULL,'/api/v1/students/photos/f5992078318d470381d96d75e0d864eb.jpg',6,'Placed','2026-12-03 13:44:12.409936','2026-12-03 22:22:24.720939');
/*!40000 ALTER TABLE `students` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `studentskills`
--

DROP TABLE IF EXISTS `studentskills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `studentskills` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `StudentId` bigint unsigned NOT NULL,
  `SkillId` bigint unsigned NOT NULL,
  `ProficiencyLevel` enum('Beginner','Intermediate','Advanced') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Intermediate',
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_studentskills_student_skill` (`StudentId`,`SkillId`),
  KEY `idx_studentskills_skillid` (`SkillId`),
  CONSTRAINT `fk_studentskills_skill` FOREIGN KEY (`SkillId`) REFERENCES `skills` (`Id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_studentskills_student` FOREIGN KEY (`StudentId`) REFERENCES `students` (`Id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `studentskills`
--

LOCK TABLES `studentskills` WRITE;
/*!40000 ALTER TABLE `studentskills` DISABLE KEYS */;
INSERT INTO `studentskills` VALUES (1,1,9,'Advanced','2026-12-03 15:25:15.955035'),(2,1,1,'Intermediate','2026-12-03 18:08:02.756359'),(3,1,7,'Intermediate','2026-12-03 18:25:45.973612');
/*!40000 ALTER TABLE `studentskills` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `systemsettings`
--

DROP TABLE IF EXISTS `systemsettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `systemsettings` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `SettingKey` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `SettingValue` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ValueType` enum('String','Integer','Boolean','Json') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'String',
  `Description` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `UpdatedByUserId` bigint unsigned DEFAULT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_systemsettings_key` (`SettingKey`),
  KEY `fk_systemsettings_updatedby` (`UpdatedByUserId`),
  CONSTRAINT `fk_systemsettings_updatedby` FOREIGN KEY (`UpdatedByUserId`) REFERENCES `users` (`Id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `systemsettings`
--

LOCK TABLES `systemsettings` WRITE;
/*!40000 ALTER TABLE `systemsettings` DISABLE KEYS */;
INSERT INTO `systemsettings` VALUES (1,'AllowMultipleOffers','false','Boolean','Whether already placed students can continue applying to new jobs',1,'2026-12-03 18:30:10.898048'),(2,'RequireAdminJobApproval','true','Boolean','Whether recruiter job postings require Admin moderation before becoming Active',NULL,'2026-12-03 13:38:10.034230'),(3,'RequireVerifiedAcademicsForApply','false','Boolean','Whether student academic records must be Admin-verified before applying',NULL,'2026-12-03 13:38:10.034230');
/*!40000 ALTER TABLE `systemsettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `Id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `Email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `PasswordHash` varchar(512) COLLATE utf8mb4_unicode_ci NOT NULL,
  `FullName` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `PhoneNumber` varchar(25) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Role` enum('Student','Recruiter','Admin') COLLATE utf8mb4_unicode_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `EmailConfirmed` tinyint(1) NOT NULL DEFAULT '0',
  `LastLoginAtUtc` datetime(6) DEFAULT NULL,
  `PasswordResetTokenHash` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `PasswordResetExpiresAtUtc` datetime(6) DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `UpdatedAtUtc` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`Id`),
  UNIQUE KEY `uk_users_email` (`Email`),
  KEY `idx_users_role_active` (`Role`,`IsActive`),
  KEY `idx_users_reset_token` (`PasswordResetTokenHash`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'admin@campusconnect.local','AQAAAAIAAYagAAAAEHtjTYa+19EIvTLezDwDQXKr9nSe5eeqk7EG+sekqTnCdRYRR90ss3+hOLXhxEoveA==','Placement Administrator','0000000000','Admin',1,1,'2026-12-04 04:30:18.724244',NULL,NULL,'2026-12-03 13:44:10.941786','2026-12-04 10:00:18.724244'),(2,'student.1796285652@ccit.edu.in','AQAAAAIAAYagAAAAEJWLyEyRklrUqOUqyJ+HU/Lq+F6ps0lE7cJ7IQ3oGjmL/ARvC+OHtdgd4NvzNEPOIA==','Test Student','9876543210','Student',1,0,'2026-12-04 04:30:43.711056',NULL,NULL,'2026-12-03 13:44:12.408027','2026-12-04 10:00:43.711056'),(3,'recruiter.1796285652@abctech.com','AQAAAAIAAYagAAAAEPq56yXxtWluO89y/vs5hJgIAyk1hvXjPLNSA3xsCtsG3KBbY+Y7JCGILryNs8LH5g==','Test Recruiter','9876543211','Recruiter',1,0,'2026-12-03 16:19:42.503177',NULL,NULL,'2026-12-03 13:44:12.738820','2026-12-03 21:49:42.503177');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `vw_admin_companies`
--

DROP TABLE IF EXISTS `vw_admin_companies`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_companies`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_admin_companies` AS SELECT 
 1 AS `CompanyId`,
 1 AS `Name`,
 1 AS `RegistrationNumber`,
 1 AS `Website`,
 1 AS `Industry`,
 1 AS `Location`,
 1 AS `VerificationStatus`,
 1 AS `VerificationNotes`,
 1 AS `VerifiedAtUtc`,
 1 AS `RecruiterCount`,
 1 AS `JobCount`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_admin_courses`
--

DROP TABLE IF EXISTS `vw_admin_courses`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_courses`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_admin_courses` AS SELECT 
 1 AS `Id`,
 1 AS `DepartmentId`,
 1 AS `DepartmentName`,
 1 AS `Name`,
 1 AS `Code`,
 1 AS `DegreeLevel`,
 1 AS `DurationYears`,
 1 AS `IsActive`,
 1 AS `CreatedAtUtc`,
 1 AS `UpdatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_admin_dashboardstats`
--

DROP TABLE IF EXISTS `vw_admin_dashboardstats`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_dashboardstats`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_admin_dashboardstats` AS SELECT 
 1 AS `TotalStudents`,
 1 AS `RegisteredCompanies`,
 1 AS `PendingRecruiterApprovals`,
 1 AS `ActiveJobPostings`,
 1 AS `TotalApplications`,
 1 AS `TotalPlacedStudents`,
 1 AS `UnplacedStudents`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_admin_departments`
--

DROP TABLE IF EXISTS `vw_admin_departments`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_departments`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_admin_departments` AS SELECT 
 1 AS `Id`,
 1 AS `Name`,
 1 AS `Code`,
 1 AS `IsActive`,
 1 AS `CourseCount`,
 1 AS `StudentCount`,
 1 AS `CreatedAtUtc`,
 1 AS `UpdatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_admin_recruiters`
--

DROP TABLE IF EXISTS `vw_admin_recruiters`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_recruiters`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_admin_recruiters` AS SELECT 
 1 AS `RecruiterId`,
 1 AS `UserId`,
 1 AS `FullName`,
 1 AS `OfficialEmail`,
 1 AS `PhoneNumber`,
 1 AS `IsActive`,
 1 AS `Designation`,
 1 AS `ApprovalStatus`,
 1 AS `ApprovalNotes`,
 1 AS `ApprovedAtUtc`,
 1 AS `CompanyId`,
 1 AS `CompanyName`,
 1 AS `CompanyWebsite`,
 1 AS `CompanyVerificationStatus`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_admin_skills`
--

DROP TABLE IF EXISTS `vw_admin_skills`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_skills`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_admin_skills` AS SELECT 
 1 AS `Id`,
 1 AS `Name`,
 1 AS `Category`,
 1 AS `IsActive`,
 1 AS `StudentUsageCount`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_admin_students`
--

DROP TABLE IF EXISTS `vw_admin_students`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_students`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_admin_students` AS SELECT 
 1 AS `StudentId`,
 1 AS `UserId`,
 1 AS `FullName`,
 1 AS `Email`,
 1 AS `PhoneNumber`,
 1 AS `IsActive`,
 1 AS `RegisterNumber`,
 1 AS `GraduationYear`,
 1 AS `PlacementStatus`,
 1 AS `CollegeId`,
 1 AS `CollegeName`,
 1 AS `DepartmentId`,
 1 AS `DepartmentName`,
 1 AS `CourseId`,
 1 AS `CourseName`,
 1 AS `CGPA`,
 1 AS `ActiveArrears`,
 1 AS `AcademicsVerified`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_analytics_companyrecruitment`
--

DROP TABLE IF EXISTS `vw_analytics_companyrecruitment`;
/*!50001 DROP VIEW IF EXISTS `vw_analytics_companyrecruitment`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_analytics_companyrecruitment` AS SELECT 
 1 AS `CompanyId`,
 1 AS `CompanyName`,
 1 AS `TotalJobs`,
 1 AS `TotalApplications`,
 1 AS `SelectedCount`,
 1 AS `HighestPackage`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_analytics_courseplacements`
--

DROP TABLE IF EXISTS `vw_analytics_courseplacements`;
/*!50001 DROP VIEW IF EXISTS `vw_analytics_courseplacements`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_analytics_courseplacements` AS SELECT 
 1 AS `CourseId`,
 1 AS `CourseName`,
 1 AS `CourseCode`,
 1 AS `DepartmentName`,
 1 AS `TotalStudents`,
 1 AS `PlacedStudents`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_analytics_departmentplacements`
--

DROP TABLE IF EXISTS `vw_analytics_departmentplacements`;
/*!50001 DROP VIEW IF EXISTS `vw_analytics_departmentplacements`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_analytics_departmentplacements` AS SELECT 
 1 AS `DepartmentId`,
 1 AS `DepartmentName`,
 1 AS `DepartmentCode`,
 1 AS `TotalStudents`,
 1 AS `PlacedStudents`,
 1 AS `AveragePackage`,
 1 AS `HighestPackage`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_analytics_jobapplicationstats`
--

DROP TABLE IF EXISTS `vw_analytics_jobapplicationstats`;
/*!50001 DROP VIEW IF EXISTS `vw_analytics_jobapplicationstats`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_analytics_jobapplicationstats` AS SELECT 
 1 AS `JobId`,
 1 AS `JobTitle`,
 1 AS `CompanyName`,
 1 AS `JobStatus`,
 1 AS `OpeningsCount`,
 1 AS `ApplicantCount`,
 1 AS `ShortlistedCount`,
 1 AS `SelectedCount`,
 1 AS `RejectedCount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_analytics_monthlyapplications`
--

DROP TABLE IF EXISTS `vw_analytics_monthlyapplications`;
/*!50001 DROP VIEW IF EXISTS `vw_analytics_monthlyapplications`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_analytics_monthlyapplications` AS SELECT 
 1 AS `MonthKey`,
 1 AS `TotalApplications`,
 1 AS `ShortlistedCount`,
 1 AS `SelectedCount`,
 1 AS `RejectedCount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_analytics_selectionbreakdown`
--

DROP TABLE IF EXISTS `vw_analytics_selectionbreakdown`;
/*!50001 DROP VIEW IF EXISTS `vw_analytics_selectionbreakdown`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_analytics_selectionbreakdown` AS SELECT 
 1 AS `Status`,
 1 AS `Count`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_analytics_yearlytrends`
--

DROP TABLE IF EXISTS `vw_analytics_yearlytrends`;
/*!50001 DROP VIEW IF EXISTS `vw_analytics_yearlytrends`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_analytics_yearlytrends` AS SELECT 
 1 AS `GraduationYear`,
 1 AS `TotalStudents`,
 1 AS `PlacedStudents`,
 1 AS `TotalOffers`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_applications_details`
--

DROP TABLE IF EXISTS `vw_applications_details`;
/*!50001 DROP VIEW IF EXISTS `vw_applications_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_applications_details` AS SELECT 
 1 AS `ApplicationId`,
 1 AS `JobId`,
 1 AS `JobTitle`,
 1 AS `JobType`,
 1 AS `JobLocation`,
 1 AS `SalaryMax`,
 1 AS `Currency`,
 1 AS `CompanyId`,
 1 AS `CompanyName`,
 1 AS `StudentId`,
 1 AS `StudentUserId`,
 1 AS `StudentName`,
 1 AS `StudentEmail`,
 1 AS `StudentPhone`,
 1 AS `RegisterNumber`,
 1 AS `GraduationYear`,
 1 AS `DepartmentName`,
 1 AS `CourseName`,
 1 AS `CurrentCgpa`,
 1 AS `CurrentArrears`,
 1 AS `AcademicsVerified`,
 1 AS `ResumeId`,
 1 AS `ResumeTitle`,
 1 AS `ResumeFileName`,
 1 AS `ResumeVersion`,
 1 AS `CurrentStatus`,
 1 AS `IsEligibleAtApply`,
 1 AS `CoverNote`,
 1 AS `RejectionReason`,
 1 AS `AppliedAtUtc`,
 1 AS `UpdatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_auth_useraccount`
--

DROP TABLE IF EXISTS `vw_auth_useraccount`;
/*!50001 DROP VIEW IF EXISTS `vw_auth_useraccount`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_auth_useraccount` AS SELECT 
 1 AS `UserId`,
 1 AS `Email`,
 1 AS `PasswordHash`,
 1 AS `FullName`,
 1 AS `PhoneNumber`,
 1 AS `Role`,
 1 AS `IsActive`,
 1 AS `EmailConfirmed`,
 1 AS `LastLoginAtUtc`,
 1 AS `PasswordResetTokenHash`,
 1 AS `PasswordResetExpiresAtUtc`,
 1 AS `StudentId`,
 1 AS `CollegeId`,
 1 AS `DepartmentId`,
 1 AS `CourseId`,
 1 AS `GraduationYear`,
 1 AS `ProfilePhotoUrl`,
 1 AS `PlacementStatus`,
 1 AS `RecruiterId`,
 1 AS `CompanyId`,
 1 AS `RecruiterApprovalStatus`,
 1 AS `CompanyName`,
 1 AS `CompanyVerificationStatus`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_interviews_details`
--

DROP TABLE IF EXISTS `vw_interviews_details`;
/*!50001 DROP VIEW IF EXISTS `vw_interviews_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_interviews_details` AS SELECT 
 1 AS `InterviewId`,
 1 AS `ApplicationId`,
 1 AS `JobId`,
 1 AS `JobTitle`,
 1 AS `CompanyId`,
 1 AS `CompanyName`,
 1 AS `StudentId`,
 1 AS `StudentUserId`,
 1 AS `StudentName`,
 1 AS `StudentEmail`,
 1 AS `RoundNumber`,
 1 AS `RoundName`,
 1 AS `ScheduledAtUtc`,
 1 AS `DurationMinutes`,
 1 AS `Mode`,
 1 AS `MeetingLinkOrVenue`,
 1 AS `Instructions`,
 1 AS `Status`,
 1 AS `Feedback`,
 1 AS `Result`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_job_eligibleprograms`
--

DROP TABLE IF EXISTS `vw_job_eligibleprograms`;
/*!50001 DROP VIEW IF EXISTS `vw_job_eligibleprograms`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_job_eligibleprograms` AS SELECT 
 1 AS `Id`,
 1 AS `JobId`,
 1 AS `DepartmentId`,
 1 AS `DepartmentName`,
 1 AS `CourseId`,
 1 AS `CourseName`,
 1 AS `IsMandatory`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_job_requiredskills`
--

DROP TABLE IF EXISTS `vw_job_requiredskills`;
/*!50001 DROP VIEW IF EXISTS `vw_job_requiredskills`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_job_requiredskills` AS SELECT 
 1 AS `Id`,
 1 AS `JobId`,
 1 AS `SkillId`,
 1 AS `SkillName`,
 1 AS `Category`,
 1 AS `IsMandatory`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_jobs_catalog`
--

DROP TABLE IF EXISTS `vw_jobs_catalog`;
/*!50001 DROP VIEW IF EXISTS `vw_jobs_catalog`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_jobs_catalog` AS SELECT 
 1 AS `JobId`,
 1 AS `CompanyId`,
 1 AS `CompanyName`,
 1 AS `CompanyWebsite`,
 1 AS `CompanyIndustry`,
 1 AS `CompanyLocation`,
 1 AS `CompanyVerificationStatus`,
 1 AS `PostedByRecruiterId`,
 1 AS `Title`,
 1 AS `Description`,
 1 AS `JobType`,
 1 AS `WorkMode`,
 1 AS `Location`,
 1 AS `SalaryMin`,
 1 AS `SalaryMax`,
 1 AS `Currency`,
 1 AS `OpeningsCount`,
 1 AS `ApplicationDeadlineUtc`,
 1 AS `Status`,
 1 AS `ModerationNotes`,
 1 AS `ModeratedAtUtc`,
 1 AS `CreatedAtUtc`,
 1 AS `UpdatedAtUtc`,
 1 AS `MinCGPA`,
 1 AS `IsCgpaMandatory`,
 1 AS `MaxActiveArrears`,
 1 AS `IsArrearsMandatory`,
 1 AS `TargetGraduationYear`,
 1 AS `IsGraduationYearMandatory`,
 1 AS `MinExperienceMonths`,
 1 AS `IsExperienceMandatory`,
 1 AS `EnforceStrictEligibility`,
 1 AS `ApplicantCount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_master_activecolleges`
--

DROP TABLE IF EXISTS `vw_master_activecolleges`;
/*!50001 DROP VIEW IF EXISTS `vw_master_activecolleges`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_master_activecolleges` AS SELECT 
 1 AS `Id`,
 1 AS `Name`,
 1 AS `Code`,
 1 AS `City`,
 1 AS `State`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_master_activecourses`
--

DROP TABLE IF EXISTS `vw_master_activecourses`;
/*!50001 DROP VIEW IF EXISTS `vw_master_activecourses`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_master_activecourses` AS SELECT 
 1 AS `Id`,
 1 AS `DepartmentId`,
 1 AS `Name`,
 1 AS `Code`,
 1 AS `DegreeLevel`,
 1 AS `DurationYears`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_master_activedepartments`
--

DROP TABLE IF EXISTS `vw_master_activedepartments`;
/*!50001 DROP VIEW IF EXISTS `vw_master_activedepartments`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_master_activedepartments` AS SELECT 
 1 AS `Id`,
 1 AS `Name`,
 1 AS `Code`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_notifications_user`
--

DROP TABLE IF EXISTS `vw_notifications_user`;
/*!50001 DROP VIEW IF EXISTS `vw_notifications_user`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_notifications_user` AS SELECT 
 1 AS `Id`,
 1 AS `UserId`,
 1 AS `Title`,
 1 AS `Message`,
 1 AS `Type`,
 1 AS `ReferenceType`,
 1 AS `ReferenceId`,
 1 AS `IsRead`,
 1 AS `ReadAtUtc`,
 1 AS `EmailSent`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_placements_details`
--

DROP TABLE IF EXISTS `vw_placements_details`;
/*!50001 DROP VIEW IF EXISTS `vw_placements_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_placements_details` AS SELECT 
 1 AS `PlacementId`,
 1 AS `ApplicationId`,
 1 AS `StudentId`,
 1 AS `StudentUserId`,
 1 AS `StudentName`,
 1 AS `StudentEmail`,
 1 AS `DepartmentName`,
 1 AS `CourseName`,
 1 AS `GraduationYear`,
 1 AS `CompanyId`,
 1 AS `CompanyName`,
 1 AS `JobId`,
 1 AS `JobTitle`,
 1 AS `PackageOffered`,
 1 AS `Currency`,
 1 AS `OfferDate`,
 1 AS `JoiningDate`,
 1 AS `OfferStatus`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_recruiter_companyprofile`
--

DROP TABLE IF EXISTS `vw_recruiter_companyprofile`;
/*!50001 DROP VIEW IF EXISTS `vw_recruiter_companyprofile`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_recruiter_companyprofile` AS SELECT 
 1 AS `RecruiterId`,
 1 AS `UserId`,
 1 AS `RecruiterName`,
 1 AS `OfficialEmail`,
 1 AS `PhoneNumber`,
 1 AS `Designation`,
 1 AS `ApprovalStatus`,
 1 AS `CompanyId`,
 1 AS `CompanyName`,
 1 AS `RegistrationNumber`,
 1 AS `Website`,
 1 AS `Industry`,
 1 AS `Location`,
 1 AS `Description`,
 1 AS `VerificationStatus`,
 1 AS `VerificationNotes`,
 1 AS `UpdatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_student_academicrecords`
--

DROP TABLE IF EXISTS `vw_student_academicrecords`;
/*!50001 DROP VIEW IF EXISTS `vw_student_academicrecords`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_student_academicrecords` AS SELECT 
 1 AS `Id`,
 1 AS `StudentId`,
 1 AS `UserId`,
 1 AS `QualificationLevel`,
 1 AS `InstitutionName`,
 1 AS `BoardOrUniversity`,
 1 AS `CGPA`,
 1 AS `Percentage`,
 1 AS `ActiveArrears`,
 1 AS `TotalBacklogsHistory`,
 1 AS `PassingYear`,
 1 AS `IsCurrent`,
 1 AS `IsVerified`,
 1 AS `VerifiedAtUtc`,
 1 AS `UpdatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_student_profile`
--

DROP TABLE IF EXISTS `vw_student_profile`;
/*!50001 DROP VIEW IF EXISTS `vw_student_profile`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_student_profile` AS SELECT 
 1 AS `StudentId`,
 1 AS `UserId`,
 1 AS `FullName`,
 1 AS `Email`,
 1 AS `PhoneNumber`,
 1 AS `CollegeId`,
 1 AS `CollegeName`,
 1 AS `DepartmentId`,
 1 AS `DepartmentName`,
 1 AS `CourseId`,
 1 AS `CourseName`,
 1 AS `RegisterNumber`,
 1 AS `GraduationYear`,
 1 AS `Gender`,
 1 AS `DateOfBirth`,
 1 AS `Address`,
 1 AS `LinkedInUrl`,
 1 AS `GitHubUrl`,
 1 AS `PortfolioUrl`,
 1 AS `ProfilePhotoUrl`,
 1 AS `ExperienceMonths`,
 1 AS `PlacementStatus`,
 1 AS `CreatedAtUtc`,
 1 AS `UpdatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_student_resumes`
--

DROP TABLE IF EXISTS `vw_student_resumes`;
/*!50001 DROP VIEW IF EXISTS `vw_student_resumes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_student_resumes` AS SELECT 
 1 AS `Id`,
 1 AS `StudentId`,
 1 AS `UserId`,
 1 AS `Title`,
 1 AS `OriginalFileName`,
 1 AS `StoredFileName`,
 1 AS `StoragePath`,
 1 AS `ContentType`,
 1 AS `FileSizeBytes`,
 1 AS `VersionNumber`,
 1 AS `IsDefault`,
 1 AS `UploadedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_student_skills`
--

DROP TABLE IF EXISTS `vw_student_skills`;
/*!50001 DROP VIEW IF EXISTS `vw_student_skills`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_student_skills` AS SELECT 
 1 AS `Id`,
 1 AS `StudentId`,
 1 AS `UserId`,
 1 AS `SkillId`,
 1 AS `SkillName`,
 1 AS `Category`,
 1 AS `ProficiencyLevel`,
 1 AS `CreatedAtUtc`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'campusconnect'
--

--
-- Dumping routines for database 'campusconnect'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetApplications` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetApplications`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetCompanies` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetCompanies`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetCourses` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetCourses`()
BEGIN
    SELECT * FROM `vw_Admin_Courses` ORDER BY `DepartmentName`, `Name`;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetDashboardStats` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetDashboardStats`()
BEGIN
    SELECT * FROM `vw_Admin_DashboardStats` LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetDepartments` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetDepartments`()
BEGIN
    SELECT * FROM `vw_Admin_Departments` ORDER BY `Name`;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetInterviews` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetInterviews`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetJobs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetJobs`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetPlacementAnalytics` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetPlacementAnalytics`()
BEGIN
    SELECT * FROM `vw_Analytics_DepartmentPlacements` ORDER BY `DepartmentName`;
    SELECT * FROM `vw_Analytics_CoursePlacements` ORDER BY `DepartmentName`, `CourseName`;
    SELECT * FROM `vw_Analytics_CompanyRecruitment` ORDER BY `SelectedCount` DESC, `TotalApplications` DESC;
    SELECT * FROM `vw_Analytics_MonthlyApplications` ORDER BY `MonthKey` ASC;
    SELECT * FROM `vw_Analytics_YearlyTrends` ORDER BY `GraduationYear` ASC;
    SELECT * FROM `vw_Analytics_SelectionBreakdown`;
    SELECT * FROM `vw_Analytics_JobApplicationStats` ORDER BY `ApplicantCount` DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetPlacementExportData` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetPlacementExportData`()
BEGIN
    SELECT * FROM `vw_Admin_DashboardStats` LIMIT 1;
    SELECT * FROM `vw_Analytics_DepartmentPlacements` ORDER BY `DepartmentName`;
    SELECT * FROM `vw_Placements_Details` ORDER BY `OfferDate` DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetPlacements` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetPlacements`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetRecruiters` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetRecruiters`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetSkills` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetSkills`()
BEGIN
    SELECT * FROM `vw_Admin_Skills` ORDER BY `Category`, `Name`;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetStudentAcademicRecords` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetStudentAcademicRecords`(
    IN p_StudentId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Student_AcademicRecords`
    WHERE `StudentId` = p_StudentId
    ORDER BY FIELD(`QualificationLevel`, 'PG', 'UG', 'Diploma', 'Class12', 'Class10');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetStudents` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetStudents`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_GetSystemSettings` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_GetSystemSettings`()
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_ModerateJob` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_ModerateJob`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_SaveCourse` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_SaveCourse`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_SaveDepartment` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_SaveDepartment`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_SaveSkill` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_SaveSkill`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_ToggleUserActive` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_ToggleUserActive`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_UpdateCompanyVerification` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_UpdateCompanyVerification`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_UpdateRecruiterApproval` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_UpdateRecruiterApproval`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_UpdateSystemSetting` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_UpdateSystemSetting`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Admin_VerifyAcademicRecord` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Admin_VerifyAcademicRecord`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Applications_Create` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Applications_Create`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Applications_GetDetail` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Applications_GetDetail`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_GetRefreshToken` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_GetRefreshToken`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_GetUserById` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_GetUserById`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Auth_UserAccount`
    WHERE `UserId` = p_UserId
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_GetUserForLogin` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_GetUserForLogin`(
    IN p_Email VARCHAR(255)
)
BEGIN
    SELECT *
    FROM `vw_Auth_UserAccount`
    WHERE LOWER(`Email`) = LOWER(TRIM(p_Email))
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_RegisterRecruiter` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_RegisterRecruiter`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_RegisterStudent` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_RegisterStudent`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_ResetPassword` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_ResetPassword`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_RevokeAllUserTokens` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_RevokeAllUserTokens`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    UPDATE `refreshtokens`
    SET `RevokedAtUtc` = UTC_TIMESTAMP(6)
    WHERE `UserId` = p_UserId AND `RevokedAtUtc` IS NULL;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'USER_LOGOUT', 'Users', CAST(p_UserId AS CHAR), 'Refresh tokens revoked', p_IpAddress);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_RevokeRefreshToken` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_RevokeRefreshToken`(
    IN p_TokenHash VARCHAR(255),
    IN p_ReplacedByTokenHash VARCHAR(255)
)
BEGIN
    UPDATE `refreshtokens`
    SET
        `RevokedAtUtc` = UTC_TIMESTAMP(6),
        `ReplacedByTokenHash` = p_ReplacedByTokenHash
    WHERE `TokenHash` = p_TokenHash AND `RevokedAtUtc` IS NULL;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_SaveRefreshToken` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_SaveRefreshToken`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_TokenHash VARCHAR(255),
    IN p_ExpiresAtUtc DATETIME(6),
    IN p_CreatedByIp VARCHAR(45)
)
BEGIN
    INSERT INTO `refreshtokens` (`UserId`, `TokenHash`, `ExpiresAtUtc`, `CreatedByIp`)
    VALUES (p_UserId, p_TokenHash, p_ExpiresAtUtc, p_CreatedByIp);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_SeedAdminUser` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_SeedAdminUser`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_SetPasswordResetToken` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_SetPasswordResetToken`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Auth_UpdateLastLogin` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Auth_UpdateLastLogin`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_IpAddress VARCHAR(45)
)
BEGIN
    UPDATE `users`
    SET `LastLoginAtUtc` = UTC_TIMESTAMP(6)
    WHERE `Id` = p_UserId;

    INSERT INTO `auditlogs` (`ActorUserId`, `Action`, `EntityName`, `EntityId`, `Details`, `IpAddress`)
    VALUES (p_UserId, 'USER_LOGIN', 'Users', CAST(p_UserId AS CHAR), 'Successful login', p_IpAddress);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Eligibility_GetContext` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Eligibility_GetContext`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Interviews_Schedule` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Interviews_Schedule`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Interviews_Update` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Interviews_Update`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Jobs_GetDetail` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Jobs_GetDetail`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Master_GetJobMetadataLookups` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Master_GetJobMetadataLookups`()
BEGIN
    SELECT * FROM `vw_Master_ActiveDepartments`;
    SELECT * FROM `vw_Master_ActiveCourses`;
    SELECT `Id`, `Name`, CAST(`Category` AS CHAR) AS `Category`
    FROM `skills`
    WHERE `IsActive` = 1
    ORDER BY `Category`, `Name`;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Master_GetRegistrationOptions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Master_GetRegistrationOptions`()
BEGIN
    SELECT * FROM `vw_Master_ActiveColleges`;
    SELECT * FROM `vw_Master_ActiveDepartments`;
    SELECT * FROM `vw_Master_ActiveCourses`;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Notifications_GetMy` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Notifications_GetMy`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Notifications_MarkAllRead` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Notifications_MarkAllRead`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    UPDATE `notifications`
    SET `IsRead` = 1, `ReadAtUtc` = UTC_TIMESTAMP(6)
    WHERE `UserId` = p_UserId AND `IsRead` = 0;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Notifications_MarkRead` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Notifications_MarkRead`(
    IN p_UserId BIGINT UNSIGNED,
    IN p_NotificationId BIGINT UNSIGNED
)
BEGIN
    UPDATE `notifications`
    SET `IsRead` = 1, `ReadAtUtc` = UTC_TIMESTAMP(6)
    WHERE `Id` = p_NotificationId AND `UserId` = p_UserId AND `IsRead` = 0;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_CloseJob` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_CloseJob`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_GetApplications` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_GetApplications`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_GetCompanyProfile` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_GetCompanyProfile`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Recruiter_CompanyProfile` WHERE `UserId` = p_UserId LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_GetDashboardStats` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_GetDashboardStats`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_GetInterviews` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_GetInterviews`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_GetJobs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_GetJobs`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_GetResumeForApplication` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_GetResumeForApplication`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_SaveJob` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_SaveJob`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_UpdateApplicationStatus` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_UpdateApplicationStatus`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Recruiter_UpdateCompanyProfile` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Recruiter_UpdateCompanyProfile`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_AddResume` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_AddResume`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_AddSkill` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_AddSkill`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_BrowseJobs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_BrowseJobs`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_DeleteResume` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_DeleteResume`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetAcademicRecords` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetAcademicRecords`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Student_AcademicRecords`
    WHERE `UserId` = p_UserId
    ORDER BY FIELD(`QualificationLevel`, 'PG', 'UG', 'Diploma', 'Class12', 'Class10');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetApplications` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetApplications`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetDashboardStats` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetDashboardStats`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetInterviews` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetInterviews`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Interviews_Details`
    WHERE `StudentUserId` = p_UserId
    ORDER BY `ScheduledAtUtc` ASC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetPlacements` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetPlacements`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Placements_Details`
    WHERE `StudentUserId` = p_UserId
    ORDER BY `OfferDate` DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetProfile` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetProfile`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Student_Profile` WHERE `UserId` = p_UserId LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetResumeForDownload` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetResumeForDownload`(
    IN p_ResumeId BIGINT UNSIGNED
)
BEGIN
    SELECT * FROM `vw_Student_Resumes` WHERE `Id` = p_ResumeId LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetResumes` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetResumes`(
    IN p_UserId BIGINT UNSIGNED
)
BEGIN
    SELECT *
    FROM `vw_Student_Resumes`
    WHERE `UserId` = p_UserId
    ORDER BY `IsDefault` DESC, `VersionNumber` DESC, `UploadedAtUtc` DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_GetSkills` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_GetSkills`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_RemoveSkill` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_RemoveSkill`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_SaveAcademicRecord` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_SaveAcademicRecord`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_SetDefaultResume` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_SetDefaultResume`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_UpdateProfile` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_UpdateProfile`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_Student_UpdateProfilePhoto` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_Student_UpdateProfilePhoto`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_System_HealthCheck` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_System_HealthCheck`()
BEGIN
    SELECT
        1 AS `IsConnected`,
        DATABASE() AS `DatabaseName`,
        (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()) AS `TableCount`,
        UTC_TIMESTAMP(6) AS `ServerUtcTime`;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `campusconnect`
--

USE `campusconnect`;

--
-- Final view structure for view `vw_admin_companies`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_companies`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_companies` AS select `comp`.`Id` AS `CompanyId`,`comp`.`Name` AS `Name`,`comp`.`RegistrationNumber` AS `RegistrationNumber`,`comp`.`Website` AS `Website`,`comp`.`Industry` AS `Industry`,`comp`.`Location` AS `Location`,cast(`comp`.`VerificationStatus` as char charset cp850) AS `VerificationStatus`,`comp`.`VerificationNotes` AS `VerificationNotes`,`comp`.`VerifiedAtUtc` AS `VerifiedAtUtc`,(select count(0) from `recruiters` `r` where (`r`.`CompanyId` = `comp`.`Id`)) AS `RecruiterCount`,(select count(0) from `jobs` `j` where (`j`.`CompanyId` = `comp`.`Id`)) AS `JobCount`,`comp`.`CreatedAtUtc` AS `CreatedAtUtc` from `companies` `comp` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_admin_courses`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_courses`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_courses` AS select `c`.`Id` AS `Id`,`c`.`DepartmentId` AS `DepartmentId`,`d`.`Name` AS `DepartmentName`,`c`.`Name` AS `Name`,`c`.`Code` AS `Code`,cast(`c`.`DegreeLevel` as char charset cp850) AS `DegreeLevel`,`c`.`DurationYears` AS `DurationYears`,`c`.`IsActive` AS `IsActive`,`c`.`CreatedAtUtc` AS `CreatedAtUtc`,`c`.`UpdatedAtUtc` AS `UpdatedAtUtc` from (`courses` `c` join `departments` `d` on((`d`.`Id` = `c`.`DepartmentId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_admin_dashboardstats`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_dashboardstats`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_dashboardstats` AS select (select count(0) from (`students` `s` join `users` `u` on((`u`.`Id` = `s`.`UserId`)))) AS `TotalStudents`,(select count(0) from `companies`) AS `RegisteredCompanies`,(select count(0) from `recruiters` where (`recruiters`.`ApprovalStatus` = 'Pending')) AS `PendingRecruiterApprovals`,(select count(0) from `jobs` where (`jobs`.`Status` = 'Active')) AS `ActiveJobPostings`,(select count(0) from `jobapplications`) AS `TotalApplications`,(select count(0) from `students` where (`students`.`PlacementStatus` = 'Placed')) AS `TotalPlacedStudents`,(select count(0) from `students` where (`students`.`PlacementStatus` = 'Unplaced')) AS `UnplacedStudents` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_admin_departments`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_departments`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_departments` AS select `d`.`Id` AS `Id`,`d`.`Name` AS `Name`,`d`.`Code` AS `Code`,`d`.`IsActive` AS `IsActive`,(select count(0) from `courses` `c` where (`c`.`DepartmentId` = `d`.`Id`)) AS `CourseCount`,(select count(0) from `students` `s` where (`s`.`DepartmentId` = `d`.`Id`)) AS `StudentCount`,`d`.`CreatedAtUtc` AS `CreatedAtUtc`,`d`.`UpdatedAtUtc` AS `UpdatedAtUtc` from `departments` `d` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_admin_recruiters`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_recruiters`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_recruiters` AS select `r`.`Id` AS `RecruiterId`,`u`.`Id` AS `UserId`,`u`.`FullName` AS `FullName`,`r`.`OfficialEmail` AS `OfficialEmail`,`u`.`PhoneNumber` AS `PhoneNumber`,`u`.`IsActive` AS `IsActive`,`r`.`Designation` AS `Designation`,cast(`r`.`ApprovalStatus` as char charset cp850) AS `ApprovalStatus`,`r`.`ApprovalNotes` AS `ApprovalNotes`,`r`.`ApprovedAtUtc` AS `ApprovedAtUtc`,`comp`.`Id` AS `CompanyId`,`comp`.`Name` AS `CompanyName`,`comp`.`Website` AS `CompanyWebsite`,cast(`comp`.`VerificationStatus` as char charset cp850) AS `CompanyVerificationStatus`,`r`.`CreatedAtUtc` AS `CreatedAtUtc` from ((`recruiters` `r` join `users` `u` on((`u`.`Id` = `r`.`UserId`))) join `companies` `comp` on((`comp`.`Id` = `r`.`CompanyId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_admin_skills`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_skills`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_skills` AS select `sk`.`Id` AS `Id`,`sk`.`Name` AS `Name`,cast(`sk`.`Category` as char charset cp850) AS `Category`,`sk`.`IsActive` AS `IsActive`,(select count(0) from `studentskills` `ss` where (`ss`.`SkillId` = `sk`.`Id`)) AS `StudentUsageCount`,`sk`.`CreatedAtUtc` AS `CreatedAtUtc` from `skills` `sk` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_admin_students`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_students`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_students` AS select `s`.`Id` AS `StudentId`,`u`.`Id` AS `UserId`,`u`.`FullName` AS `FullName`,`u`.`Email` AS `Email`,`u`.`PhoneNumber` AS `PhoneNumber`,`u`.`IsActive` AS `IsActive`,`s`.`RegisterNumber` AS `RegisterNumber`,`s`.`GraduationYear` AS `GraduationYear`,cast(`s`.`PlacementStatus` as char charset cp850) AS `PlacementStatus`,`c`.`Id` AS `CollegeId`,`c`.`Name` AS `CollegeName`,`d`.`Id` AS `DepartmentId`,`d`.`Name` AS `DepartmentName`,`cr`.`Id` AS `CourseId`,`cr`.`Name` AS `CourseName`,`ar`.`CGPA` AS `CGPA`,`ar`.`ActiveArrears` AS `ActiveArrears`,coalesce(`ar`.`IsVerified`,0) AS `AcademicsVerified`,`u`.`CreatedAtUtc` AS `CreatedAtUtc` from (((((`students` `s` join `users` `u` on((`u`.`Id` = `s`.`UserId`))) join `colleges` `c` on((`c`.`Id` = `s`.`CollegeId`))) join `departments` `d` on((`d`.`Id` = `s`.`DepartmentId`))) join `courses` `cr` on((`cr`.`Id` = `s`.`CourseId`))) left join `academicrecords` `ar` on(((`ar`.`StudentId` = `s`.`Id`) and (`ar`.`IsCurrent` = 1)))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_analytics_companyrecruitment`
--

/*!50001 DROP VIEW IF EXISTS `vw_analytics_companyrecruitment`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_analytics_companyrecruitment` AS select `comp`.`Id` AS `CompanyId`,`comp`.`Name` AS `CompanyName`,count(distinct `j`.`Id`) AS `TotalJobs`,count(distinct `ja`.`Id`) AS `TotalApplications`,count(distinct `p`.`Id`) AS `SelectedCount`,coalesce(max(`p`.`PackageOffered`),0) AS `HighestPackage` from (((`companies` `comp` left join `jobs` `j` on((`j`.`CompanyId` = `comp`.`Id`))) left join `jobapplications` `ja` on((`ja`.`JobId` = `j`.`Id`))) left join `placements` `p` on((`p`.`CompanyId` = `comp`.`Id`))) group by `comp`.`Id`,`comp`.`Name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_analytics_courseplacements`
--

/*!50001 DROP VIEW IF EXISTS `vw_analytics_courseplacements`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_analytics_courseplacements` AS select `c`.`Id` AS `CourseId`,`c`.`Name` AS `CourseName`,`c`.`Code` AS `CourseCode`,`d`.`Name` AS `DepartmentName`,count(distinct `s`.`Id`) AS `TotalStudents`,count(distinct (case when (`s`.`PlacementStatus` = 'Placed') then `s`.`Id` end)) AS `PlacedStudents` from ((`courses` `c` join `departments` `d` on((`d`.`Id` = `c`.`DepartmentId`))) left join `students` `s` on((`s`.`CourseId` = `c`.`Id`))) group by `c`.`Id`,`c`.`Name`,`c`.`Code`,`d`.`Name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_analytics_departmentplacements`
--

/*!50001 DROP VIEW IF EXISTS `vw_analytics_departmentplacements`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_analytics_departmentplacements` AS select `d`.`Id` AS `DepartmentId`,`d`.`Name` AS `DepartmentName`,`d`.`Code` AS `DepartmentCode`,count(distinct `s`.`Id`) AS `TotalStudents`,count(distinct (case when (`s`.`PlacementStatus` = 'Placed') then `s`.`Id` end)) AS `PlacedStudents`,coalesce(round(avg(`p`.`PackageOffered`),2),0) AS `AveragePackage`,coalesce(max(`p`.`PackageOffered`),0) AS `HighestPackage` from ((`departments` `d` left join `students` `s` on((`s`.`DepartmentId` = `d`.`Id`))) left join `placements` `p` on((`p`.`StudentId` = `s`.`Id`))) group by `d`.`Id`,`d`.`Name`,`d`.`Code` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_analytics_jobapplicationstats`
--

/*!50001 DROP VIEW IF EXISTS `vw_analytics_jobapplicationstats`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_analytics_jobapplicationstats` AS select `j`.`Id` AS `JobId`,`j`.`Title` AS `JobTitle`,`c`.`Name` AS `CompanyName`,cast(`j`.`Status` as char charset cp850) AS `JobStatus`,`j`.`OpeningsCount` AS `OpeningsCount`,count(`ja`.`Id`) AS `ApplicantCount`,sum((case when (`ja`.`CurrentStatus` = 'Shortlisted') then 1 else 0 end)) AS `ShortlistedCount`,sum((case when (`ja`.`CurrentStatus` = 'Selected') then 1 else 0 end)) AS `SelectedCount`,sum((case when (`ja`.`CurrentStatus` = 'Rejected') then 1 else 0 end)) AS `RejectedCount` from ((`jobs` `j` join `companies` `c` on((`c`.`Id` = `j`.`CompanyId`))) left join `jobapplications` `ja` on((`ja`.`JobId` = `j`.`Id`))) group by `j`.`Id`,`j`.`Title`,`c`.`Name`,`j`.`Status`,`j`.`OpeningsCount` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_analytics_monthlyapplications`
--

/*!50001 DROP VIEW IF EXISTS `vw_analytics_monthlyapplications`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_analytics_monthlyapplications` AS select date_format(`ja`.`AppliedAtUtc`,'%Y-%m') AS `MonthKey`,count(0) AS `TotalApplications`,sum((case when (`ja`.`CurrentStatus` = 'Shortlisted') then 1 else 0 end)) AS `ShortlistedCount`,sum((case when (`ja`.`CurrentStatus` = 'Selected') then 1 else 0 end)) AS `SelectedCount`,sum((case when (`ja`.`CurrentStatus` = 'Rejected') then 1 else 0 end)) AS `RejectedCount` from `jobapplications` `ja` group by date_format(`ja`.`AppliedAtUtc`,'%Y-%m') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_analytics_selectionbreakdown`
--

/*!50001 DROP VIEW IF EXISTS `vw_analytics_selectionbreakdown`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_analytics_selectionbreakdown` AS select cast(`ja`.`CurrentStatus` as char charset cp850) AS `Status`,count(0) AS `Count` from `jobapplications` `ja` group by `ja`.`CurrentStatus` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_analytics_yearlytrends`
--

/*!50001 DROP VIEW IF EXISTS `vw_analytics_yearlytrends`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_analytics_yearlytrends` AS select `s`.`GraduationYear` AS `GraduationYear`,count(distinct `s`.`Id`) AS `TotalStudents`,count(distinct (case when (`s`.`PlacementStatus` = 'Placed') then `s`.`Id` end)) AS `PlacedStudents`,count(distinct `p`.`Id`) AS `TotalOffers` from (`students` `s` left join `placements` `p` on((`p`.`StudentId` = `s`.`Id`))) group by `s`.`GraduationYear` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_applications_details`
--

/*!50001 DROP VIEW IF EXISTS `vw_applications_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_applications_details` AS select `ja`.`Id` AS `ApplicationId`,`ja`.`JobId` AS `JobId`,`j`.`Title` AS `JobTitle`,cast(`j`.`JobType` as char charset cp850) AS `JobType`,`j`.`Location` AS `JobLocation`,`j`.`SalaryMax` AS `SalaryMax`,`j`.`Currency` AS `Currency`,`j`.`CompanyId` AS `CompanyId`,`c`.`Name` AS `CompanyName`,`ja`.`StudentId` AS `StudentId`,`s`.`UserId` AS `StudentUserId`,`u`.`FullName` AS `StudentName`,`u`.`Email` AS `StudentEmail`,`u`.`PhoneNumber` AS `StudentPhone`,`s`.`RegisterNumber` AS `RegisterNumber`,`s`.`GraduationYear` AS `GraduationYear`,`d`.`Name` AS `DepartmentName`,`cr`.`Name` AS `CourseName`,`ar`.`CGPA` AS `CurrentCgpa`,`ar`.`ActiveArrears` AS `CurrentArrears`,coalesce(`ar`.`IsVerified`,0) AS `AcademicsVerified`,`ja`.`ResumeId` AS `ResumeId`,`r`.`Title` AS `ResumeTitle`,`r`.`OriginalFileName` AS `ResumeFileName`,`r`.`VersionNumber` AS `ResumeVersion`,cast(`ja`.`CurrentStatus` as char charset cp850) AS `CurrentStatus`,`ja`.`IsEligibleAtApply` AS `IsEligibleAtApply`,`ja`.`CoverNote` AS `CoverNote`,`ja`.`RejectionReason` AS `RejectionReason`,`ja`.`AppliedAtUtc` AS `AppliedAtUtc`,`ja`.`UpdatedAtUtc` AS `UpdatedAtUtc` from ((((((((`jobapplications` `ja` join `jobs` `j` on((`j`.`Id` = `ja`.`JobId`))) join `companies` `c` on((`c`.`Id` = `j`.`CompanyId`))) join `students` `s` on((`s`.`Id` = `ja`.`StudentId`))) join `users` `u` on((`u`.`Id` = `s`.`UserId`))) join `departments` `d` on((`d`.`Id` = `s`.`DepartmentId`))) join `courses` `cr` on((`cr`.`Id` = `s`.`CourseId`))) join `resumes` `r` on((`r`.`Id` = `ja`.`ResumeId`))) left join `academicrecords` `ar` on(((`ar`.`StudentId` = `s`.`Id`) and (`ar`.`IsCurrent` = 1)))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_auth_useraccount`
--

/*!50001 DROP VIEW IF EXISTS `vw_auth_useraccount`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_auth_useraccount` AS select `u`.`Id` AS `UserId`,`u`.`Email` AS `Email`,`u`.`PasswordHash` AS `PasswordHash`,`u`.`FullName` AS `FullName`,`u`.`PhoneNumber` AS `PhoneNumber`,cast(`u`.`Role` as char charset cp850) AS `Role`,`u`.`IsActive` AS `IsActive`,`u`.`EmailConfirmed` AS `EmailConfirmed`,`u`.`LastLoginAtUtc` AS `LastLoginAtUtc`,`u`.`PasswordResetTokenHash` AS `PasswordResetTokenHash`,`u`.`PasswordResetExpiresAtUtc` AS `PasswordResetExpiresAtUtc`,`s`.`Id` AS `StudentId`,`s`.`CollegeId` AS `CollegeId`,`s`.`DepartmentId` AS `DepartmentId`,`s`.`CourseId` AS `CourseId`,`s`.`GraduationYear` AS `GraduationYear`,`s`.`ProfilePhotoUrl` AS `ProfilePhotoUrl`,cast(`s`.`PlacementStatus` as char charset cp850) AS `PlacementStatus`,`r`.`Id` AS `RecruiterId`,`r`.`CompanyId` AS `CompanyId`,cast(`r`.`ApprovalStatus` as char charset cp850) AS `RecruiterApprovalStatus`,`c`.`Name` AS `CompanyName`,cast(`c`.`VerificationStatus` as char charset cp850) AS `CompanyVerificationStatus` from (((`users` `u` left join `students` `s` on((`s`.`UserId` = `u`.`Id`))) left join `recruiters` `r` on((`r`.`UserId` = `u`.`Id`))) left join `companies` `c` on((`c`.`Id` = `r`.`CompanyId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_interviews_details`
--

/*!50001 DROP VIEW IF EXISTS `vw_interviews_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_interviews_details` AS select `i`.`Id` AS `InterviewId`,`i`.`ApplicationId` AS `ApplicationId`,`ja`.`JobId` AS `JobId`,`j`.`Title` AS `JobTitle`,`j`.`CompanyId` AS `CompanyId`,`c`.`Name` AS `CompanyName`,`ja`.`StudentId` AS `StudentId`,`s`.`UserId` AS `StudentUserId`,`u`.`FullName` AS `StudentName`,`u`.`Email` AS `StudentEmail`,`i`.`RoundNumber` AS `RoundNumber`,`i`.`RoundName` AS `RoundName`,`i`.`ScheduledAtUtc` AS `ScheduledAtUtc`,`i`.`DurationMinutes` AS `DurationMinutes`,cast(`i`.`Mode` as char charset cp850) AS `Mode`,`i`.`MeetingLinkOrVenue` AS `MeetingLinkOrVenue`,`i`.`Instructions` AS `Instructions`,cast(`i`.`Status` as char charset cp850) AS `Status`,`i`.`Feedback` AS `Feedback`,cast(`i`.`Result` as char charset cp850) AS `Result`,`i`.`CreatedAtUtc` AS `CreatedAtUtc` from (((((`interviews` `i` join `jobapplications` `ja` on((`ja`.`Id` = `i`.`ApplicationId`))) join `jobs` `j` on((`j`.`Id` = `ja`.`JobId`))) join `companies` `c` on((`c`.`Id` = `j`.`CompanyId`))) join `students` `s` on((`s`.`Id` = `ja`.`StudentId`))) join `users` `u` on((`u`.`Id` = `s`.`UserId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_job_eligibleprograms`
--

/*!50001 DROP VIEW IF EXISTS `vw_job_eligibleprograms`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_job_eligibleprograms` AS select `jep`.`Id` AS `Id`,`jep`.`JobId` AS `JobId`,`jep`.`DepartmentId` AS `DepartmentId`,`d`.`Name` AS `DepartmentName`,`jep`.`CourseId` AS `CourseId`,`cr`.`Name` AS `CourseName`,`jep`.`IsMandatory` AS `IsMandatory` from ((`jobeligibleprograms` `jep` left join `departments` `d` on((`d`.`Id` = `jep`.`DepartmentId`))) left join `courses` `cr` on((`cr`.`Id` = `jep`.`CourseId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_job_requiredskills`
--

/*!50001 DROP VIEW IF EXISTS `vw_job_requiredskills`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_job_requiredskills` AS select `jrs`.`Id` AS `Id`,`jrs`.`JobId` AS `JobId`,`jrs`.`SkillId` AS `SkillId`,`sk`.`Name` AS `SkillName`,cast(`sk`.`Category` as char charset cp850) AS `Category`,`jrs`.`IsMandatory` AS `IsMandatory` from (`jobrequiredskills` `jrs` join `skills` `sk` on((`sk`.`Id` = `jrs`.`SkillId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_jobs_catalog`
--

/*!50001 DROP VIEW IF EXISTS `vw_jobs_catalog`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_jobs_catalog` AS select `j`.`Id` AS `JobId`,`j`.`CompanyId` AS `CompanyId`,`c`.`Name` AS `CompanyName`,`c`.`Website` AS `CompanyWebsite`,`c`.`Industry` AS `CompanyIndustry`,`c`.`Location` AS `CompanyLocation`,cast(`c`.`VerificationStatus` as char charset cp850) AS `CompanyVerificationStatus`,`j`.`PostedByRecruiterId` AS `PostedByRecruiterId`,`j`.`Title` AS `Title`,`j`.`Description` AS `Description`,cast(`j`.`JobType` as char charset cp850) AS `JobType`,cast(`j`.`WorkMode` as char charset cp850) AS `WorkMode`,`j`.`Location` AS `Location`,`j`.`SalaryMin` AS `SalaryMin`,`j`.`SalaryMax` AS `SalaryMax`,`j`.`Currency` AS `Currency`,`j`.`OpeningsCount` AS `OpeningsCount`,`j`.`ApplicationDeadlineUtc` AS `ApplicationDeadlineUtc`,cast(`j`.`Status` as char charset cp850) AS `Status`,`j`.`ModerationNotes` AS `ModerationNotes`,`j`.`ModeratedAtUtc` AS `ModeratedAtUtc`,`j`.`CreatedAtUtc` AS `CreatedAtUtc`,`j`.`UpdatedAtUtc` AS `UpdatedAtUtc`,`je`.`MinCGPA` AS `MinCGPA`,`je`.`IsCgpaMandatory` AS `IsCgpaMandatory`,`je`.`MaxActiveArrears` AS `MaxActiveArrears`,`je`.`IsArrearsMandatory` AS `IsArrearsMandatory`,`je`.`TargetGraduationYear` AS `TargetGraduationYear`,`je`.`IsGraduationYearMandatory` AS `IsGraduationYearMandatory`,`je`.`MinExperienceMonths` AS `MinExperienceMonths`,`je`.`IsExperienceMandatory` AS `IsExperienceMandatory`,`je`.`EnforceStrictEligibility` AS `EnforceStrictEligibility`,(select count(0) from `jobapplications` `ja` where (`ja`.`JobId` = `j`.`Id`)) AS `ApplicantCount` from ((`jobs` `j` join `companies` `c` on((`c`.`Id` = `j`.`CompanyId`))) left join `jobeligibility` `je` on((`je`.`JobId` = `j`.`Id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_master_activecolleges`
--

/*!50001 DROP VIEW IF EXISTS `vw_master_activecolleges`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_master_activecolleges` AS select `colleges`.`Id` AS `Id`,`colleges`.`Name` AS `Name`,`colleges`.`Code` AS `Code`,`colleges`.`City` AS `City`,`colleges`.`State` AS `State` from `colleges` where (`colleges`.`IsActive` = 1) order by `colleges`.`Name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_master_activecourses`
--

/*!50001 DROP VIEW IF EXISTS `vw_master_activecourses`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_master_activecourses` AS select `c`.`Id` AS `Id`,`c`.`DepartmentId` AS `DepartmentId`,`c`.`Name` AS `Name`,`c`.`Code` AS `Code`,cast(`c`.`DegreeLevel` as char charset cp850) AS `DegreeLevel`,`c`.`DurationYears` AS `DurationYears` from (`courses` `c` join `departments` `d` on((`d`.`Id` = `c`.`DepartmentId`))) where ((`c`.`IsActive` = 1) and (`d`.`IsActive` = 1)) order by `c`.`Name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_master_activedepartments`
--

/*!50001 DROP VIEW IF EXISTS `vw_master_activedepartments`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_master_activedepartments` AS select `departments`.`Id` AS `Id`,`departments`.`Name` AS `Name`,`departments`.`Code` AS `Code` from `departments` where (`departments`.`IsActive` = 1) order by `departments`.`Name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_notifications_user`
--

/*!50001 DROP VIEW IF EXISTS `vw_notifications_user`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_notifications_user` AS select `n`.`Id` AS `Id`,`n`.`UserId` AS `UserId`,`n`.`Title` AS `Title`,`n`.`Message` AS `Message`,cast(`n`.`Type` as char charset cp850) AS `Type`,`n`.`ReferenceType` AS `ReferenceType`,`n`.`ReferenceId` AS `ReferenceId`,`n`.`IsRead` AS `IsRead`,`n`.`ReadAtUtc` AS `ReadAtUtc`,`n`.`EmailSent` AS `EmailSent`,`n`.`CreatedAtUtc` AS `CreatedAtUtc` from `notifications` `n` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_placements_details`
--

/*!50001 DROP VIEW IF EXISTS `vw_placements_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_placements_details` AS select `p`.`Id` AS `PlacementId`,`p`.`ApplicationId` AS `ApplicationId`,`p`.`StudentId` AS `StudentId`,`s`.`UserId` AS `StudentUserId`,`u`.`FullName` AS `StudentName`,`u`.`Email` AS `StudentEmail`,`d`.`Name` AS `DepartmentName`,`cr`.`Name` AS `CourseName`,`s`.`GraduationYear` AS `GraduationYear`,`p`.`CompanyId` AS `CompanyId`,`c`.`Name` AS `CompanyName`,`p`.`JobId` AS `JobId`,`j`.`Title` AS `JobTitle`,`p`.`PackageOffered` AS `PackageOffered`,`p`.`Currency` AS `Currency`,`p`.`OfferDate` AS `OfferDate`,`p`.`JoiningDate` AS `JoiningDate`,cast(`p`.`OfferStatus` as char charset cp850) AS `OfferStatus`,`p`.`CreatedAtUtc` AS `CreatedAtUtc` from ((((((`placements` `p` join `students` `s` on((`s`.`Id` = `p`.`StudentId`))) join `users` `u` on((`u`.`Id` = `s`.`UserId`))) join `departments` `d` on((`d`.`Id` = `s`.`DepartmentId`))) join `courses` `cr` on((`cr`.`Id` = `s`.`CourseId`))) join `companies` `c` on((`c`.`Id` = `p`.`CompanyId`))) join `jobs` `j` on((`j`.`Id` = `p`.`JobId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_recruiter_companyprofile`
--

/*!50001 DROP VIEW IF EXISTS `vw_recruiter_companyprofile`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_recruiter_companyprofile` AS select `r`.`Id` AS `RecruiterId`,`r`.`UserId` AS `UserId`,`u`.`FullName` AS `RecruiterName`,`r`.`OfficialEmail` AS `OfficialEmail`,`u`.`PhoneNumber` AS `PhoneNumber`,`r`.`Designation` AS `Designation`,cast(`r`.`ApprovalStatus` as char charset cp850) AS `ApprovalStatus`,`c`.`Id` AS `CompanyId`,`c`.`Name` AS `CompanyName`,`c`.`RegistrationNumber` AS `RegistrationNumber`,`c`.`Website` AS `Website`,`c`.`Industry` AS `Industry`,`c`.`Location` AS `Location`,`c`.`Description` AS `Description`,cast(`c`.`VerificationStatus` as char charset cp850) AS `VerificationStatus`,`c`.`VerificationNotes` AS `VerificationNotes`,`c`.`UpdatedAtUtc` AS `UpdatedAtUtc` from ((`recruiters` `r` join `users` `u` on((`u`.`Id` = `r`.`UserId`))) join `companies` `c` on((`c`.`Id` = `r`.`CompanyId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_student_academicrecords`
--

/*!50001 DROP VIEW IF EXISTS `vw_student_academicrecords`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_student_academicrecords` AS select `ar`.`Id` AS `Id`,`ar`.`StudentId` AS `StudentId`,`s`.`UserId` AS `UserId`,cast(`ar`.`QualificationLevel` as char charset cp850) AS `QualificationLevel`,`ar`.`InstitutionName` AS `InstitutionName`,`ar`.`BoardOrUniversity` AS `BoardOrUniversity`,`ar`.`CGPA` AS `CGPA`,`ar`.`Percentage` AS `Percentage`,`ar`.`ActiveArrears` AS `ActiveArrears`,`ar`.`TotalBacklogsHistory` AS `TotalBacklogsHistory`,`ar`.`PassingYear` AS `PassingYear`,`ar`.`IsCurrent` AS `IsCurrent`,`ar`.`IsVerified` AS `IsVerified`,`ar`.`VerifiedAtUtc` AS `VerifiedAtUtc`,`ar`.`UpdatedAtUtc` AS `UpdatedAtUtc` from (`academicrecords` `ar` join `students` `s` on((`s`.`Id` = `ar`.`StudentId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_student_profile`
--

/*!50001 DROP VIEW IF EXISTS `vw_student_profile`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_student_profile` AS select `s`.`Id` AS `StudentId`,`s`.`UserId` AS `UserId`,`u`.`FullName` AS `FullName`,`u`.`Email` AS `Email`,`u`.`PhoneNumber` AS `PhoneNumber`,`s`.`CollegeId` AS `CollegeId`,`c`.`Name` AS `CollegeName`,`s`.`DepartmentId` AS `DepartmentId`,`d`.`Name` AS `DepartmentName`,`s`.`CourseId` AS `CourseId`,`cr`.`Name` AS `CourseName`,`s`.`RegisterNumber` AS `RegisterNumber`,`s`.`GraduationYear` AS `GraduationYear`,cast(`s`.`Gender` as char charset cp850) AS `Gender`,`s`.`DateOfBirth` AS `DateOfBirth`,`s`.`Address` AS `Address`,`s`.`LinkedInUrl` AS `LinkedInUrl`,`s`.`GitHubUrl` AS `GitHubUrl`,`s`.`PortfolioUrl` AS `PortfolioUrl`,`s`.`ProfilePhotoUrl` AS `ProfilePhotoUrl`,`s`.`ExperienceMonths` AS `ExperienceMonths`,cast(`s`.`PlacementStatus` as char charset cp850) AS `PlacementStatus`,`s`.`CreatedAtUtc` AS `CreatedAtUtc`,`s`.`UpdatedAtUtc` AS `UpdatedAtUtc` from ((((`students` `s` join `users` `u` on((`u`.`Id` = `s`.`UserId`))) join `colleges` `c` on((`c`.`Id` = `s`.`CollegeId`))) join `departments` `d` on((`d`.`Id` = `s`.`DepartmentId`))) join `courses` `cr` on((`cr`.`Id` = `s`.`CourseId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_student_resumes`
--

/*!50001 DROP VIEW IF EXISTS `vw_student_resumes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_student_resumes` AS select `r`.`Id` AS `Id`,`r`.`StudentId` AS `StudentId`,`s`.`UserId` AS `UserId`,`r`.`Title` AS `Title`,`r`.`OriginalFileName` AS `OriginalFileName`,`r`.`StoredFileName` AS `StoredFileName`,`r`.`StoragePath` AS `StoragePath`,`r`.`ContentType` AS `ContentType`,`r`.`FileSizeBytes` AS `FileSizeBytes`,`r`.`VersionNumber` AS `VersionNumber`,`r`.`IsDefault` AS `IsDefault`,`r`.`UploadedAtUtc` AS `UploadedAtUtc` from (`resumes` `r` join `students` `s` on((`s`.`Id` = `r`.`StudentId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_student_skills`
--

/*!50001 DROP VIEW IF EXISTS `vw_student_skills`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_student_skills` AS select `ss`.`Id` AS `Id`,`ss`.`StudentId` AS `StudentId`,`s`.`UserId` AS `UserId`,`ss`.`SkillId` AS `SkillId`,`sk`.`Name` AS `SkillName`,cast(`sk`.`Category` as char charset cp850) AS `Category`,cast(`ss`.`ProficiencyLevel` as char charset cp850) AS `ProficiencyLevel`,`ss`.`CreatedAtUtc` AS `CreatedAtUtc` from ((`studentskills` `ss` join `students` `s` on((`s`.`Id` = `ss`.`StudentId`))) join `skills` `sk` on((`sk`.`Id` = `ss`.`SkillId`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-04 17:23:36
