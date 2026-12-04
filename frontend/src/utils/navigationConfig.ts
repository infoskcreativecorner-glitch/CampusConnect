import {
  Award,
  Bell,
  Briefcase,
  Building2,
  CalendarClock,
  CheckCircle2,
  ClipboardCheck,
  FileSpreadsheet,
  FileText,
  GraduationCap,
  Layers,
  LayoutDashboard,
  Settings,
  ShieldCheck,
  Sparkles,
  UserCheck,
  UserCircle,
  Users,
} from 'lucide-react';
import type { NavSection } from '../types/navigation.types';

export const STUDENT_NAV_SECTIONS: NavSection[] = [
  {
    title: 'Overview',
    items: [
      { label: 'Dashboard', path: '/student/dashboard', icon: LayoutDashboard },
      { label: 'Notifications', path: '/student/notifications', icon: Bell },
    ],
  },
  {
    title: 'Profile & Academics',
    items: [
      { label: 'My Profile', path: '/student/profile', icon: UserCircle },
      { label: 'Academic Details', path: '/student/academics', icon: GraduationCap },
      { label: 'Skills', path: '/student/skills', icon: Sparkles },
      { label: 'Resume Management', path: '/student/resumes', icon: FileText },
    ],
  },
  {
    title: 'Placements',
    items: [
      { label: 'Browse Jobs', path: '/student/jobs', icon: Briefcase },
      { label: 'Eligibility Checker', path: '/student/eligibility', icon: ClipboardCheck },
      { label: 'My Applications', path: '/student/applications', icon: Layers },
      { label: 'Interview Schedule', path: '/student/interviews', icon: CalendarClock },
      { label: 'Placement History', path: '/student/placements', icon: Award },
    ],
  },
];

export const RECRUITER_NAV_SECTIONS: NavSection[] = [
  {
    title: 'Overview',
    items: [
      { label: 'Dashboard', path: '/recruiter/dashboard', icon: LayoutDashboard },
      { label: 'Company Profile', path: '/recruiter/company', icon: Building2 },
      { label: 'Notifications', path: '/recruiter/notifications', icon: Bell },
    ],
  },
  {
    title: 'Hiring Pipeline',
    items: [
      { label: 'Post New Job', path: '/recruiter/jobs/new', icon: Briefcase },
      { label: 'Manage Jobs', path: '/recruiter/jobs', icon: Layers },
      { label: 'View Applications', path: '/recruiter/applications', icon: FileText },
      { label: 'Resume Management', path: '/recruiter/resumes', icon: FileSpreadsheet },
      { label: 'Shortlisted Candidates', path: '/recruiter/shortlisted', icon: UserCheck },
      { label: 'Interview Scheduling', path: '/recruiter/interviews', icon: CalendarClock },
      { label: 'Selection Management', path: '/recruiter/selections', icon: CheckCircle2 },
    ],
  },
];

export const ADMIN_NAV_SECTIONS: NavSection[] = [
  {
    title: 'Overview',
    items: [
      { label: 'Dashboard', path: '/admin/dashboard', icon: LayoutDashboard },
      { label: 'Notifications', path: '/admin/notifications', icon: Bell },
    ],
  },
  {
    title: 'Users & Verification',
    items: [
      { label: 'Manage Students', path: '/admin/students', icon: Users },
      { label: 'Manage Recruiters', path: '/admin/recruiters', icon: UserCheck },
      { label: 'Company Verification', path: '/admin/companies', icon: ShieldCheck },
    ],
  },
  {
    title: 'Academic Masters',
    items: [
      { label: 'Departments', path: '/admin/departments', icon: Building2 },
      { label: 'Courses', path: '/admin/courses', icon: GraduationCap },
      { label: 'Skills', path: '/admin/skills', icon: Sparkles },
    ],
  },
  {
    title: 'Operations & Analytics',
    items: [
      { label: 'Manage Job Posts', path: '/admin/jobs', icon: Briefcase },
      { label: 'Manage Applications', path: '/admin/applications', icon: Layers },
      { label: 'Interview Monitoring', path: '/admin/interviews', icon: CalendarClock },
      { label: 'Placement Records', path: '/admin/placements', icon: Award },
      { label: 'Reports & Analytics', path: '/admin/reports', icon: FileSpreadsheet },
      { label: 'System Settings', path: '/admin/settings', icon: Settings },
    ],
  },
];
