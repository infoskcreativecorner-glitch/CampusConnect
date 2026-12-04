import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { AdminLayout } from '../layouts/AdminLayout';
import { AuthLayout } from '../layouts/AuthLayout';
import { RecruiterLayout } from '../layouts/RecruiterLayout';
import { StudentLayout } from '../layouts/StudentLayout';
import { AdminDashboardPage } from '../pages/admin/AdminDashboardPage';
import { CompanyVerificationPage } from '../pages/admin/CompanyVerificationPage';
import { CoursesPage } from '../pages/admin/CoursesPage';
import { DepartmentsPage } from '../pages/admin/DepartmentsPage';
import { InterviewMonitoringPage } from '../pages/admin/InterviewMonitoringPage';
import { ManageApplicationsPage } from '../pages/admin/ManageApplicationsPage';
import { ManageJobPostsPage } from '../pages/admin/ManageJobPostsPage';
import { ManageRecruitersPage } from '../pages/admin/ManageRecruitersPage';
import { ManageStudentsPage } from '../pages/admin/ManageStudentsPage';
import { PlacementRecordsPage } from '../pages/admin/PlacementRecordsPage';
import { ReportsAnalyticsPage } from '../pages/admin/ReportsAnalyticsPage';
import { SkillsPage } from '../pages/admin/SkillsPage';
import { SystemSettingsPage } from '../pages/admin/SystemSettingsPage';
import { ForgotPasswordPage } from '../pages/auth/ForgotPasswordPage';
import { LoginPage } from '../pages/auth/LoginPage';
import { RegisterRecruiterPage } from '../pages/auth/RegisterRecruiterPage';
import { RegisterStudentPage } from '../pages/auth/RegisterStudentPage';
import { ResetPasswordPage } from '../pages/auth/ResetPasswordPage';
import { UnauthorizedPage } from '../pages/auth/UnauthorizedPage';
import { CandidateDetailsPage } from '../pages/recruiter/CandidateDetailsPage';
import { CompanyProfilePage } from '../pages/recruiter/CompanyProfilePage';
import { ManageJobsPage } from '../pages/recruiter/ManageJobsPage';
import { PostJobPage } from '../pages/recruiter/PostJobPage';
import { RecruiterApplicationsPage } from '../pages/recruiter/RecruiterApplicationsPage';
import { RecruiterDashboardPage } from '../pages/recruiter/RecruiterDashboardPage';
import { RecruiterInterviewsPage } from '../pages/recruiter/RecruiterInterviewsPage';
import { RecruiterResumesPage } from '../pages/recruiter/RecruiterResumesPage';
import { NotificationsPage } from '../pages/shared/NotificationsPage';
import { AcademicDetailsPage } from '../pages/student/AcademicDetailsPage';
import { BrowseJobsPage } from '../pages/student/BrowseJobsPage';
import { EligibilityCheckerPage } from '../pages/student/EligibilityCheckerPage';
import { JobDetailsPage } from '../pages/student/JobDetailsPage';
import { MyApplicationsPage } from '../pages/student/MyApplicationsPage';
import { PlacementHistoryPage } from '../pages/student/PlacementHistoryPage';
import { ResumeManagementPage } from '../pages/student/ResumeManagementPage';
import { StudentDashboardPage } from '../pages/student/StudentDashboardPage';
import { StudentInterviewsPage } from '../pages/student/StudentInterviewsPage';
import { StudentProfilePage } from '../pages/student/StudentProfilePage';
import { StudentSkillsPage } from '../pages/student/StudentSkillsPage';
import { ProtectedRoute } from './ProtectedRoute';
import { RoleRoute } from './RoleRoute';

