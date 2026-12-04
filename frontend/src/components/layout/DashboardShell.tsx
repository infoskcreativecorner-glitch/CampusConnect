import { useEffect, useState, type ReactNode } from 'react';
import { insightsReader } from '../../services/insightsReader';
import type { NavSection } from '../../types/navigation.types';
import { Sidebar } from './Sidebar';
import { Topbar } from './Topbar';

interface DashboardShellProps {
  roleLabel: string;
  pageTitle: string;
  pageSubtitle?: string;
  notificationsPath: string;
  sections: NavSection[];
  children: ReactNode;
}

export function DashboardShell({
  roleLabel,
  pageTitle,
  pageSubtitle,
  notificationsPath,
  sections,
  children,
}: DashboardShellProps) {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [unreadCount, setUnreadCount] = useState(0);

  useEffect(() => {
    const controller = new AbortController();
    insightsReader
      .getMyNotifications({ pageNumber: 1, pageSize: 1 }, controller.signal)
      .then((res) => setUnreadCount(res.unreadCount))
      .catch(() => {
        // Silently ignore if notifications haven't loaded yet.
      });
    return () => controller.abort();
  }, []);

  return (
    <div className="flex h-dvh overflow-hidden bg-[#F3F6FB]">
      <Sidebar
        roleLabel={roleLabel}
        sections={sections}
        unreadCount={unreadCount}
        open={sidebarOpen}
        onClose={() => setSidebarOpen(false)}
      />
      <div className="flex min-w-0 flex-1 flex-col overflow-hidden">
        <Topbar
          title={pageTitle}
          subtitle={pageSubtitle}
          notificationsPath={notificationsPath}
          unreadCount={unreadCount}
          onMenuClick={() => setSidebarOpen(true)}
        />
        <main className="flex-1 overflow-y-auto px-3 py-4 sm:p-6">
          <div className="mx-auto max-w-7xl space-y-5 sm:space-y-6">{children}</div>
        </main>
      </div>
    </div>
  );
}
