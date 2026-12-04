import { useEffect, useState } from 'react';
import { Bell, LogOut, Menu } from 'lucide-react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../../hooks/useAuth';
import { authReader } from '../../services/authReader';
import { resolveMediaUrl } from '../../utils/mediaUrl';

interface TopbarProps {
  title: string;
  subtitle?: string;
  notificationsPath: string;
  unreadCount?: number;
  onMenuClick: () => void;
}

export function Topbar({
  title,
  subtitle = 'Connecting Students, Colleges and Recruiters.',
  notificationsPath,
  unreadCount = 0,
  onMenuClick,
}: TopbarProps) {
  const { user, clearSession } = useAuth();
  const navigate = useNavigate();
  const [imgError, setImgError] = useState(false);
  const avatarUrl = resolveMediaUrl(user?.profilePhotoUrl);

  useEffect(() => {
    setImgError(false);
  }, [avatarUrl]);

  const handleLogout = async () => {
    await authReader.logout();
    clearSession();
    navigate('/login');
  };

  const initials = (user?.fullName ?? 'U')
    .split(' ')
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase() ?? '')
    .join('');

  return (
    <header className="sticky top-0 z-20 flex h-16 items-center justify-between gap-2 border-b border-slate-200/80 bg-white/95 px-3 backdrop-blur sm:gap-4 sm:px-6">
      <div className="flex min-w-0 flex-1 items-center gap-2.5 sm:gap-3">
        <button
          type="button"
          onClick={onMenuClick}
          className="shrink-0 rounded-lg p-2 text-slate-600 hover:bg-slate-100 lg:hidden"
          aria-label="Open navigation"
        >
          <Menu className="h-5 w-5" />
        </button>
        <div className="flex min-w-0 items-center gap-3">
          <span className="hidden h-8 w-1 shrink-0 rounded-full bg-brand-600 sm:block" aria-hidden="true" />
          <div className="min-w-0">
            <h1 className="truncate text-sm font-bold tracking-tight text-slate-900 sm:text-lg">
              {title}
            </h1>
            <p className="hidden truncate text-xs text-slate-500 sm:block">{subtitle}</p>
          </div>
        </div>
      </div>

      <div className="flex shrink-0 items-center gap-2 sm:gap-3">
        <Link
          to={notificationsPath}
          className="group relative flex h-9 w-9 items-center justify-center rounded-full border border-slate-200 bg-slate-50 text-slate-600 transition-all duration-200 hover:-translate-y-0.5 hover:border-brand-300 hover:bg-brand-50 hover:text-brand-600 hover:shadow-sm"
          aria-label="View notifications"
        >
          <Bell className="h-4 w-4 transition-transform duration-200 group-hover:-rotate-6 group-hover:scale-110" />
          {unreadCount > 0 && (
            <span className="absolute -right-1 -top-1 inline-flex h-4 min-w-[16px] items-center justify-center rounded-full bg-rose-500 px-1 text-[10px] font-bold text-white">
              {unreadCount > 99 ? '99+' : unreadCount}
            </span>
          )}
        </Link>

        {user && (
          <div className="hidden items-center gap-2.5 rounded-full border border-slate-200/80 bg-slate-50/70 py-1 pl-1.5 pr-3 sm:flex">
            {avatarUrl && !imgError ? (
              <img
                src={avatarUrl}
                alt={user.fullName}
                onError={() => setImgError(true)}
                className="h-8 w-8 rounded-full object-cover ring-2 ring-brand-100 shadow-sm"
              />
            ) : (
              <div className="flex h-8 w-8 items-center justify-center rounded-full bg-gradient-to-br from-navy-900 to-brand-600 text-xs font-bold text-white shadow-sm">
                {initials}
              </div>
            )}
            <div className="text-left leading-tight">
              <p className="text-xs font-semibold text-slate-900">{user.fullName}</p>
              <p className="text-[11px] text-slate-500">{user.email}</p>
            </div>
          </div>
        )}

        <button
          type="button"
          onClick={handleLogout}
          className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 transition hover:bg-slate-50 sm:text-sm"
        >
          <LogOut className="h-4 w-4" />
          <span className="hidden sm:inline">Logout</span>
        </button>
      </div>
    </header>
  );
}
