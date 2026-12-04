import { useContext, useEffect, useState } from 'react';
import {
  ArrowRight,
  Award,
  BarChart3,
  Briefcase,
  Building2,
  CalendarRange,
  ChevronRight,
  Clock,
  FileSpreadsheet,
  Layers,
  Settings,
  ShieldCheck,
  UserCheck,
  Users,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { RecentActivityCard } from '../../components/common/RecentActivityCard';
import { StatCard } from '../../components/common/StatCard';
import { WelcomeHeroIllustration } from '../../components/student/WelcomeHeroIllustration';
import { AuthContext } from '../../context/AuthContext';
import { adminReader } from '../../services/adminReader';
import { insightsReader } from '../../services/insightsReader';
import type { AdminDashboardStats } from '../../types/admin.types';
import type { NotificationItem } from '../../types/insights.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function AdminDashboardPage() {
  const auth = useContext(AuthContext);
  const [stats, setStats] = useState<AdminDashboardStats | null>(null);
  const [activities, setActivities] = useState<NotificationItem[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();

    Promise.all([
      adminReader.getDashboardStats(controller.signal),
      auth?.isAuthenticated
        ? insightsReader
            .getMyNotifications({ pageNumber: 1, pageSize: 3 }, controller.signal)
            .catch(() => null)
        : Promise.resolve(null),
    ])
      .then(([dashStats, notifPage]) => {
        setStats(dashStats);
        setActivities(notifPage?.page.items ?? []);
        setError(null);
      })
      .catch((err) => {
        if (!controller.signal.aborted) {
          setError(extractErrorMessage(err, 'Failed to load admin dashboard stats.'));
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [auth?.isAuthenticated]);

  if (loading) {
    return <LoadingSpinner label="Loading placement cell metrics..." />;
  }

  const controlCards = [
    {
      title: 'Approve Recruiters',
      description: 'Review pending employer accounts and activate hiring.',
      to: '/admin/recruiters',
      icon: UserCheck,
      iconBg: 'bg-amber-100 text-amber-600',
      badge:
        (stats?.pendingRecruiterApprovals ?? 0) > 0
          ? `${stats?.pendingRecruiterApprovals} pending`
          : undefined,
    },
    {
      title: 'Verify Companies',
      description: 'Inspect corporate profiles and registration details.',
      to: '/admin/companies',
      icon: Building2,
      iconBg: 'bg-blue-100 text-blue-600',
    },
    {
      title: 'Moderate Jobs',
      description: 'Audit eligibility criteria and active job postings.',
      to: '/admin/jobs',
      icon: Briefcase,
      iconBg: 'bg-indigo-100 text-indigo-600',
    },
    {
      title: 'Placement Drives',
      description: 'Monitor confirmed offers and placement outcomes.',
      to: '/admin/placements',
      icon: CalendarRange,
      iconBg: 'bg-emerald-100 text-emerald-600',
    },
    {
      title: 'Department Insights',
      description: 'Analyze batch-wise, course-wise & CTC metrics.',
      to: '/admin/reports',
      icon: BarChart3,
      iconBg: 'bg-violet-100 text-violet-600',
    },
    {
      title: 'Portal Settings',
      description: 'Configure placement cycle rules & notifications.',
      to: '/admin/settings',
      icon: Settings,
      iconBg: 'bg-slate-200/80 text-slate-700',
    },
  ];

  return (
    <div className="space-y-6">
      {error && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-700">
          {error}
        </div>
      )}

      {/* 8 Pastel KPI Cards */}
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard
          label="Total Students"
          value={stats?.totalStudents ?? 0}
          icon={Users}
          tone="navy"
          helperText="Registered in MySQL"
          to="/admin/students"
        />
        <StatCard
          label="Registered Companies"
          value={stats?.registeredCompanies ?? 0}
          icon={Building2}
          tone="blue"
          helperText="Verified & pending"
          to="/admin/companies"
        />
        <StatCard
          label="Pending Recruiter Approvals"
          value={stats?.pendingRecruiterApprovals ?? 0}
          icon={Clock}
          tone="amber"
          helperText="Awaiting review"
          to="/admin/recruiters"
        />
        <StatCard
          label="Active Job Postings"
          value={stats?.activeJobPostings ?? 0}
          icon={Briefcase}
          tone="violet"
          helperText="Open opportunities"
          to="/admin/jobs"
        />
        <StatCard
          label="Total Applications"
          value={stats?.totalApplications ?? 0}
          icon={Layers}
          tone="blue"
          helperText="All submissions"
          to="/admin/applications"
        />
        <StatCard
          label="Total Placed Students"
          value={stats?.totalPlacedStudents ?? 0}
          icon={Award}
          tone="emerald"
          helperText="Confirmed placements"
          to="/admin/placements"
        />
        <StatCard
          label="Unplaced Students"
          value={stats?.unplacedStudents ?? 0}
          icon={Users}
          tone="amber"
          helperText="Active seekers"
          to="/admin/students"
        />
        <StatCard
          label="Placement Percentage"
          value={`${stats?.placementPercentage ?? 0}%`}
          icon={FileSpreadsheet}
          tone="emerald"
          helperText="Calculated dynamically"
          to="/admin/reports"
        />
      </div>

      {/* Placement Cell Quick Controls */}
      <section className="animate-fade-up rounded-2xl border border-slate-200/80 bg-white p-6 shadow-sm">
        <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand-600 text-white shadow-sm">
              <ShieldCheck className="h-5 w-5" />
            </div>
            <div>
              <h2 className="text-lg font-bold text-slate-900">Placement Cell Controls</h2>
              <p className="text-xs text-slate-500">
                Direct administration shortcuts across approvals, drives and placement reports
              </p>
            </div>
          </div>
        </div>

        <div className="mt-5 grid grid-cols-1 gap-3.5 sm:grid-cols-2 lg:grid-cols-3">
          {controlCards.map((item) => {
            const Icon = item.icon;
            return (
              <Link
                key={item.to}
                to={item.to}
                className="cc-interactive-card group relative flex items-start gap-3 rounded-xl border border-slate-200/90 bg-slate-50/70 p-4 hover:border-brand-300 hover:bg-blue-50/40"
              >
                <div
                  className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl transition-transform duration-200 group-hover:scale-105 ${item.iconBg}`}
                >
                  <Icon className="h-5 w-5" />
                </div>
                <div className="min-w-0 flex-1 pr-6">
                  <div className="flex items-center gap-2">
                    <p className="truncate text-sm font-semibold text-slate-900">{item.title}</p>
                    {item.badge && (
                      <span className="shrink-0 rounded-full bg-amber-100 px-2 py-0.5 text-[10px] font-bold text-amber-700">
                        {item.badge}
                      </span>
                    )}
                  </div>
                  <p className="mt-1 text-xs leading-relaxed text-slate-500">{item.description}</p>
                </div>

                <span className="absolute bottom-3 right-3 flex h-6 w-6 items-center justify-center rounded-full bg-white text-slate-400 shadow-sm transition-all duration-200 group-hover:translate-x-0.5 group-hover:text-brand-600">
                  <ChevronRight className="h-3.5 w-3.5" />
                </span>
              </Link>
            );
          })}
        </div>
      </section>

      {/* Bottom Row: Welcome Hero + Recent Activity */}
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        <section className="animate-fade-up relative flex flex-col items-center justify-between gap-4 overflow-hidden rounded-2xl border border-blue-100 bg-gradient-to-br from-[#EFF6FF] via-[#E0F2FE] to-[#DBEAFE] p-6 shadow-sm sm:flex-row lg:col-span-7">
          <div className="max-w-sm space-y-3 text-center sm:text-left">
            <p className="text-base font-medium text-slate-600">Welcome Back,</p>
            <h2 className="text-2xl font-extrabold tracking-tight text-navy-950 sm:text-3xl">
              {auth?.user?.fullName ?? 'Placement Officer'}!
            </h2>
            <p className="text-sm text-slate-600">
              Monitor live batch placement performance, company onboarding and export drive metrics.
            </p>
            <div className="pt-2">
              <Link
                to="/admin/reports"
                className="group inline-flex items-center gap-2 rounded-full bg-navy-950 px-5 py-2.5 text-sm font-semibold text-white shadow-sm transition-all duration-200 hover:-translate-y-0.5 hover:bg-navy-800 hover:shadow-md"
              >
                <span>Reports &amp; Analytics</span>
                <ArrowRight className="h-4 w-4 transition-transform duration-200 group-hover:translate-x-0.5" />
              </Link>
            </div>
          </div>

          <WelcomeHeroIllustration />
        </section>

        <RecentActivityCard
          activities={activities}
          viewAllTo="/admin/notifications"
          emptyDescription="Recruiter verification requests, job approvals and placement updates will appear here."
        />
      </div>
    </div>
  );
}
