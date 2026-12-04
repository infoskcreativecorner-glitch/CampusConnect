import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Link } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { FormInput } from '../../components/forms/FormInput';
import { authReader } from '../../services/authReader';
import { extractErrorMessage } from '../../utils/errorHandler';
import {
  forgotPasswordSchema,
  type ForgotPasswordFormValues,
} from '../../validations/auth.schema';

export function ForgotPasswordPage() {
  const [serverError, setServerError] = useState<string | null>(null);
  const [resultMessage, setResultMessage] = useState<string | null>(null);
  const [devToken, setDevToken] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<ForgotPasswordFormValues>({
    resolver: zodResolver(forgotPasswordSchema),
  });

  const onSubmit = async (values: ForgotPasswordFormValues) => {
    setServerError(null);
    try {
      const result = await authReader.forgotPassword(values.email);
      setResultMessage(result.message);
      setDevToken(result.devResetToken ?? null);
    } catch (error) {
      setServerError(extractErrorMessage(error, 'Failed to request password reset.'));
    }
  };

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-xl font-semibold text-slate-900">Forgot Password</h2>
        <p className="mt-1 text-sm text-slate-500">
          Enter your registered email to receive password reset instructions.
        </p>
      </div>

      {serverError && (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {serverError}
        </div>
      )}

      {resultMessage ? (
        <div className="space-y-3 rounded-lg border border-blue-200 bg-blue-50 p-4 text-sm text-blue-900">
          <p>{resultMessage}</p>
          {devToken && (
            <p className="break-all text-xs">
              Dev Reset Token: <code className="font-semibold">{devToken}</code> —{' '}
              <Link to={`/reset-password?token=${encodeURIComponent(devToken)}`} className="underline">
                Reset now
              </Link>
            </p>
          )}
        </div>
      ) : (
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
          <FormInput
            label="Email Address"
            type="email"
            placeholder="you@college.edu"
            error={errors.email?.message}
            {...register('email')}
          />
          <Button type="submit" isLoading={isSubmitting} className="w-full py-2.5">
            Send Reset Link
          </Button>
        </form>
      )}

      <p className="text-center text-sm text-slate-600">
        Remembered your password?{' '}
        <Link to="/login" className="font-medium text-brand-600 hover:underline">
          Back to Sign In
        </Link>
      </p>
    </div>
  );
}
