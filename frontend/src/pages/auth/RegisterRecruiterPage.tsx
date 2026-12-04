import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Link, useNavigate } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { FormInput } from '../../components/forms/FormInput';
import { useToast } from '../../context/ToastContext';
import { authReader } from '../../services/authReader';
import { extractErrorMessage } from '../../utils/errorHandler';
import {
  recruiterRegisterSchema,
  type RecruiterRegisterFormValues,
} from '../../validations/auth.schema';

export function RegisterRecruiterPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [serverError, setServerError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<RecruiterRegisterFormValues>({
    resolver: zodResolver(recruiterRegisterSchema),
  });

  const onSubmit = async (values: RecruiterRegisterFormValues) => {
    setServerError(null);
    try {
      await authReader.registerRecruiter(values);
      showToast('Registration submitted! Pending Admin approval.', 'success');
      navigate('/login');
    } catch (error) {
      setServerError(extractErrorMessage(error, 'Recruiter registration failed.'));
    }
  };

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-xl font-semibold text-slate-900">Recruiter Registration</h2>
        <p className="mt-1 text-sm text-slate-500">
          Recruiter accounts remain pending until approved by the Placement Admin.
        </p>
      </div>

      {serverError && (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {serverError}
        </div>
      )}

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-3.5">
        <FormInput
          label="Recruiter Name"
          placeholder="Priya Nair"
          error={errors.recruiterName?.message}
          {...register('recruiterName')}
        />
        <FormInput
          label="Official Email"
          type="email"
          placeholder="priya@company.com"
          error={errors.officialEmail?.message}
          {...register('officialEmail')}
        />
        <FormInput
          label="Password"
          type="password"
          placeholder="Min. 8 characters"
          error={errors.password?.message}
          {...register('password')}
        />
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          <FormInput
            label="Phone"
            placeholder="9876543210"
            error={errors.phone?.message}
            {...register('phone')}
          />
          <FormInput
            label="Designation"
            placeholder="HR Lead"
            error={errors.designation?.message}
            {...register('designation')}
          />
        </div>
        <FormInput
          label="Company Name"
          placeholder="ABC Technologies"
          error={errors.companyName?.message}
          {...register('companyName')}
        />
        <FormInput
          label="Company Website"
          placeholder="https://abctech.com"
          error={errors.companyWebsite?.message}
          {...register('companyWebsite')}
        />
        <Button type="submit" isLoading={isSubmitting} className="w-full py-2.5">
          Submit for Admin Approval
        </Button>
      </form>

      <p className="text-center text-sm text-slate-600">
        Already approved?{' '}
        <Link to="/login" className="font-medium text-brand-600 hover:underline">
          Sign in
        </Link>
      </p>
    </div>
  );
}