export function AppRouter() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Navigate to="/login" replace />} />
        <Route path="/unauthorized" element={<UnauthorizedPage />} />

        <Route element={<AuthLayout />}>
          <Route path="/login" element={<LoginPage />} />
          <Route path="/register/student" element={<RegisterStudentPage />} />
          <Route path="/register/recruiter" element={<RegisterRecruiterPage />} />
          <Route path="/forgot-password" element={<ForgotPasswordPage />} />
          <Route path="/reset-password" element={<ResetPasswordPage />} />
        </Route>

        <Route element={<ProtectedRoute />}>
          {/* Student Routes */}
          <Route element={<RoleRoute allowedRoles={['Student']} />}>
            <Route path="/student" element={<StudentLayout />}>
              <Route path="dashboard" element={<StudentDashboardPage />} />
              <Route path="profile" element={<StudentProfilePage />} />
              <Route path="academics" element={<AcademicDetailsPage />} />
              <Route path="skills" element={<StudentSkillsPage />} />
              <Route path="resumes" element={<ResumeManagementPage />} />
              <Route path="jobs" element={<BrowseJobsPage />} />
              <Route path="jobs/:id" element={<JobDetailsPage />} />
              <Route path="eligibility" element={<EligibilityCheckerPage />} />
              <Route path="applications" element={<MyApplicationsPage />} />
              <Route path="interviews" element={<StudentInterviewsPage />} />
              <Route path="notifications" element={<NotificationsPage />} />
              <Route path="placements" element={<PlacementHistoryPage />} />
            </Route>
          </Route>

          {/* Recruiter Routes */}
          <Route element={<RoleRoute allowedRoles={['Recruiter']} />}>
            <Route path="/recruiter" element={<RecruiterLayout />}>
              <Route path="dashboard" element={<RecruiterDashboardPage />} />
              <Route path="company" element={<CompanyProfilePage />} />
              <Route path="jobs/new" element={<PostJobPage />} />
              <Route path="jobs" element={<ManageJobsPage />} />
              <Route path="applications" element={<RecruiterApplicationsPage />} />
              <Route path="applications/:id" element={<CandidateDetailsPage />} />
              <Route path="resumes" element={<RecruiterResumesPage />} />
              <Route
                path="shortlisted"
                element={
                  <RecruiterApplicationsPage
                    title="Shortlisted Candidates"
                    subtitle="Manage shortlisted applicants and schedule interview rounds"
                    initialStatus="Shortlisted"
                  />
                }
              />
              <Route path="interviews" element={<RecruiterInterviewsPage />} />
              <Route
                path="selections"
                element={
                  <RecruiterApplicationsPage
                    title="Selection Management"
                    subtitle="Finalize offers and create verified placement records"
                    initialStatus="InterviewScheduled"
                  />
                }
              />
              <Route path="notifications" element={<NotificationsPage />} />
            </Route>
          </Route>

          {/* Admin Routes */}
          <Route element={<RoleRoute allowedRoles={['Admin']} />}>
            <Route path="/admin" element={<AdminLayout />}>
              <Route path="dashboard" element={<AdminDashboardPage />} />
              <Route path="students" element={<ManageStudentsPage />} />
              <Route path="recruiters" element={<ManageRecruitersPage />} />
              <Route path="companies" element={<CompanyVerificationPage />} />
              <Route path="departments" element={<DepartmentsPage />} />
              <Route path="courses" element={<CoursesPage />} />
              <Route path="skills" element={<SkillsPage />} />
              <Route path="jobs" element={<ManageJobPostsPage />} />
              <Route path="applications" element={<ManageApplicationsPage />} />
              <Route path="interviews" element={<InterviewMonitoringPage />} />
              <Route path="placements" element={<PlacementRecordsPage />} />
              <Route path="reports" element={<ReportsAnalyticsPage />} />
              <Route path="notifications" element={<NotificationsPage />} />
              <Route path="settings" element={<SystemSettingsPage />} />
            </Route>
          </Route>
        </Route>

        <Route path="*" element={<Navigate to="/login" replace />} />
      </Routes>
    </BrowserRouter>
  );
}
