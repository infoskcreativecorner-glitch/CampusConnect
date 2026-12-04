import { NavLink } from 'react-router-dom';
import { X } from 'lucide-react';
import logo from '../../assets/logo.svg';
import type { NavSection } from '../../types/navigation.types';
import { cn } from '../../utils/cn';

interface SidebarProps {
  roleLabel: string;
  sections: NavSection[];
  unreadCount?: number;
  open: boolean;
  onClose: () => void;
}

export function Sidebar({
  roleLabel,
  sections,
  unreadCount = 0,
  open,
  onClose,
}: SidebarProps) {
  return (
    <>
      {open && (
        <div
          className="fixed inset-0 z-30 bg-slate-950/40 lg:hidden"
          onClick={onClose}
          aria-hidden="true"
        />
      )}

      <aside
        className={cn(
          'fixed inset-y-0 left-0 z-40 flex h-full w-64 shrink-0 flex-col overflow-hidden bg-gradient-to-b from-[#071836] via-[#0A2044] to-[#06132B] text-slate-100 transition-transform duration-200 lg:static lg:translate-x-0',
          open ? 'translate-x-0' : '-translate-x-full',
        )}
      >
        <div className="flex h-16 items-center justify-between border-b border-white/10 px-4">
          <div className="flex items-center gap-3">
            <img src={logo} alt="CampusConnect" className="h-9 w-9 rounded-xl shadow-sm" />
            <div>
              <p className="text-sm font-bold tracking-tight text-white">CampusConnect</p>
              <p className="text-[11px] font-medium text-blue-300">{roleLabel} Portal</p>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-md p-1 text-slate-400 hover:bg-white/10 hover:text-white lg:hidden"
            aria-label="Close navigation"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <nav className="relative z-10 flex-1 space-y-5 overflow-y-auto px-3 py-4">
          {sections.map((section) => (
            <div key={section.title}>
              <p className="mb-2 px-3 text-[11px] font-semibold uppercase tracking-wider text-slate-400/90">
                {section.title}
              </p>
              <ul className="space-y-1">
                {section.items.map((item) => {
                  const Icon = item.icon;
                  const showNotificationsBadge =
                    item.label === 'Notifications' && unreadCount > 0;

                  return (
                    <li key={item.path}>
                      <NavLink
                        to={item.path}
                        onClick={onClose}
                        className={({ isActive }) =>
                          cn(
                            'flex items-center justify-between rounded-xl px-3 py-2.5 text-sm font-medium transition-all',
                            isActive
                              ? 'bg-gradient-to-r from-[#2563EB] to-[#1D4ED8] text-white shadow-md shadow-blue-950/50'
                              : 'text-slate-300 hover:translate-x-0.5 hover:bg-white/10 hover:text-white',
                          )
                        }
                      >
                        <span className="flex min-w-0 items-center gap-3">
                          <Icon className="h-4 w-4 shrink-0" />
                          <span className="truncate">{item.label}</span>
                        </span>
                        {showNotificationsBadge && (
                          <span className="ml-2 inline-flex h-5 min-w-[20px] items-center justify-center rounded-full bg-rose-500 px-1.5 text-[11px] font-bold text-white">
                            {unreadCount > 99 ? '99+' : unreadCount}
                          </span>
                        )}
                      </NavLink>
                    </li>
                  );
                })}
              </ul>
            </div>
          ))}
        </nav>

        <div className="relative border-t border-white/10 px-4 py-3.5 text-center text-xs text-slate-300">
          <div
            className="pointer-events-none absolute inset-x-0 -top-10 h-10 bg-gradient-to-t from-blue-600/15 to-transparent"
            aria-hidden="true"
          />
          <span>SK Creative Corner</span>
        </div>
      </aside>
    </>
  );
}
