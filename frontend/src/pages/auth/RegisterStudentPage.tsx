import { useEffect, useMemo, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Link, useNavigate } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { FormInput } from '../../components/forms/FormInput';
import { FormSelect } from '../../components/forms/FormSelect';
import { useToast } from '../../context/ToastContext';
import { authReader } from '../../services/authReader';
import type { RegistrationOptions } from '../../types/auth.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import {
  studentRegisterSchema,
  type StudentRegisterFormValues,
} from '../../validations/auth.schema';

export function RegisterStudentPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [options, setOptions] = useState<RegistrationOptions | null>(null);
  const [optionsError, setOptionsError] = useState<string | null>(null);
  const [serverError, setServerError] = useState<string | null>(null);

  const {
    register,
    watch,
    setValue,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<StudentRegisterFormValues>({
    resolver: zodResolver(studentRegisterSchema),
    defaultValues: { graduationYear: 2026 },
  });

  const selectedDepartmentId = Number(watch('departmentId') || 0);

  useEffect(() => {
    const controller = new AbortController();
    authReader
      .getRegistrationOptions(controller.signal)
      .then((data) => {
        setOptions(data);
        setOptionsError(null);
      })
      .catch((error) => {
        if (!controller.signal.aborted) {
          setOptionsError(extractErrorMessage(error, 'Failed to load colleges and departments.'));
        }
      });

    return () => controller.abort();
  }, []);

  const filteredCourses = useMemo(() => {
    if (!options) return [];
    if (!selectedDepartmentId) return options.courses;
    return options.courses.filter((c) => c.departmentId === selectedDepartmentId);
  }, [options, selectedDepartmentId]);

  const onSubmit = async (values: StudentRegisterFormValues) => {
    setServerError(null);
    try {
      await authReader.registerStudent(values);
      showToast('Student account created. Please sign in.', 'success');
      navigate('/login');
    } catch (error) {
      setServerError(extractErrorMessage(error, 'Student registration failed.'));
    }
  };

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-xl font-semibold text-slate-900">Student Registration</h2>
        <p className="mt-1 text-sm text-slate-500">Create your campus placement profile.</p>
      </div>

      {optionsError && (
        <div className="rounded-lg border border-amber-200 bg-amber-50 px-3.5 py-2.5 text-sm text-amber-800">
          {optionsError}
        </div>
      )}

      {serverError && (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {serverError}
        </div>
      )}

      {!options && !optionsError ? (
        <LoadingSpinner label="Loading colleges and courses..." />
      ) : (
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-3.5">
          <FormInput
            label="Full Name"
            placeholder="Aarav Kumar"
            error={errors.fullName?.message}
            {...register('fullName')}
          />
          <FormInput
            label="Email"
            type="email"
            placeholder="aarav@college.edu"
            error={errors.email?.message}
            {...register('email')}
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
              label="Phone Number"
              placeholder="9876543210"
              error={errors.phoneNumber?.message}
              {...register('phoneNumber')}
            />
            <FormInput
              label="Graduation Year"
              type="number"
              error={errors.graduationYear?.message}
              {...register('graduationYear')}
            />
          </div>
          <FormSelect
            label="College"
            placeholder="Select College"
            options={(options?.colleges ?? []).map((c) => ({ value: c.id, label: c.name }))}
            error={errors.collegeId?.message}
            {...register('collegeId')}
          />
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <FormSelect
              label="Department"
              placeholder="Select Department"
              options={(options?.departments ?? []).map((d) => ({ value: d.id, label: d.name }))}
              error={errors.departmentId?.message}
              {...register('departmentId', {
                onChange: () => setValue('courseId', 0 as unknown as number),
              })}
            />
            <FormSelect
              label="Course"
              placeholder="Select Course"
              options={filteredCourses.map((c) => ({ value: c.id, label: c.name }))}
              error={errors.courseId?.message}
              {...register('courseId')}
            />
          </div>
          <Button type="submit" isLoading={isSubmitting} className="w-full py-2.5">
            Register Student Account
          </Button>
        </form>
      )}

      <p className="text-center text-sm text-slate-600">
        Already have an account?{' '}
        <Link to="/login" className="font-medium text-brand-600 hover:underline">
          Sign in
        </Link>
      </p>
    </div>
  );
}
