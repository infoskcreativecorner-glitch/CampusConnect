import { useCallback, useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { GraduationCap, Plus } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { Modal } from '../../components/common/Modal';
import { StatusBadge } from '../../components/common/StatusBadge';
import { FormInput } from '../../components/forms/FormInput';
import { FormSelect } from '../../components/forms/FormSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { useToast } from '../../context/ToastContext';
import { studentReader } from '../../services/studentReader';
import type { AcademicRecord } from '../../types/student.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { academicRecordSchema, type AcademicRecordFormValues } from '../../validations/student.schema';

export function AcademicDetailsPage() {
  const { showToast } = useToast();
  const [records, setRecords] = useState<AcademicRecord[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [modalOpen, setModalOpen] = useState(false);

  const {
    register,
    reset,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<AcademicRecordFormValues>({
    resolver: zodResolver(academicRecordSchema),
    defaultValues: {
      qualificationLevel: 'UG',
      activeArrears: 0,
      totalBacklogsHistory: 0,
      isCurrent: true,
    },
  });

  const loadRecords = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    studentReader
      .getAcademicRecords(signal)
      .then((data) => {
        setRecords(data);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load academic records.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    loadRecords(controller.signal);
    return () => controller.abort();
  }, [loadRecords]);

  const openAdd = () => {
    reset({
      qualificationLevel: 'UG',
      institutionName: '',
      boardOrUniversity: '',
      cgpa: '',
      percentage: '',
      activeArrears: 0,
      totalBacklogsHistory: 0,
      passingYear: 2026,
      isCurrent: true,
    });
    setModalOpen(true);
  };

  const openEdit = (rec: AcademicRecord) => {
    reset({
      qualificationLevel: rec.qualificationLevel,
      institutionName: rec.institutionName,
      boardOrUniversity: rec.boardOrUniversity ?? '',
      cgpa: rec.cgpa ?? '',
      percentage: rec.percentage ?? '',
      activeArrears: rec.activeArrears,
      totalBacklogsHistory: rec.totalBacklogsHistory,
      passingYear: rec.passingYear ?? '',
      isCurrent: rec.isCurrent,
    });
    setModalOpen(true);
  };

  const onSubmit = async (values: AcademicRecordFormValues) => {
    try {
      await studentReader.saveAcademicRecord(values);
      showToast('Academic record saved (pending Admin verification).', 'success');
      setModalOpen(false);
      loadRecords();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to save academic record.'), 'error');
    }
  };

  const columns: TableColumn<AcademicRecord>[] = [
    {
      key: 'level',
      header: 'Qualification',
      render: (r) => (
        <div className="flex items-center gap-2">
          <span className="font-semibold text-navy-900">{r.qualificationLevel}</span>
          {r.isCurrent && <StatusBadge label="Current" variant="info" />}
        </div>
      ),
    },
    {
      key: 'institution',
      header: 'Institution / Board',
      render: (r) => (
        <div>
          <p className="text-slate-900">{r.institutionName}</p>
          <p className="text-xs text-slate-500">{r.boardOrUniversity || '—'} · {r.passingYear ?? '—'}</p>
        </div>
      ),
    },
    {
      key: 'score',
      header: 'Score / Arrears',
      render: (r) => (
        <div>
          <p className="font-medium text-slate-900">
            {r.cgpa !== null && r.cgpa !== undefined ? `${r.cgpa} CGPA` : `${r.percentage ?? '—'}%`}
          </p>
          <p className="text-xs text-slate-500">Active Arrears: {r.activeArrears}</p>
        </div>
      ),
    },
    {
      key: 'verified',
      header: 'Verification',
      render: (r) => (
        <StatusBadge label={r.isVerified ? 'Verified' : 'Pending Verification'} variant={r.isVerified ? 'success' : 'warning'} />
      ),
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (r) => (
        <Button variant="secondary" onClick={() => openEdit(r)}>
          Edit
        </Button>
      ),
    },
  ];

  return (
    <Card
      title="Academic Details"
      subtitle="Add your 10th, 12th, Diploma, UG, and PG academic records for eligibility checking"
      action={
        <Button onClick={openAdd}>
          <Plus className="h-4 w-4" />
          Add / Update Qualification
        </Button>
      }
    >
      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {loading ? (
        <LoadingSpinner label="Loading academic records..." />
      ) : records.length === 0 ? (
        <EmptyState
          icon={GraduationCap}
          title="No academic records added"
          description="Add your current degree CGPA and active arrears so the Smart Eligibility Checker can evaluate jobs."
          action={<Button onClick={openAdd}>Add Academic Record</Button>}
        />
      ) : (
        <DataTable columns={columns} rows={records} rowKey={(r) => r.id} />
      )}

      <Modal open={modalOpen} title="Save Academic Qualification" onClose={() => setModalOpen(false)}>
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-3.5">
          <FormSelect
            label="Qualification Level"
            options={[
              { value: 'Class10', label: 'Class 10' },
              { value: 'Class12', label: 'Class 12' },
              { value: 'Diploma', label: 'Diploma' },
              { value: 'UG', label: 'UG (Undergraduate)' },
              { value: 'PG', label: 'PG (Postgraduate)' },
            ]}
            error={errors.qualificationLevel?.message}
            {...register('qualificationLevel')}
          />
          <FormInput label="Institution Name" placeholder="CampusConnect Institute of Technology" error={errors.institutionName?.message} {...register('institutionName')} />
          <FormInput label="Board / University" placeholder="Anna University / CBSE" error={errors.boardOrUniversity?.message} {...register('boardOrUniversity')} />
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
            <FormInput label="CGPA (0-10)" type="number" step="0.01" error={errors.cgpa?.message} {...register('cgpa')} />
            <FormInput label="Percentage" type="number" step="0.01" error={errors.percentage?.message} {...register('percentage')} />
            <FormInput label="Passing Year" type="number" error={errors.passingYear?.message} {...register('passingYear')} />
          </div>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <FormInput label="Active Arrears" type="number" error={errors.activeArrears?.message} {...register('activeArrears')} />
            <FormInput label="Total Backlog History" type="number" error={errors.totalBacklogsHistory?.message} {...register('totalBacklogsHistory')} />
          </div>
          <label className="flex items-center gap-2 text-sm text-slate-700">
            <input type="checkbox" className="h-4 w-4 rounded border-slate-300" {...register('isCurrent')} />
            Mark as my current primary degree for placement eligibility
          </label>
          <div className="flex justify-end gap-2 pt-2">
            <Button type="button" variant="secondary" onClick={() => setModalOpen(false)}>
              Cancel
            </Button>
            <Button type="submit" isLoading={isSubmitting}>
              Save Record
            </Button>
          </div>
        </form>
      </Modal>
    </Card>
  );
}
