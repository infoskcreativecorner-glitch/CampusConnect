import { useEffect, useMemo, useState } from 'react';
import {
  Activity,
  ArrowRight,
  Award,
  Bell,
  Briefcase,
  CalendarClock,
  Check,
  CheckCircle2,
  ChevronRight,
  ClipboardCheck,
  FileText,
  GraduationCap,
  Layers,
  Settings,
  UserCircle,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { WelcomeHeroIllustration } from '../../components/student/WelcomeHeroIllustration';
import { useAuth } from '../../hooks/useAuth';
import { insightsReader } from '../../services/insightsReader';
import { studentReader } from '../../services/studentReader';
import type { NotificationItem } from '../../types/insights.types';
import type { StudentDashboardStats } from '../../types/student.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatRelativeTime } from '../../utils/formatDate';

interface DashboardChecklistState {
  profileComplete: boolean;
  academicsComplete: boolean;
  skillsComplete: boolean;
  resumeComplete: boolean;
}

export function StudentDashboardPage() {
  const { user } = useAuth();
  const [stats, setStats] = useState<StudentDashboardStats | null>(null);
  const [checklist, setChecklist] = useState<DashboardChecklistState>({
    profileComplete: false,
    academicsComplete: false,
    skillsComplete: false,
    resumeComplete: false,
  });
  const [activities, setActivities] = useState<NotificationItem[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();

    Promise.all([
      studentReader.getDashboardStats(controller.signal),
      studentReader.getProfile(controller.signal),
      studentReader.getAcademicRecords(controller.signal),
      studentReader.getSkills(controller.signal),
      studentReader.getResumes(controller.signal),
      insightsReader.getMyNotifications({ pageNumber: 1, pageSize: 3 }, controller.signal),
    ])
      .then(([dashStats, profile, academics, skillsBundle, resumes, notifPage]) => {
        setStats(dashStats);
        setChecklist({
          profileComplete: Boolean(profile.registerNumber || (profile.phoneNumber && profile.address)),
          academicsComplete: academics.length > 0,
          skillsComplete: skillsBundle.mySkills.length > 0,
          resumeComplete: resumes.length > 0,
        });
        setActivities(notifPage.page.items);
        setError(null);
      })
      .catch((err) => {
        if (!controller.signal.aborted) {
          setError(extractErrorMessage(err, 'Failed to load student dashboard.'));
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, []);

  const readinessSteps = useMemo(
    () => [
      {
        step: 1,
        title: 'Personal Profile',
        description: 'Add register number, links & experience.',
        to: '/student/profile',
        done: checklist.profileComplete,
        icon: UserCircle,
        iconBg: 'bg-blue-100 text-blue-600',
      },
      {
        step: 2,
        title: 'Academic Details',
        description: 'Enter CGPA, percentage & arrears.',
        to: '/student/academics',
        done: checklist.academicsComplete,
        icon: GraduationCap,
        iconBg: 'bg-indigo-100 text-indigo-600',
      },
      {
        step: 3,
        title: 'Technical & Soft Skills',
        description: 'Tag skills for job eligibility matching.',
        to: '/student/skills',
        done: checklist.skillsComplete,
        icon: Settings,
        iconBg: 'bg-sky-100 text-sky-600',
      },
      {
        step: 4,
        title: 'Upload PDF Resume',
        description: 'Upload and set your default resume.',
        to: '/student/resumes',
        done: checklist.resumeComplete,
        icon: FileText,
        iconBg: 'bg-cyan-100 text-cyan-600',
      },
    ],
    [checklist],
  );

  const readinessPct = useMemo(() => {
    const completed = readinessSteps.filter((s) => s.done).length;
    return Math.round((completed / readinessSteps.length) * 100);
  }, [readinessSteps]);

  if (loading) return <LoadingSpinner label="Loading student dashboard..." />;

  const kpiCards = [
    {
      label: 'Available Jobs',
      value: stats?.availableJobs ?? 0,
      helper: 'Open opportunities',
      to: '/student/jobs',
      icon: Briefcase,
      cardGradient: 'from-[#EFF6FF] via-[#E8F1FF] to-[#DBEAFE]',
      iconBox: 'bg-[#2563EB] text-white shadow-blue-200',
    },
    {
      label: 'Total Applications',
      value: stats?.totalApplications ?? 0,
      helper: 'Submitted applications',
      to: '/student/applications',
      icon: Layers,
      cardGradient: 'from-[#ECFDF5] via-[#E4FAEF] to-[#D1FAE5]',
      iconBox: 'bg-[#10B981] text-white shadow-emerald-200',
    },
    {
      label: 'Shortlisted',
      value: stats?.shortlistedApplications ?? 0,
      helper: 'Recruiter shortlisted',
      to: '/student/applications',
      icon: CheckCircle2,
      cardGradient: 'from-[#F5F3FF] via-[#EFEAFE] to-[#EDE9FE]',
      iconBox: 'bg-[#7C3AED] text-white shadow-violet-200',
    },
    {
      label: 'Upcoming Interviews',
      value: stats?.upcomingInterviews ?? 0,
      helper: 'Scheduled rounds',
      to: '/student/interviews',
      icon: CalendarClock,
      cardGradient: 'from-[#FFF7ED] via-[#FFF1E0] to-[#FFEDD5]',
      iconBox: 'bg-[#F59E0B] text-white shadow-amber-200',
    },
  ];

  const isPlaced = stats?.placementStatus === 'Placed';

  return (
    <div className="space-y-6">
      {error && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-700">
          {error}
        </div>
      )}

      {/* Top Row: 5 Pastel Gradient KPI Cards */}
      <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
        {kpiCards.map((card) => {
          const Icon = card.icon;
          return (
            <Link
              key={card.label}
              to={card.to}
              className={`group relative flex flex-col justify-between overflow-hidden rounded-2xl border border-white/80 bg-gradient-to-br ${card.cardGradient} p-4 shadow-sm transition-all hover:-translate-y-0.5 hover:shadow-md`}
            >
              <div className="flex items-start gap-3">
                <div className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-xl shadow-sm ${card.iconBox}`}>
                  <Icon className="h-5 w-5" />
                </div>
                <div className="min-w-0">
                  <p className="text-xs font-semibold text-slate-600">{card.label}</p>
                  <p className="mt-1 text-2xl font-extrabold tracking-tight text-slate-900">
                    {card.value}
                  </p>
                </div>
              </div>
              <div className="mt-4 flex items-center justify-between">
                <span className="text-xs text-slate-500">{card.helper}</span>
                <span className="flex h-7 w-7 items-center justify-center rounded-full bg-white text-slate-700 shadow-sm transition group-hover:translate-x-0.5 group-hover:text-brand-600">
                  <ArrowRight className="h-3.5 w-3.5" />
                </span>
              </div>
            </Link>
          );
        })}

        {/* 5th Card: Placement Status */}
        <Link
          to="/student/placements"
          className="group relative flex flex-col justify-between overflow-hidden rounded-2xl border border-white/80 bg-gradient-to-br from-[#ECFDF5] via-[#E2FAEE] to-[#CCFBF1] p-4 shadow-sm transition-all hover:-translate-y-0.5 hover:shadow-md"
        >
          <div className="flex items-start gap-3">
            <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-emerald-500 text-white shadow-sm shadow-emerald-200">
              <Award className="h-5 w-5" />
            </div>
            <div className="min-w-0">
              <p className="text-xs font-semibold text-slate-600">Placement Status</p>
              <p className="mt-1 text-xl font-extrabold tracking-tight text-slate-900">
                {stats?.placementStatus ?? 'Unplaced'}
              </p>
            </div>
          </div>
          <div className="mt-4 flex items-center justify-between">
            <span className="text-xs text-slate-500">Current status</span>
            <span className="flex items-center gap-1 rounded-full bg-white/90 px-2.5 py-1 text-[11px] font-semibold text-emerald-700 shadow-sm">
              {isPlaced ? '🎉 Offer Won' : 'View History'}
            </span>
          </div>
        </Link>
      </div>

      {/* Middle Section: Profile Readiness Checklist */}
      <section className="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand-600 text-white shadow-sm">
              <ClipboardCheck className="h-5 w-5" />
            </div>
            <div>
              <h2 className="text-base font-bold text-slate-900">Profile Readiness Checklist</h2>
              <p className="text-xs text-slate-500">
                Complete these steps before applying for campus placements
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <span className="text-sm font-bold text-brand-600">{readinessPct}% Complete</span>
            <div className="h-2.5 w-32 overflow-hidden rounded-full bg-slate-100">
              <div
                className="h-full rounded-full bg-gradient-to-r from-[#2563EB] to-[#3B82F6] transition-all duration-300"
                style={{ width: `${readinessPct}%` }}
              />
            </div>
          </div>
        </div>

        <div className="mt-5 grid grid-cols-1 gap-3.5 sm:grid-cols-2 lg:grid-cols-4">
          {readinessSteps.map((item) => {
            const Icon = item.icon;
            return (
              <Link
                key={item.step}
                to={item.to}
                className="group relative flex items-start gap-3 rounded-xl border border-slate-200/90 bg-slate-50/70 p-4 transition-all hover:border-brand-300 hover:bg-blue-50/40"
              >
                <div className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${item.iconBg}`}>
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

                {item.done ? (
                  <span
                    className="absolute right-3 top-3 flex h-5 w-5 items-center justify-center rounded-full bg-emerald-500 text-white shadow-sm"
                    title="Completed"
                  >
                    <Check className="h-3 w-3 stroke-[3]" />
                  </span>
                ) : (
                  <span className="absolute bottom-3 right-3 flex h-6 w-6 items-center justify-center rounded-full bg-white text-slate-400 shadow-sm transition group-hover:text-brand-600">
                    <ChevronRight className="h-3.5 w-3.5" />
                  </span>
                )}
              </Link>
            );
          })}
        </div>
      </section>

      {/* Bottom Row: Welcome Hero Banner + Recent Activity */}
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        <section className="relative flex flex-col items-center justify-between gap-4 overflow-hidden rounded-2xl border border-blue-100 bg-gradient-to-br from-[#EFF6FF] via-[#E0F2FE] to-[#DBEAFE] p-6 shadow-sm sm:flex-row lg:col-span-7">
          <div className="max-w-sm space-y-3 text-center sm:text-left">
            <p className="text-base font-medium text-slate-600">Welcome Back,</p>
            <h2 className="text-2xl font-extrabold tracking-tight text-navy-950 sm:text-3xl">
              {user?.fullName ?? 'Student'}!
            </h2>
            <p className="text-sm text-slate-600">
              Your next big opportunity is just a click away.
            </p>
            <div className="pt-2">
              <Link
                to="/student/jobs"
                className="inline-flex items-center gap-2 rounded-full bg-navy-950 px-5 py-2.5 text-sm font-semibold text-white shadow-sm transition hover:bg-navy-800"
              >
                <span>Explore Jobs</span>
                <ArrowRight className="h-4 w-4" />
              </Link>
            </div>
          </div>

          <WelcomeHeroIllustration />
        </section>

        <section className="flex flex-col justify-between rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm lg:col-span-5">
          <div>
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Activity className="h-5 w-5 text-brand-600" />
                <h2 className="text-base font-bold text-slate-900">Recent Activity</h2>
              </div>
              <Link
                to="/student/notifications"
                className="inline-flex items-center gap-1 text-xs font-semibold text-brand-600 hover:underline"
              >
                View All
                <ArrowRight className="h-3.5 w-3.5" />
              </Link>
            </div>

            {activities.length === 0 ? (
              <div className="mt-6 flex flex-col items-center justify-center rounded-xl border border-dashed border-slate-200 bg-slate-50/70 p-6 text-center">
                <Bell className="h-6 w-6 text-slate-400" />
                <p className="mt-2 text-sm font-medium text-slate-700">No recent activity yet</p>
                <p className="mt-1 text-xs text-slate-500">
                  Application updates and interview alerts will appear here.
                </p>
              </div>
            ) : (
              <div className="mt-5 space-y-4">
                {activities.map((item, idx) => {
                  const dotStyle =
                    item.type === 'Placement' || item.type === 'Application'
                      ? 'bg-emerald-500 ring-emerald-100'
                      : item.type === 'Interview'
                        ? 'bg-amber-500 ring-amber-100'
                        : 'bg-brand-600 ring-blue-100';

                  return (
                    <div key={item.id} className="relative flex items-start justify-between gap-3">
                      {idx < activities.length - 1 && (
                        <span
                          className="absolute left-2.5 top-6 h-full w-px bg-slate-200"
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
      </div>
    </div>
  );
}
