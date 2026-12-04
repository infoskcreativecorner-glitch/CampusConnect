import { Building2, GraduationCap, ShieldCheck, Users } from 'lucide-react';
import { Outlet, useLocation } from 'react-router-dom';
import logo from '../assets/logo.svg';
import loginBg from '../assets/login-bg.png';
import { cn } from '../utils/cn';

const highlights = [
  {
    icon: GraduationCap,
    title: 'Students',
    subtitle: 'Explore Opportunities',
  },
  {
    icon: Building2,
    title: 'Colleges',
    subtitle: 'Manage Placements',
  },
  {
    icon: Users,
    title: 'Recruiters',
    subtitle: 'Find Talent',
  },
];

export function AuthLayout() {
  const { pathname } = useLocation();
  const isLoginRoute = pathname === '/login';

  return (
    <div
      className={cn(
        'relative overflow-x-clip bg-[#EFF6FF]',
        isLoginRoute
          ? 'min-h-dvh [@media(min-width:1024px)_and_(min-height:620px)]:h-dvh [@media(min-width:1024px)_and_(min-height:620px)]:overflow-hidden'
          : 'min-h-dvh',
      )}
    >
      {/* Full-bleed Sunny Campus + Blue Waves background */}
      <img
        src={loginBg}
        alt=""
        aria-hidden="true"
        className="pointer-events-none fixed inset-0 h-full w-full select-none object-cover object-left-bottom lg:object-bottom"
      />

      {/* Responsive soft gradient veil for crisp legibility across mobile, laptop, and desktop */}
      <div
        className="pointer-events-none fixed inset-0 bg-gradient-to-b from-[#EFF6FF]/92 via-[#EFF6FF]/75 to-[#DBEAFE]/60 lg:bg-gradient-to-br lg:from-[#F0F7FF]/85 lg:via-[#EFF6FF]/45 lg:to-transparent"
        aria-hidden="true"
      />

      <div
        className={cn(
          'relative z-10 mx-auto grid w-full max-w-7xl grid-cols-1 items-center gap-6 px-3.5 sm:px-6 lg:grid-cols-12 lg:gap-8 lg:px-10 2xl:px-12',
          isLoginRoute
            ? 'min-h-dvh py-5 sm:py-6 lg:h-full lg:py-4'
            : 'min-h-dvh py-6 sm:py-8',
        )}
      >
        {/* Left Hero Column (desktop & laptop viewports, sits cleanly in sky space above students) */}
        <section
          className={cn(
            'animate-fade-up hidden flex-col justify-start lg:col-span-6 lg:flex lg:self-start',
            isLoginRoute
              ? 'lg:pb-16 lg:pt-3 xl:pb-28 xl:pt-6 2xl:pb-40'
              : 'lg:pb-32 lg:pt-6',
          )}
        >
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-gradient-to-br from-[#0B1D42] to-[#1D4ED8] p-2 shadow-lg shadow-blue-950/15">
              <img src={logo} alt="CampusConnect" className="h-6 w-6" />
            </div>
            <div>
              <p className="text-xl font-extrabold tracking-tight text-navy-950 xl:text-2xl">
                Campus<span className="text-brand-600">Connect</span>
              </p>
              <p className="text-xs font-medium text-slate-600">
                Connecting Students, Colleges and Recruiters
              </p>
            </div>
          </div>

          <h1 className="mt-5 text-3xl font-extrabold leading-[1.12] tracking-tight text-navy-950 xl:mt-8 xl:text-[2.65rem]">
            Build Your Career
            <span className="mt-1 block">
              with{' '}
              <span className="relative inline-block text-brand-600">
                CampusConnect
                <svg
                  viewBox="0 0 220 14"
                  fill="none"
                  xmlns="http://www.w3.org/2000/svg"
                  className="absolute -bottom-2 left-0 h-3 w-full"
                  aria-hidden="true"
                >
                  <path
                    d="M3 10.5C68 3.5 148 2.5 217 8.5"
                    stroke="#F59E0B"
                    strokeWidth="3.5"
                    strokeLinecap="round"
                  />
                </svg>
              </span>
            </span>
          </h1>

          <p className="mt-3.5 max-w-md text-sm leading-relaxed text-slate-600 xl:mt-5 xl:text-base">
            Access your Student, Recruiter, or Admin placement workspace.
          </p>

          <div className="mt-5 grid max-w-lg grid-cols-3 gap-3 xl:mt-7 xl:gap-4">
            {highlights.map((item) => {
              const Icon = item.icon;
              return (
                <div
                  key={item.title}
                  className="group flex flex-col items-center rounded-2xl bg-white/50 px-2.5 py-2.5 text-center backdrop-blur-[3px] transition-all duration-200 hover:-translate-y-0.5 hover:bg-white/75 hover:shadow-sm xl:px-3 xl:py-3"
                >
                  <div className="flex h-10 w-10 items-center justify-center rounded-full bg-blue-100/95 text-brand-600 shadow-sm transition-transform duration-200 group-hover:scale-105 xl:h-11 xl:w-11">
                    <Icon className="h-5 w-5" />
                  </div>
                  <p className="mt-1.5 text-xs font-bold text-navy-950">{item.title}</p>
                  <p className="mt-0.5 text-[11px] font-medium text-slate-600">{item.subtitle}</p>
                </div>
              );
            })}
          </div>
        </section>

        {/* Right Floating Auth Card Column */}
        <div className="flex flex-col items-center justify-center lg:col-span-6 lg:items-end">
          {/* Compact mobile/tablet brand header */}
          <div className="animate-fade-up mb-4 flex items-center gap-2.5 sm:mb-5 sm:gap-3 lg:hidden">
            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-gradient-to-br from-[#0B1D42] to-[#1D4ED8] p-2 shadow-md">
              <img src={logo} alt="CampusConnect" className="h-6 w-6" />
            </div>
            <div>
              <p className="text-lg font-extrabold tracking-tight text-navy-950 sm:text-xl">
                Campus<span className="text-brand-600">Connect</span>
              </p>
              <p className="text-[11px] text-slate-600 sm:text-xs">
                Connecting Students, Colleges and Recruiters
              </p>
            </div>
          </div>

          <div className="w-full max-w-[440px] sm:max-w-[460px] lg:max-w-[430px] xl:max-w-[450px]">
            <div className="animate-fade-up rounded-2xl border border-white/90 bg-white/95 p-5 shadow-[0_25px_65px_-15px_rgba(11,29,66,0.22)] backdrop-blur-md transition-shadow duration-300 hover:shadow-[0_28px_70px_-15px_rgba(37,99,235,0.24)] sm:rounded-3xl sm:p-7">
              {/* Centered Navy Graduation Emblem inside top of card */}
              <div className="mb-3 flex justify-center">
                <div className="animate-float-slow flex h-11 w-11 items-center justify-center rounded-full bg-navy-950 p-2.5 shadow-lg shadow-navy-950/20 sm:h-12 sm:w-12">
                  <img src={logo} alt="CampusConnect" className="h-6 w-6 sm:h-7 sm:w-7" />
                </div>
              </div>

              <Outlet />
            </div>

            <p className="mt-3 flex items-center justify-center gap-1.5 px-2 text-center text-[11px] font-medium text-navy-950/80 sm:text-xs">
              <ShieldCheck className="h-3.5 w-3.5 shrink-0 text-navy-900 sm:h-4 sm:w-4" />
              <span>Smart Campus Placement Management System · SK Creative Corner</span>
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
