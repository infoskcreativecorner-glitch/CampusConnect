import { useContext, useEffect, useRef, useState, type ChangeEvent } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Camera, Trash2, Upload } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { FormInput } from '../../components/forms/FormInput';
import { FormSelect } from '../../components/forms/FormSelect';
import { AuthContext } from '../../context/AuthContext';
import { useToast } from '../../context/ToastContext';
import { studentReader } from '../../services/studentReader';
import type { StudentProfile } from '../../types/student.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { resolveMediaUrl } from '../../utils/mediaUrl';
import { studentProfileSchema, type StudentProfileFormValues } from '../../validations/student.schema';

const MAX_PHOTO_BYTES = 2 * 1024 * 1024;
const ALLOWED_PHOTO_TYPES = ['image/jpeg', 'image/png', 'image/webp'];

export function StudentProfilePage() {
  const auth = useContext(AuthContext);
  const { showToast } = useToast();
  const fileInputRef = useRef<HTMLInputElement>(null);
  const [profile, setProfile] = useState<StudentProfile | null>(null);
  const [loading, setLoading] = useState(true);
  const [uploadingPhoto, setUploadingPhoto] = useState(false);
  const [photoError, setPhotoError] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const {
    register,
    reset,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<StudentProfileFormValues>({
    resolver: zodResolver(studentProfileSchema),
  });

  useEffect(() => {
    const controller = new AbortController();
    studentReader
      .getProfile(controller.signal)
      .then((data) => {
        setProfile(data);
        setPhotoError(false);
        auth?.updateUser({
          fullName: data.fullName,
          profilePhotoUrl: data.profilePhotoUrl ?? null,
        });
        reset({
          fullName: data.fullName,
          phoneNumber: data.phoneNumber ?? '',
          registerNumber: data.registerNumber ?? '',
          gender: data.gender ?? '',
          dateOfBirth: data.dateOfBirth ? data.dateOfBirth.slice(0, 10) : '',
          address: data.address ?? '',
          linkedInUrl: data.linkedInUrl ?? '',
          gitHubUrl: data.gitHubUrl ?? '',
          portfolioUrl: data.portfolioUrl ?? '',
          experienceMonths: data.experienceMonths,
        });
        setError(null);
      })
      .catch((err) => {
        if (!controller.signal.aborted) setError(extractErrorMessage(err, 'Failed to load profile.'));
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [reset]);

  const handlePhotoSelect = async (event: ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    event.target.value = '';
    if (!file) return;

    if (!ALLOWED_PHOTO_TYPES.includes(file.type)) {
      showToast('Please select a JPG, PNG, or WEBP image.', 'error');
      return;
    }

    if (file.size > MAX_PHOTO_BYTES) {
      showToast('Profile photo must be 2 MB or smaller.', 'error');
      return;
    }

    setUploadingPhoto(true);
    try {
      const updated = await studentReader.uploadProfilePhoto(file);
      setProfile(updated);
      setPhotoError(false);
      auth?.updateUser({ profilePhotoUrl: updated.profilePhotoUrl ?? null });
      showToast('Profile photo updated.', 'success');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to upload profile photo.'), 'error');
    } finally {
      setUploadingPhoto(false);
    }
  };

  const handlePhotoRemove = async () => {
    setUploadingPhoto(true);
    try {
      const updated = await studentReader.removeProfilePhoto();
      setProfile(updated);
      setPhotoError(false);
      auth?.updateUser({ profilePhotoUrl: null });
      showToast('Profile photo removed.', 'success');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to remove profile photo.'), 'error');
    } finally {
      setUploadingPhoto(false);
    }
  };

  const onSubmit = async (values: StudentProfileFormValues) => {
    try {
      const updated = await studentReader.updateProfile(values);
      setProfile(updated);
      auth?.updateUser({ fullName: updated.fullName });
      showToast('Profile updated successfully.', 'success');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update profile.'), 'error');
    }
  };

  if (loading) return <LoadingSpinner label="Loading profile..." />;

  const resolvedPhotoUrl = resolveMediaUrl(profile?.profilePhotoUrl);
  const initials = (profile?.fullName ?? 'S')
    .split(' ')
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase() ?? '')
    .join('');

  return (
    <div className="space-y-6">
      {error && (
        <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-700">
          {error}
        </div>
      )}

      {profile && (
        <Card
          title="My Student Profile"
          subtitle={`${profile.collegeName} · ${profile.departmentName} · ${profile.courseName} (Batch ${profile.graduationYear})`}
          action={
            <StatusBadge
              label={profile.placementStatus}
              variant={profile.placementStatus === 'Placed' ? 'success' : 'info'}
            />
          }
        >
          {/* Profile Photo Section */}
          <div className="mb-6 flex flex-col items-start justify-between gap-4 rounded-2xl border border-blue-100/90 bg-gradient-to-r from-[#EFF6FF] via-[#F8FAFC] to-[#DBEAFE]/50 p-4 sm:flex-row sm:items-center sm:p-5">
            <div className="flex items-center gap-4">
              <div className="group relative shrink-0">
                {resolvedPhotoUrl && !photoError ? (
                  <img
                    src={resolvedPhotoUrl}
                    alt={`${profile.fullName} profile photo`}
                    onError={() => setPhotoError(true)}
                    className="h-20 w-20 rounded-full object-cover ring-4 ring-white shadow-md transition-transform duration-200 group-hover:scale-[1.03] sm:h-24 sm:w-24"
                  />
                ) : (
                  <div className="flex h-20 w-20 items-center justify-center rounded-full bg-gradient-to-br from-[#0B1D42] to-[#2563EB] text-2xl font-bold text-white ring-4 ring-white shadow-md sm:h-24 sm:w-24">
                    {initials}
                  </div>
                )}

                <button
                  type="button"
                  onClick={() => fileInputRef.current?.click()}
                  disabled={uploadingPhoto}
                  aria-label="Change profile photo"
                  className="absolute -bottom-1 -right-1 flex h-8 w-8 items-center justify-center rounded-full border-2 border-white bg-brand-600 text-white shadow-sm transition-all duration-150 hover:scale-105 hover:bg-brand-700 disabled:opacity-60"
                >
                  <Camera className="h-4 w-4" />
                </button>
              </div>

              <div>
                <h3 className="text-base font-bold text-navy-950">{profile.fullName}</h3>
                <p className="text-xs font-medium text-slate-600">
                  {profile.registerNumber ? `Reg. No: ${profile.registerNumber} · ` : ''}
                  {profile.courseName}
                </p>
                <p className="mt-1 text-[11px] text-slate-500">
                  Upload a professional headshot (JPG, PNG, or WEBP, max 2 MB).
                </p>
              </div>
            </div>

            <div className="flex flex-wrap items-center gap-2.5">
              <input
                ref={fileInputRef}
                type="file"
                accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp"
                onChange={handlePhotoSelect}
                className="hidden"
              />
              <Button
                type="button"
                variant="secondary"
                isLoading={uploadingPhoto}
                onClick={() => fileInputRef.current?.click()}
              >
                <Upload className="h-4 w-4" />
                <span>{profile.profilePhotoUrl ? 'Change Photo' : 'Upload Photo'}</span>
              </Button>
              {profile.profilePhotoUrl && (
                <Button
                  type="button"
                  variant="ghost"
                  disabled={uploadingPhoto}
                  onClick={handlePhotoRemove}
                  className="text-rose-600 hover:bg-rose-50 hover:text-rose-700"
                >
                  <Trash2 className="h-4 w-4" />
                  <span>Remove</span>
                </Button>
              )}
            </div>
          </div>

          <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
              <FormInput label="Full Name" error={errors.fullName?.message} {...register('fullName')} />
              <FormInput label="Email" value={profile.email} disabled className="bg-slate-50 text-slate-500" />
              <FormInput label="Phone Number" error={errors.phoneNumber?.message} {...register('phoneNumber')} />
              <FormInput label="Register / Roll Number" placeholder="23CS001" error={errors.registerNumber?.message} {...register('registerNumber')} />
              <FormSelect
                label="Gender"
                options={[
                  { value: 'Male', label: 'Male' },
                  { value: 'Female', label: 'Female' },
                  { value: 'Other', label: 'Other' },
                  { value: 'PreferNotToSay', label: 'Prefer not to say' },
                ]}
                error={errors.gender?.message}
                {...register('gender')}
              />
              <FormInput label="Date of Birth" type="date" error={errors.dateOfBirth?.message} {...register('dateOfBirth')} />
              <FormInput label="Experience (Months)" type="number" error={errors.experienceMonths?.message} {...register('experienceMonths')} />
              <FormInput label="Address" placeholder="City, State" error={errors.address?.message} {...register('address')} />
              <FormInput label="LinkedIn URL" placeholder="https://linkedin.com/in/..." error={errors.linkedInUrl?.message} {...register('linkedInUrl')} />
              <FormInput label="GitHub URL" placeholder="https://github.com/..." error={errors.gitHubUrl?.message} {...register('gitHubUrl')} />
            </div>
            <FormInput label="Portfolio URL" placeholder="https://portfolio.dev" error={errors.portfolioUrl?.message} {...register('portfolioUrl')} />
            <div className="flex justify-end">
              <Button type="submit" isLoading={isSubmitting}>
                Save Profile
              </Button>
            </div>
          </form>
        </Card>
      )}
    </div>
  );
}
