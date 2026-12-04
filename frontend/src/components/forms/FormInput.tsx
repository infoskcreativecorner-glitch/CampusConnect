import { forwardRef, type InputHTMLAttributes } from 'react';
import { cn } from '../../utils/cn';
import { ThemedDateInput } from './ThemedDateInput';

interface FormInputProps extends InputHTMLAttributes<HTMLInputElement> {
  label: string;
  error?: string;
}

export const FormInput = forwardRef<HTMLInputElement, FormInputProps>(
  ({ label, error, className, id, type, ...props }, ref) => {
    if (type === 'date' || type === 'datetime-local') {
      const dateType: 'date' | 'datetime-local' =
        type === 'datetime-local' ? 'datetime-local' : 'date';
      return (
        <ThemedDateInput
          ref={ref}
          label={label}
          type={dateType}
          error={error}
          className={className}
          id={id}
          {...props}
        />
      );
    }

    const inputId = id ?? props.name;
    return (
      <div className="space-y-1.5">
        <label htmlFor={inputId} className="block text-sm font-semibold text-navy-950">
          {label}
        </label>
        <input
          id={inputId}
          ref={ref}
          type={type}
          className={cn(
            'h-10 w-full rounded-xl border border-slate-200 bg-slate-50/75 px-3.5 text-sm text-slate-900 transition-all placeholder:text-slate-400 hover:border-slate-300 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 disabled:cursor-not-allowed disabled:bg-slate-100 disabled:text-slate-500 sm:h-11',
            error && 'border-rose-400 focus:border-rose-500 focus:ring-rose-500/20',
            className,
          )}
          {...props}
        />
        {error && <p className="text-xs font-medium text-rose-600">{error}</p>}
      </div>
    );
  },
);

FormInput.displayName = 'FormInput';
