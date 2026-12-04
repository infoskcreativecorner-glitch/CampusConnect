import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { FormInput } from '../../components/forms/FormInput';
import { useToast } from '../../context/ToastContext';
import { recruiterReader } from '../../services/recruiterReader';
import type { RecruiterCompanyProfile } from '../../types/recruiter.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { recruiterCompanySchema, type RecruiterCompanyFormValues } from '../../validations/recruiter.schema';

export function CompanyProfilePage() {
  const { showToast } = useToast();
  const [profile, setProfile] = useState<RecruiterCompanyProfile | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const {
    register,
    reset,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<RecruiterCompanyFormValues>({
    resolver: zodResolver(recruiterCompanySchema),
  });

  useEffect(() => {
    const controller = new AbortController();
    recruiterReader
      .getCompanyProfile(controller.signal)
      .then((data) => {
        setProfile(data);
        reset({
          recruiterName: data.recruiterName,
          phoneNumber: data.phoneNumber ?? '',
          designation: data.designation,
          companyName: data.companyName,
          registrationNumber: data.registrationNumber ?? '',
          website: data.website ?? '',
          industry: data.industry ?? '',
          location: data.location ?? '',
          description: data.description ?? '',
        });
        setError(null);
      })
      .catch((err) => {
        if (!controller.signal.aborted) setError(extractErrorMessage(err, 'Failed to load company profile.'));
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [reset]);

  const onSubmit = async (values: RecruiterCompanyFormValues) => {
    try {
      const updated = await recruiterReader.updateCompanyProfile(values);
      setProfile(updated);
      showToast('Company profile updated successfully.', 'success');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update company profile.'), 'error');
    }
  };

  if (loading) return <LoadingSpinner label="Loading company profile..." />;

  return (
    <div className="space-y-6">
      {error && (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-700">
          {error}
        </div>
      )}

      {profile && (
        <Card
          title="Company & Recruiter Profile"
          subtitle={`Official Email: ${profile.officialEmail}`}
          action={
            <div className="flex items-center gap-2">
              <StatusBadge label={`Recruiter: ${profile.approvalStatus}`} variant={profile.approvalStatus === 'Approved' ? 'success' : 'warning'} />
              <StatusBadge
                label={`Company: ${profile.verificationStatus}`}
                variant={profile.verificationStatus === 'Verified' ? 'success' : profile.verificationStatus === 'Rejected' ? 'danger' : 'warning'}
              />
            </div>
          }
        >
          <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
              <FormInput label="Recruiter Name" error={errors.recruiterName?.message} {...register('recruiterName')} />
              <FormInput label="Designation" error={errors.designation?.message} {...register('designation')} />
              <FormInput label="Phone Number" error={errors.phoneNumber?.message} {...register('phoneNumber')} />
              <FormInput label="Company Name" error={errors.companyName?.message} {...register('companyName')} />
              <FormInput label="Registration Number" placeholder="CIN / Reg No." error={errors.registrationNumber?.message} {...register('registrationNumber')} />
              <FormInput label="Company Website" placeholder="https://company.com" error={errors.website?.message} {...register('website')} />
              <FormInput label="Industry" placeholder="Software & IT Services" error={errors.industry?.message} {...register('industry')} />
              <FormInput label="Headquarters / Location" placeholder="Chennai, India" error={errors.location?.message} {...register('location')} />
            </div>
            <div>
              <label className="mb-1.5 block text-sm font-medium text-slate-700">Company Description</label>
              <textarea
                rows={4}
                className="w-full rounded-lg border border-slate-300 p-3 text-sm focus:border-brand-600 focus:outline-none"
                placeholder="Tell students about your company, culture, and hiring roles..."
                {...register('description')}
              />
            </div>
            <div className="flex justify-end">
              <Button type="submit" isLoading={isSubmitting}>
                Save Company Profile
              </Button>
            </div>
          </form>
        </Card>
      )}
    </div>
  );
}
