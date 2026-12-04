# CampusConnect – Smart Campus Placement Management System

**Developed by:** SK Creative Corner  
**Tagline:** Connecting Students, Colleges and Recruiters.

## Architecture Overview

```text
CampusConnect/
├── backend/                  # ASP.NET Core 9 Web API (Clean Layered Architecture)
│   ├── CampusConnect.sln
│   └── CampusConnect.API/
│       ├── Authorization/    # Role constants & policy definitions
│       ├── Configurations/   # DI, JWT, CORS, Rate Limiting, Swagger
│       ├── Controllers/      # Thin /api/v1/* controllers
│       ├── Data/             # CampusConnectDbContext (EF Core + Pomelo MySQL)
│       ├── DTOs/             # Versioned API contracts & ApiResponse<T>
│       ├── Entities/         # Domain entities & enums
│       ├── Interfaces/       # Service & repository contracts
│       ├── Mappings/         # DTO <-> Entity mapping layer
│       ├── Middleware/       # Global exception handling
│       ├── Models/           # Strongly-typed configuration options
│       ├── Repositories/     # Generic repository & Unit of Work
│       ├── Services/         # Business logic layer
│       └── Validators/       # FluentValidation rules
├── frontend/                 # React 18 + TypeScript + Vite + Tailwind CSS
│   └── src/
│       ├── assets/           # Brand logo & static media
│       ├── components/       # common, layout, forms, tables, charts
│       ├── context/          # AuthContext & role navigation helpers
│       ├── hooks/            # Reusable hooks (useAuth)
│       ├── layouts/          # AuthLayout, StudentLayout, RecruiterLayout, AdminLayout
│       ├── pages/            # auth, student, recruiter, admin views
│       ├── routes/           # ProtectedRoute, RoleRoute, AppRouter
│       ├── services/         # Axios apiClient & feature API services
│       ├── types/            # Shared TypeScript interfaces
│       ├── utils/            # Helpers & role sidebar configurations
│       └── validations/      # Zod schemas for React Hook Form
├── database/                 # MySQL 8.4 structured SQL scripts (23 tables)
└── documentation/            # Implementation checklist & architecture docs
```

## Quick Start

### 1. Database (MySQL 8.4)
Run the scripts in `database/` against your MySQL server (`127.0.0.1:3308`).

### 2. Backend (`ASP.NET Core Web API`)
```powershell
cd backend/CampusConnect.API
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=127.0.0.1;Port=3308;Database=campusconnect;User=root;Password=YOUR_PASSWORD;"
dotnet user-secrets set "JwtSettings:SecretKey" "YOUR_32_PLUS_CHARACTER_SECRET_KEY"
dotnet run
```
Swagger UI: `https://localhost:7001/swagger`  
Health Check: `GET https://localhost:7001/api/v1/health`

### 3. Frontend (`React + TypeScript + Vite`)
```powershell
cd frontend
cp .env.example .env
npm install
npm run dev
```
App URL: `http://localhost:5173`

### 4. Automated Tests
- **Backend (xUnit):** `dotnet test backend/CampusConnect.Tests/CampusConnect.Tests.csproj` (19 tests)
- **Frontend (Vitest):** `cd frontend && npm test` (12 tests)

## Documentation
- [Master Documentation](documentation/Document.md)
- [System Architecture, DFD & UML Use Case](documentation/System_Architecture_and_DFD.md)
- [Database ER Diagram](documentation/ER_Diagram.md)
- [Software Requirements Specification (SRS)](documentation/SRS.md)
- [Project Flow & State Machines](documentation/flow.md)
- [Installation & Setup Guide](documentation/Installation_and_Setup_Guide.md)
- [Testing Plan & Test Cases](documentation/Testing_Plan.md)
- [Engineering & Security Rules](documentation/Rules.md)
- [Project Progress Tracker](documentation/Tracker.md)
