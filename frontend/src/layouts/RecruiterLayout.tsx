import { Outlet } from 'react-router-dom';
import { DashboardShell } from '../components/layout/DashboardShell';
import { RECRUITER_NAV_SECTIONS } from '../utils/navigationConfig';

export function RecruiterLayout() {
  return (
    <DashboardShell
      roleLabel="Recruiter"
      pageTitle="Recruiter Hiring Portal"
      pageSubtitle="Post Vacancies, Screen Talent & Schedule Interviews."
      notificationsPath="/recruiter/notifications"
      sections={RECRUITER_NAV_SECTIONS}
    >
      <Outlet />
    </DashboardShell>
  );
}
