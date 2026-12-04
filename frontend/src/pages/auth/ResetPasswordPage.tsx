import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { FormInput } from '../../components/forms/FormInput';
import { useToast } from '../../context/ToastContext';
import { authReader } from '../../services/authReader';
import { extractErrorMessage } from '../../utils/errorHandler';
import {
  resetPasswordSchema,
  type ResetPasswordFormValues,
} from '../../validations/auth.schema';

export function ResetPasswordPage() {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [serverError, setServerError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<ResetPasswordFormValues>({
    resolver: zodResolver(resetPasswordSchema),
    defaultValues: { token: searchParams.get('token') ?? '' },
  });

  const onSubmit = async (values: ResetPasswordFormValues) => {
    setServerError(null);
    try {
      await authReader.resetPassword(values.token, values.newPassword);
      showToast('Password updated. You can now sign in.', 'success');
      navigate('/login');
    } catch (error) {
      setServerError(extractErrorMessage(error, 'Failed to reset password.'));
    }
  };

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-xl font-semibold text-slate-900">Reset Password</h2>
        <p className="mt-1 text-sm text-slate-500">Set a new password for your CampusConnect account.</p>
      </div>

      {serverError && (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {serverError}
        </div>
      )}

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
        <FormInput
          label="Reset Token"
          placeholder="Paste reset token"
          error={errors.token?.message}
          {...register('token')}
        />
        <FormInput
          label="New Password"
          type="password"
          placeholder="Min. 8 characters"
          error={errors.newPassword?.message}
          {...register('newPassword')}
        />
        <FormInput
          label="Confirm New Password"
          type="password"
          placeholder="Repeat new password"
          error={errors.confirmPassword?.message}
          {...register('confirmPassword')}
        />
        <Button type="submit" isLoading={isSubmitting} className="w-full py-2.5">
          Update Password
        </Button>
      </form>

      <p className="text-center text-sm text-slate-600">
        <Link to="/login" className="font-medium text-brand-600 hover:underline">
          Back to Sign In
        </Link>
      </p>
    </div>
  );
}
