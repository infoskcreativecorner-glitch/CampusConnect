import { Outlet } from 'react-router-dom';
import { DashboardShell } from '../components/layout/DashboardShell';
import { STUDENT_NAV_SECTIONS } from '../utils/navigationConfig';

export function StudentLayout() {
  return (
    <DashboardShell
      roleLabel="Student"
      pageTitle="Student Placement Workspace"
      pageSubtitle="Build Your Career. Achieve Your Dreams."
      notificationsPath="/student/notifications"
      sections={STUDENT_NAV_SECTIONS}
    >
      <Outlet />
    </DashboardShell>
  );
}
