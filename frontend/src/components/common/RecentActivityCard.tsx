import { Activity, ArrowRight, Bell } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { NotificationItem } from '../../types/insights.types';
import { formatRelativeTime } from '../../utils/formatDate';

interface RecentActivityCardProps {
  activities: NotificationItem[];
  viewAllTo: string;
  emptyDescription: string;
}

/** Displays a timeline card of recent notifications with empty-state fallback. */
export function RecentActivityCard({
  activities,
  viewAllTo,
  emptyDescription,
}: RecentActivityCardProps) {
  return (
    <section className="animate-fade-up flex flex-col justify-between rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm transition-shadow duration-200 hover:shadow-md lg:col-span-5">
      <div>
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <Activity className="h-5 w-5 text-brand-600" />
            <h2 className="text-base font-bold text-slate-900">Recent Activity</h2>
          </div>
          <Link
            to={viewAllTo}
            className="group inline-flex items-center gap-1 text-xs font-semibold text-brand-600 transition-colors hover:text-brand-700"
          >
            <span>View All</span>
            <ArrowRight className="h-3.5 w-3.5 transition-transform duration-200 group-hover:translate-x-0.5" />
          </Link>
        </div>

        {activities.length === 0 ? (
          <div className="mt-6 flex flex-col items-center justify-center rounded-xl border border-dashed border-slate-200 bg-slate-50/70 p-6 text-center">
            <Bell className="h-6 w-6 text-slate-400" />
            <p className="mt-2 text-sm font-medium text-slate-700">No recent activity yet</p>
            <p className="mt-1 text-xs text-slate-500">{emptyDescription}</p>
          </div>
        ) : (
          <div className="mt-5 space-y-3">
            {activities.map((item, idx) => {
              const dotStyle =
                item.type === 'Placement' || item.type === 'Application'
                  ? 'bg-emerald-500 ring-emerald-100'
                  : item.type === 'Interview'
                    ? 'bg-amber-500 ring-amber-100'
                    : 'bg-brand-600 ring-blue-100';

              return (
                <div
                  key={item.id}
                  className="relative -mx-2 flex items-start justify-between gap-3 rounded-xl px-2 py-1.5 transition-colors duration-150 hover:bg-slate-50/90"
                >
                  {idx < activities.length - 1 && (
                    <span
                      className="absolute left-[18px] top-7 h-[calc(100%-6px)] w-px bg-slate-200"
                      aria-hidden="true"
                    />
                  )}
                  <div className="flex items-start gap-3">
                    <span
                      className={`relative z-10 mt-1 flex h-5 w-5 shrink-0 items-center justify-center rounded-full ring-4 ${dotStyle}`}
                    >
                      <span className="h-1.5 w-1.5 rounded-full bg-white" />
                    </span>
                    <div className="min-w-0">
                      <p className="text-sm font-semibold text-slate-900">{item.title}</p>
                      <p className="line-clamp-1 text-xs text-slate-500">{item.message}</p>
                    </div>
                  </div>
                  <span className="shrink-0 text-[11px] font-medium text-slate-400">
                    {formatRelativeTime(item.createdAtUtc)}
                  </span>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </section>
  );
}
