-- ============================================================================
-- Views: Jobs, Eligibility, Applications, Interviews & Placements
-- ============================================================================

USE `campusconnect`;

CREATE OR REPLACE VIEW `vw_Jobs_Catalog` AS
SELECT
    j.`Id` AS `JobId`,
    j.`CompanyId`,
    c.`Name` AS `CompanyName`,
    c.`Website` AS `CompanyWebsite`,
    c.`Industry` AS `CompanyIndustry`,
    c.`Location` AS `CompanyLocation`,
    CAST(c.`VerificationStatus` AS CHAR) AS `CompanyVerificationStatus`,
    j.`PostedByRecruiterId`,
    j.`Title`,
    j.`Description`,
    CAST(j.`JobType` AS CHAR) AS `JobType`,
    CAST(j.`WorkMode` AS CHAR) AS `WorkMode`,
    j.`Location`,
    j.`SalaryMin`,
    j.`SalaryMax`,
    j.`Currency`,
    j.`OpeningsCount`,
    j.`ApplicationDeadlineUtc`,
    CAST(j.`Status` AS CHAR) AS `Status`,
    j.`ModerationNotes`,
    j.`ModeratedAtUtc`,
    j.`CreatedAtUtc`,
    j.`UpdatedAtUtc`,
    je.`MinCGPA`,
    je.`IsCgpaMandatory`,
    je.`MaxActiveArrears`,
    je.`IsArrearsMandatory`,
    je.`TargetGraduationYear`,
    je.`IsGraduationYearMandatory`,
    je.`MinExperienceMonths`,
    je.`IsExperienceMandatory`,
    je.`EnforceStrictEligibility`,
    (SELECT COUNT(*) FROM `jobapplications` ja WHERE ja.`JobId` = j.`Id`) AS `ApplicantCount`
FROM `jobs` j
INNER JOIN `companies` c ON c.`Id` = j.`CompanyId`
LEFT JOIN `jobeligibility` je ON je.`JobId` = j.`Id`;

CREATE OR REPLACE VIEW `vw_Job_EligiblePrograms` AS
SELECT
    jep.`Id`,
    jep.`JobId`,
    jep.`DepartmentId`,
    d.`Name` AS `DepartmentName`,
    jep.`CourseId`,
    cr.`Name` AS `CourseName`,
    jep.`IsMandatory`
FROM `jobeligibleprograms` jep
LEFT JOIN `departments` d ON d.`Id` = jep.`DepartmentId`
LEFT JOIN `courses` cr ON cr.`Id` = jep.`CourseId`;

CREATE OR REPLACE VIEW `vw_Job_RequiredSkills` AS
SELECT
    jrs.`Id`,
    jrs.`JobId`,
    jrs.`SkillId`,
    sk.`Name` AS `SkillName`,
    CAST(sk.`Category` AS CHAR) AS `Category`,
    jrs.`IsMandatory`
FROM `jobrequiredskills` jrs
INNER JOIN `skills` sk ON sk.`Id` = jrs.`SkillId`;

CREATE OR REPLACE VIEW `vw_Applications_Details` AS
SELECT
    ja.`Id` AS `ApplicationId`,
    ja.`JobId`,
    j.`Title` AS `JobTitle`,
    CAST(j.`JobType` AS CHAR) AS `JobType`,
    j.`Location` AS `JobLocation`,
    j.`SalaryMax`,
    j.`Currency`,
    j.`CompanyId`,
    c.`Name` AS `CompanyName`,
    ja.`StudentId`,
    s.`UserId` AS `StudentUserId`,
    u.`FullName` AS `StudentName`,
    u.`Email` AS `StudentEmail`,
    u.`PhoneNumber` AS `StudentPhone`,
    s.`RegisterNumber`,
    s.`GraduationYear`,
    d.`Name` AS `DepartmentName`,
    cr.`Name` AS `CourseName`,
    ar.`CGPA` AS `CurrentCgpa`,
    ar.`ActiveArrears` AS `CurrentArrears`,
    COALESCE(ar.`IsVerified`, 0) AS `AcademicsVerified`,
    ja.`ResumeId`,
    r.`Title` AS `ResumeTitle`,
    r.`OriginalFileName` AS `ResumeFileName`,
    r.`VersionNumber` AS `ResumeVersion`,
    CAST(ja.`CurrentStatus` AS CHAR) AS `CurrentStatus`,
    ja.`IsEligibleAtApply`,
    ja.`CoverNote`,
    ja.`RejectionReason`,
    ja.`AppliedAtUtc`,
    ja.`UpdatedAtUtc`
