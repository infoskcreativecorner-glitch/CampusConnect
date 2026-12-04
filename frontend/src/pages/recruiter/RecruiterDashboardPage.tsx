import { useContext, useEffect, useState } from 'react';
import {
  ArrowRight,
  Briefcase,
  Building2,
  CalendarClock,
  CheckCircle2,
  ChevronRight,
  PlusCircle,
  UserCheck,
  Users,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { RecentActivityCard } from '../../components/common/RecentActivityCard';
import { StatCard } from '../../components/common/StatCard';
import { StatusBadge } from '../../components/common/StatusBadge';
import { WelcomeHeroIllustration } from '../../components/student/WelcomeHeroIllustration';
import { AuthContext } from '../../context/AuthContext';
import { insightsReader } from '../../services/insightsReader';
import { recruiterReader } from '../../services/recruiterReader';
import type { NotificationItem } from '../../types/insights.types';
import type { RecruiterCompanyProfile, RecruiterDashboardStats } from '../../types/recruiter.types';
import { extractErrorMessage } from '../../utils/errorHandler';

const workflowActions = [
  {
    step: 1,
    title: 'Company Profile',
    description: 'Keep organization details and verification ready.',
    to: '/recruiter/company',
    icon: Building2,
    iconBg: 'bg-blue-100 text-blue-600',
  },
  {
    step: 2,
    title: 'Post New Job',
    description: 'Publish openings with CGPA, branch & salary rules.',
    to: '/recruiter/jobs/new',
    icon: PlusCircle,
    iconBg: 'bg-indigo-100 text-indigo-600',
  },
  {
    step: 3,
    title: 'Review Applicants',
    description: 'Screen submissions and shortlist eligible talent.',
    to: '/recruiter/applicants',
    icon: Users,
    iconBg: 'bg-emerald-100 text-emerald-600',
  },
  {
    step: 4,
    title: 'Schedule Interviews',
    description: 'Coordinate round slots, panels & offer letters.',
    to: '/recruiter/interviews',
    icon: CalendarClock,
    iconBg: 'bg-amber-100 text-amber-600',
  },
];

export function RecruiterDashboardPage() {
  const auth = useContext(AuthContext);
  const [stats, setStats] = useState<RecruiterDashboardStats | null>(null);
  const [company, setCompany] = useState<RecruiterCompanyProfile | null>(null);
  const [activities, setActivities] = useState<NotificationItem[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();

    Promise.all([
      recruiterReader.getDashboardStats(controller.signal),
      recruiterReader.getCompanyProfile(controller.signal).catch(() => null),
      auth?.isAuthenticated
        ? insightsReader
            .getMyNotifications({ pageNumber: 1, pageSize: 3 }, controller.signal)
            .catch(() => null)
        : Promise.resolve(null),
    ])
      .then(([dashStats, companyProfile, notifPage]) => {
        setStats(dashStats);
        setCompany(companyProfile);
        setActivities(notifPage?.page.items ?? []);
        setError(null);
      })
      .catch((err) => {
        if (!controller.signal.aborted) {
          setError(extractErrorMessage(err, 'Failed to load recruiter dashboard.'));
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [auth?.isAuthenticated]);

  if (loading) {
    return <LoadingSpinner label="Loading recruiter metrics..." />;
  }

  return (
    <div className="space-y-6">
      {error && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-700">
          {error}
        </div>
      )}

      {/* Top Pastel KPI Cards */}
      <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
        <StatCard
          label="Active Job Posts"
          value={stats?.activeJobPosts ?? 0}
          icon={Briefcase}
          tone="navy"
          helperText="Company vacancies"
          to="/recruiter/jobs"
        />
        <StatCard
          label="Total Applicants"
          value={stats?.totalApplicants ?? 0}
          icon={Users}
          tone="blue"
          helperText="Across your jobs"
          to="/recruiter/applicants"
        />
        <StatCard
          label="Shortlisted"
          value={stats?.shortlistedCandidates ?? 0}
          icon={UserCheck}
          tone="violet"
          helperText="Ready for interview"
          to="/recruiter/shortlist"
        />
        <StatCard
          label="Interviews Scheduled"
          value={stats?.interviewsScheduled ?? 0}
          icon={CalendarClock}
          tone="amber"
          helperText="Active rounds"
          to="/recruiter/interviews"
        />
        <StatCard
          label="Selected Candidates"
          value={stats?.selectedCandidates ?? 0}
          icon={CheckCircle2}
          tone="emerald"
          helperText="Offers extended"
          to="/recruiter/offers"
        />
      </div>

      {/* Hiring Workflow Card */}
      <section className="animate-fade-up rounded-2xl border border-slate-200/80 bg-white p-6 shadow-sm">
        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand-600 text-white shadow-sm">
              <Building2 className="h-5 w-5" />
            </div>
            <div>
              <h2 className="text-lg font-bold text-slate-900">Hiring Workflow</h2>
              <p className="text-xs text-slate-500">
                {company?.companyName
                  ? `${company.companyName} — Manage postings, screening and interview rounds`
                  : 'Complete your company setup and manage active campus hiring'}
              </p>
            </div>
          </div>

          {company?.verificationStatus && (
            <div className="flex items-center gap-2">
              <span className="text-xs font-medium text-slate-500">Company Status:</span>
              <StatusBadge
                label={company.verificationStatus}
                variant={
                  company.verificationStatus === 'Verified'
                    ? 'success'
                    : company.verificationStatus === 'Rejected'
                      ? 'danger'
                      : 'warning'
                }
              />
            </div>
          )}
        </div>

        <div className="mt-5 grid grid-cols-1 gap-3.5 sm:grid-cols-2 lg:grid-cols-4">
          {workflowActions.map((item) => {
            const Icon = item.icon;
            return (
              <Link
                key={item.step}
                to={item.to}
                className="cc-interactive-card group relative flex items-start gap-3 rounded-xl border border-slate-200/90 bg-slate-50/70 p-4 hover:border-brand-300 hover:bg-blue-50/40"
              >
                <div
                  className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl transition-transform duration-200 group-hover:scale-105 ${item.iconBg}`}
                >
                  <Icon className="h-5 w-5" />
                </div>
                <div className="min-w-0 flex-1 pr-5">
                  <p className="flex items-center gap-1.5 text-sm font-semibold text-slate-900">
                    <span className="inline-flex h-4 w-4 items-center justify-center rounded-full bg-navy-900 text-[10px] font-bold text-white">
                      {item.step}
                    </span>
                    <span className="truncate">{item.title}</span>
                  </p>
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
              {auth?.user?.fullName ?? 'Recruiter'}!
            </h2>
            <p className="text-sm text-slate-600">
              Publish openings, evaluate qualified graduates and track every hiring stage smoothly.
            </p>
            <div className="pt-2">
              <Link
                to="/recruiter/jobs/new"
                className="group inline-flex items-center gap-2 rounded-full bg-navy-950 px-5 py-2.5 text-sm font-semibold text-white shadow-sm transition-all duration-200 hover:-translate-y-0.5 hover:bg-navy-800 hover:shadow-md"
              >
                <span>Post New Job</span>
                <ArrowRight className="h-4 w-4 transition-transform duration-200 group-hover:translate-x-0.5" />
              </Link>
            </div>
          </div>

          <WelcomeHeroIllustration />
        </section>

        <RecentActivityCard
          activities={activities}
          viewAllTo="/recruiter/notifications"
          emptyDescription="New applications, company verification updates and interview schedules will appear here."
        />
      </div>
    </div>
  );
}
