import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Eye, EyeOff, Lock, LogIn, Mail } from 'lucide-react';
import { Link, useNavigate } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { useToast } from '../../context/ToastContext';
import { useAuth } from '../../hooks/useAuth';
import { authReader } from '../../services/authReader';
import { cn } from '../../utils/cn';
import { extractErrorMessage } from '../../utils/errorHandler';
import { loginSchema, type LoginFormValues } from '../../validations/auth.schema';

export function LoginPage() {
  const { setSession, getHomeRouteForRole } = useAuth();
  const { showToast } = useToast();
  const navigate = useNavigate();
  const [serverError, setServerError] = useState<string | null>(null);
  const [showPassword, setShowPassword] = useState(false);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
  });

  const onSubmit = async (values: LoginFormValues) => {
    setServerError(null);
    try {
      const session = await authReader.login(values);
      setSession(session);
      showToast(`Welcome back, ${session.user.fullName}.`, 'success');
      navigate(getHomeRouteForRole(session.user.role));
    } catch (error) {
      setServerError(extractErrorMessage(error, 'Invalid email or password.'));
    }
  };

  return (
    <div className="space-y-4">
      <div className="text-center">
        <h2 className="text-xl font-extrabold tracking-tight text-navy-950 sm:text-2xl">
          Sign in to <span className="text-brand-600">CampusConnect</span>
        </h2>
        <p className="mt-1 text-xs text-slate-500 sm:text-sm">
          Access your Student, Recruiter, or Admin placement workspace.
        </p>
      </div>

      {serverError && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-3.5 py-2 text-sm text-rose-700">
          {serverError}
        </div>
      )}

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-3.5">
        {/* Email Field */}
        <div className="space-y-1.5">
          <label htmlFor="email" className="block text-sm font-semibold text-navy-950">
            Email Address
          </label>
          <div className="group flex items-center gap-2 sm:gap-2.5">
            <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-brand-600 transition-colors duration-150 group-focus-within:bg-blue-100 sm:h-11 sm:w-11">
              <Mail className="h-4 w-4 sm:h-5 sm:w-5" />
            </span>
            <input
              id="email"
              type="email"
              placeholder="student@college.edu"
              className={cn(
                'h-10 min-w-0 flex-1 rounded-xl border border-slate-200 bg-slate-50/80 px-3.5 text-sm text-slate-900 transition-all placeholder:text-slate-400 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 sm:h-11 sm:px-4',
                errors.email && 'border-rose-400 focus:border-rose-500 focus:ring-rose-500/20',
              )}
              {...register('email')}
            />
          </div>
          {errors.email?.message && (
            <p className="text-xs font-medium text-rose-600">{errors.email.message}</p>
          )}
        </div>

        {/* Password Field */}
        <div className="space-y-1.5">
          <label htmlFor="password" className="block text-sm font-semibold text-navy-950">
            Password
          </label>
          <div className="group flex items-center gap-2 sm:gap-2.5">
            <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-brand-600 transition-colors duration-150 group-focus-within:bg-blue-100 sm:h-11 sm:w-11">
              <Lock className="h-4 w-4 sm:h-5 sm:w-5" />
            </span>
            <div className="relative min-w-0 flex-1">
              <input
                id="password"
                type={showPassword ? 'text' : 'password'}
                placeholder="••••••••••••"
                className={cn(
                  'h-10 w-full rounded-xl border border-slate-200 bg-slate-50/80 pl-3.5 pr-10 text-sm text-slate-900 transition-all placeholder:text-slate-400 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 sm:h-11 sm:pl-4 sm:pr-11',
                  errors.password && 'border-rose-400 focus:border-rose-500 focus:ring-rose-500/20',
                )}
                {...register('password')}
              />
              <button
                type="button"
                onClick={() => setShowPassword((prev) => !prev)}
                aria-label={showPassword ? 'Hide password' : 'Show password'}
                className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 transition-colors hover:text-slate-600"
              >
                {showPassword ? <Eye className="h-4 w-4" /> : <EyeOff className="h-4 w-4" />}
              </button>
            </div>
          </div>
          {errors.password?.message && (
            <p className="text-xs font-medium text-rose-600">{errors.password.message}</p>
          )}
        </div>

        <div className="flex justify-end">
          <Link
            to="/forgot-password"
            className="text-xs font-semibold text-brand-600 transition-colors hover:text-brand-700 hover:underline"
          >
            Forgot password?
          </Link>
        </div>

        <Button
          type="submit"
          isLoading={isSubmitting}
          className="h-11 w-full rounded-xl bg-gradient-to-r from-[#2563EB] to-[#0B2A6F] text-sm font-semibold shadow-md shadow-blue-900/20 hover:-translate-y-0.5 hover:shadow-lg"
        >
          <LogIn className="h-4 w-4" />
          <span>Sign In</span>
        </Button>
      </form>

      <div className="pt-2 text-center text-sm text-slate-600">
        <p>
          New student?{' '}
          <Link
            to="/register/student"
            className="font-semibold text-brand-600 transition-colors hover:text-brand-700 hover:underline"
          >
            Register as Student
          </Link>
        </p>
        <p className="mt-1.5">
          Hiring for a company?{' '}
          <Link
            to="/register/recruiter"
            className="font-semibold text-brand-600 transition-colors hover:text-brand-700 hover:underline"
          >
            Register as Recruiter
          </Link>
        </p>
      </div>
    </div>
  );
}
