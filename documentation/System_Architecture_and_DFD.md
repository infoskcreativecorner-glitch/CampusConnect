# CampusConnect – System Architecture, DFD & UML Use Case Diagrams

## 1. System Architecture Diagram

```mermaid
flowchart TB
    subgraph Client["Presentation Tier (React 18 + TypeScript + Vite + Tailwind)"]
        AuthUI["Auth & Registration UI"]
        StudentUI["Student Dashboard (12 Pages)"]
        RecruiterUI["Recruiter Dashboard (11 Pages)"]
        AdminUI["Admin Dashboard (14 Pages)"]
        UIReaders["Separate UI Readers (authReader, studentReader, recruiterReader, adminReader, pipelineReader, insightsReader)"]
        HTTP["Central apiClient.ts + errorHandler.ts"]
        AuthUI & StudentUI & RecruiterUI & AdminUI --> UIReaders --> HTTP
    end

    subgraph Server["Application Tier (ASP.NET Core 9 Web API)"]
        Middleware["GlobalExceptionMiddleware + RateLimiter + CORS + JWT Auth"]
        Controllers["Thin Controllers (/api/v1/*)"]
        Services["Business Services (Auth, Admin, Student, Recruiter, Eligibility, Pipeline, Insights, ReportExport)"]
        SpLayer["Dedicated SpReader.cs + Repositories"]
        Conn["DbConnectionFactory.cs"]
        Logs["AppLogger.cs (Redacted Logs/)"]
        Files["Private Resume Storage (Storage/Resumes/)"]
        Middleware --> Controllers --> Services --> SpLayer --> Conn
        Services --> Logs
        Services --> Files
    end

    subgraph Data["Data Tier (MySQL 8.4 LTS)"]
        SPs["Stored Procedures (sp_*)"]
        Views["Views (vw_*)"]
        Tables[("23 InnoDB Tables (campusconnect)")]
        SPs --> Views --> Tables
    end

    HTTP -->|"HTTPS JSON / FormData / Blob"| Middleware
    Conn -->|"MySqlConnector Parameterized CALL"| SPs
```

---

## 2. Data Flow Diagram (DFD – Level 0 & Level 1)

### Level 0 Context DFD
```mermaid
flowchart LR
    S["Student"] -->|"Profile, Academics, Resume, Job Apply"| CC(("CampusConnect Platform"))
    R["Recruiter"] -->|"Company Info, Jobs, Shortlist, Interviews, Offers"| CC
    A["Placement Admin"] -->|"Approvals, Masters, Moderation, Policies"| CC
    CC -->|"Eligibility, Status Updates, Schedules"| S
    CC -->|"Qualified Applicants, Resumes"| R
    CC -->|"Live KPIs, Recharts, Excel/PDF Reports"| A
```

### Level 1 Core Placement DFD
```mermaid
flowchart TD
    S(["Student"]) -->|"1. Register / Update Profile & Academics"| P1["1.0 Identity & Profile Management"]
    P1 -->|"Save via SPs"| DB1[("users, students, academicrecords, resumes")]
    R(["Recruiter"]) -->|"2. Register & Submit Job + Criteria"| P2["2.0 Company & Job Management"]
    A(["Admin"]) -->|"3. Approve Recruiter / Verify Company / Moderate Job"| P2
    P2 -->|"Active Jobs"| DB2[("companies, recruiters, jobs, jobeligibility")]
    S -->|"4. Browse & Check Eligibility"| P3["3.0 Smart Eligibility Engine"]
    DB1 & DB2 --> P3
    P3 -->|"Eligible: Apply with ResumeId"| P4["4.0 Application & Interview Pipeline"]
    R -->|"Shortlist / Schedule Rounds / Select"| P4
    P4 -->|"Store Status History, Interviews, Placements"| DB3[("jobapplications, interviews, placements, notifications")]
    DB1 & DB2 & DB3 --> P5["5.0 Analytics & Export Engine"]
    P5 -->|"Charts + .xlsx / .pdf"| A
```

---

## 3. UML Use Case Diagram

```mermaid
flowchart LR
    Student(("Student"))
    Recruiter(("Recruiter"))
    Admin(("Placement Admin"))

    subgraph CampusConnectSystem["CampusConnect System"]
        UC1["Register & Authenticate"]
        UC2["Manage Profile, Academics, Skills & PDF Resumes"]
        UC3["Search Jobs & Run Smart Eligibility Check"]
        UC4["Apply to Jobs & Track Status History"]
        UC5["View Interview Schedules & Placement Offers"]
        UC6["Manage Company Profile & Post Jobs"]
        UC7["Screen Candidates & Download Authorized Resumes"]
        UC8["Shortlist, Reject with Reason & Schedule Interviews"]
        UC9["Select Candidates & Issue Placement Record"]
        UC10["Approve Recruiters & Verify Companies"]
        UC11["Manage Colleges, Departments, Courses & Skills"]
        UC12["Moderate Jobs & Verify Student Academics"]
        UC13["View Recharts Analytics & Export Excel/PDF"]
        UC14["Configure Campus SystemSettings"]
    end

    Student --> UC1 & UC2 & UC3 & UC4 & UC5
    Recruiter --> UC1 & UC6 & UC7 & UC8 & UC9
    Admin --> UC1 & UC10 & UC11 & UC12 & UC13 & UC14
```
