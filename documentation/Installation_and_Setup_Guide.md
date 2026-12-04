# CampusConnect – Installation, Setup & Test Execution Guide

## 1. Prerequisites
- **.NET 9 SDK** (verified with `9.0.124` / `10.0.401` hosting `net9.0`)
- **Node.js 20+ & npm** (verified with `v24.19.0` & `npm 11.17.0`)
- **MySQL Server 8.4 LTS** (configured on `127.0.0.1:3308`)

---

## 2. Step 1: Provision MySQL Database (`campusconnect`)
Run the structured SQL scripts in exact order:
```powershell
& "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe" -h 127.0.0.1 -P 3308 -u root -p -e "
SOURCE C:/CampusConnect/database/01_create_database.sql;
SOURCE C:/CampusConnect/database/02_create_tables.sql;
SOURCE C:/CampusConnect/database/03_auth_schema_updates.sql;
SOURCE C:/CampusConnect/database/04_seed_initial_data.sql;
SOURCE C:/CampusConnect/database/views/vw_Auth_UserAccount.sql;
SOURCE C:/CampusConnect/database/views/vw_Master_RegistrationOptions.sql;
SOURCE C:/CampusConnect/database/views/vw_Admin.sql;
SOURCE C:/CampusConnect/database/views/vw_Student.sql;
SOURCE C:/CampusConnect/database/views/vw_Recruiter.sql;
SOURCE C:/CampusConnect/database/views/vw_Jobs_And_Pipeline.sql;
SOURCE C:/CampusConnect/database/views/vw_Analytics_And_Notifications.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_System_And_Master.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_Auth.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_Admin.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_Student.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_Recruiter.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_Jobs_And_Eligibility.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_Applications_Interviews_Placements.sql;
SOURCE C:/CampusConnect/database/stored_procedures/sp_Analytics_Notifications_Settings.sql;"
```

---

## 3. Step 2: Configure & Run Backend (`ASP.NET Core 9`)
```powershell
cd C:\CampusConnect\backend\CampusConnect.API
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=127.0.0.1;Port=3308;Database=campusconnect;User=root;Password=YOUR_MYSQL_PASSWORD;"
dotnet user-secrets set "JwtSettings:SecretKey" "YOUR_32_PLUS_CHARACTER_SECURE_JWT_SIGNING_KEY"
dotnet user-secrets set "AdminSeed:Email" "admin@campusconnect.local"
dotnet user-secrets set "AdminSeed:Password" "YOUR_ADMIN_PASSWORD"
dotnet user-secrets set "AdminSeed:FullName" "Placement Administrator"
dotnet run --launch-profile https
```
- **API Base URL:** `https://localhost:7001/api/v1` (or `http://localhost:5001/api/v1`)
- **Swagger UI:** `https://localhost:7001/swagger`
- **Health Check:** `GET https://localhost:7001/api/v1/health`

---

## 4. Step 3: Configure & Run Frontend (`React + TypeScript + Vite`)
```powershell
cd C:\CampusConnect\frontend
Copy-Item .env.example .env
npm install
npm run dev
```
- Update `VITE_API_BASE_URL` in `frontend/.env` to match your running backend profile (`https://localhost:7001/api/v1` or `http://localhost:5001/api/v1`).
- **Frontend URL:** `http://localhost:5173`

---

## 5. Step 4: Run Automated Tests
- **Backend xUnit Suite:**
  ```powershell
  cd C:\CampusConnect\backend
  dotnet test CampusConnect.Tests\CampusConnect.Tests.csproj
  ```
- **Frontend Vitest Suite:**
  ```powershell
  cd C:\CampusConnect\frontend
  npm test
  npm run build
  ```