FROM `jobapplications` ja
INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
INNER JOIN `companies` c ON c.`Id` = j.`CompanyId`
INNER JOIN `students` s ON s.`Id` = ja.`StudentId`
INNER JOIN `users` u ON u.`Id` = s.`UserId`
INNER JOIN `departments` d ON d.`Id` = s.`DepartmentId`
INNER JOIN `courses` cr ON cr.`Id` = s.`CourseId`
INNER JOIN `resumes` r ON r.`Id` = ja.`ResumeId`
LEFT JOIN `academicrecords` ar ON ar.`StudentId` = s.`Id` AND ar.`IsCurrent` = 1;

CREATE OR REPLACE VIEW `vw_Interviews_Details` AS
SELECT
    i.`Id` AS `InterviewId`,
    i.`ApplicationId`,
    ja.`JobId`,
    j.`Title` AS `JobTitle`,
    j.`CompanyId`,
    c.`Name` AS `CompanyName`,
    ja.`StudentId`,
    s.`UserId` AS `StudentUserId`,
    u.`FullName` AS `StudentName`,
    u.`Email` AS `StudentEmail`,
    i.`RoundNumber`,
    i.`RoundName`,
    i.`ScheduledAtUtc`,
    i.`DurationMinutes`,
    CAST(i.`Mode` AS CHAR) AS `Mode`,
    i.`MeetingLinkOrVenue`,
    i.`Instructions`,
    CAST(i.`Status` AS CHAR) AS `Status`,
    i.`Feedback`,
    CAST(i.`Result` AS CHAR) AS `Result`,
    i.`CreatedAtUtc`
FROM `interviews` i
INNER JOIN `jobapplications` ja ON ja.`Id` = i.`ApplicationId`
INNER JOIN `jobs` j ON j.`Id` = ja.`JobId`
INNER JOIN `companies` c ON c.`Id` = j.`CompanyId`
INNER JOIN `students` s ON s.`Id` = ja.`StudentId`
INNER JOIN `users` u ON u.`Id` = s.`UserId`;

CREATE OR REPLACE VIEW `vw_Placements_Details` AS
SELECT
    p.`Id` AS `PlacementId`,
    p.`ApplicationId`,
    p.`StudentId`,
    s.`UserId` AS `StudentUserId`,
    u.`FullName` AS `StudentName`,
    u.`Email` AS `StudentEmail`,
    d.`Name` AS `DepartmentName`,
    cr.`Name` AS `CourseName`,
    s.`GraduationYear`,
    p.`CompanyId`,
    c.`Name` AS `CompanyName`,
    p.`JobId`,
    j.`Title` AS `JobTitle`,
    p.`PackageOffered`,
    p.`Currency`,
    p.`OfferDate`,
    p.`JoiningDate`,
    CAST(p.`OfferStatus` AS CHAR) AS `OfferStatus`,
    p.`CreatedAtUtc`
FROM `placements` p
INNER JOIN `students` s ON s.`Id` = p.`StudentId`
INNER JOIN `users` u ON u.`Id` = s.`UserId`
INNER JOIN `departments` d ON d.`Id` = s.`DepartmentId`
INNER JOIN `courses` cr ON cr.`Id` = s.`CourseId`
INNER JOIN `companies` c ON c.`Id` = p.`CompanyId`
INNER JOIN `jobs` j ON j.`Id` = p.`JobId`;
