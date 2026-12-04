import { Outlet } from 'react-router-dom';
import { DashboardShell } from '../components/layout/DashboardShell';
import { ADMIN_NAV_SECTIONS } from '../utils/navigationConfig';

export function AdminLayout() {
  return (
    <DashboardShell
      roleLabel="Admin"
      pageTitle="Placement Cell Administration"
      pageSubtitle="Manage Campus Drives, Approvals & Placement Analytics."
      notificationsPath="/admin/notifications"
      sections={ADMIN_NAV_SECTIONS}
    >
      <Outlet />
    </DashboardShell>
  );
}
