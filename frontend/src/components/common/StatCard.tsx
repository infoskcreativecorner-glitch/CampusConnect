import { ArrowRight, type LucideIcon } from 'lucide-react';
import { Link } from 'react-router-dom';
import { cn } from '../../utils/cn';

interface StatCardProps {
  label: string;
  value: string | number;
  helperText?: string;
  icon: LucideIcon;
  tone?: 'navy' | 'blue' | 'emerald' | 'amber' | 'violet';
  to?: string;
}

const TONE_STYLES: Record<
  NonNullable<StatCardProps['tone']>,
  { card: string; icon: string }
> = {
  blue: {
    card: 'from-[#EFF6FF] via-[#E8F1FF] to-[#DBEAFE]',
    icon: 'bg-[#2563EB] text-white shadow-blue-200',
  },
  navy: {
    card: 'from-[#EFF4FF] via-[#E4ECFA] to-[#D8E5F8]',
    icon: 'bg-[#0F294A] text-white shadow-slate-300',
  },
  emerald: {
    card: 'from-[#ECFDF5] via-[#E2FAEE] to-[#D1FAE5]',
    icon: 'bg-[#10B981] text-white shadow-emerald-200',
  },
  amber: {
    card: 'from-[#FFF7ED] via-[#FFF1E0] to-[#FFEDD5]',
    icon: 'bg-[#F59E0B] text-white shadow-amber-200',
  },
  violet: {
    card: 'from-[#F5F3FF] via-[#EFEAFE] to-[#EDE9FE]',
    icon: 'bg-[#7C3AED] text-white shadow-violet-200',
  },
};

export function StatCard({
  label,
  value,
  helperText,
  icon: Icon,
  tone = 'blue',
  to,
}: StatCardProps) {
  const styles = TONE_STYLES[tone];

  const content = (
    <div
      className={cn(
        'group animate-fade-up relative flex h-full flex-col justify-between overflow-hidden rounded-2xl border border-white/80 bg-gradient-to-br p-4 shadow-sm transition-all duration-200 ease-out hover:-translate-y-0.5 hover:shadow-md',
        styles.card,
      )}
    >
      <div className="flex items-start gap-3">
        <div
          className={cn(
            'flex h-11 w-11 shrink-0 items-center justify-center rounded-xl shadow-sm transition-transform duration-200 group-hover:scale-105',
            styles.icon,
          )}
        >
          <Icon className="h-5 w-5" />
        </div>
        <div className="min-w-0">
          <p className="text-xs font-semibold text-slate-600">{label}</p>
          <p className="mt-1 text-2xl font-extrabold tracking-tight text-slate-900">{value}</p>
        </div>
      </div>

      {(helperText || to) && (
        <div className="mt-4 flex items-center justify-between gap-2">
          <p className="truncate text-xs text-slate-500">{helperText}</p>
          {to && (
            <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-white text-slate-700 shadow-sm transition-transform duration-200 group-hover:translate-x-0.5 group-hover:text-brand-600">
              <ArrowRight className="h-3.5 w-3.5" />
            </span>
          )}
        </div>
      )}
    </div>
  );

  if (to) {
    return (
      <Link to={to} className="block h-full focus:outline-none">
        {content}
      </Link>
    );
  }

  return content;
}
