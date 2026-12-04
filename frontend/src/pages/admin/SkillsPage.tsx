import { useCallback, useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Plus } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { Modal } from '../../components/common/Modal';
import { StatusBadge } from '../../components/common/StatusBadge';
import { FormInput } from '../../components/forms/FormInput';
import { FormSelect } from '../../components/forms/FormSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { useToast } from '../../context/ToastContext';
import { adminReader } from '../../services/adminReader';
import type { AdminSkill } from '../../types/admin.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { skillSchema, type SkillFormValues } from '../../validations/admin.schema';

export function SkillsPage() {
  const { showToast } = useToast();
  const [skills, setSkills] = useState<AdminSkill[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<AdminSkill | null>(null);

  const {
    register,
    reset,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<SkillFormValues>({
    resolver: zodResolver(skillSchema),
    defaultValues: { category: 'Technical', isActive: true },
  });

  const loadSkills = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    adminReader
      .getSkills(signal)
      .then((res) => {
        setSkills(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load skills.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    loadSkills(controller.signal);
    return () => controller.abort();
  }, [loadSkills]);

  const openCreate = () => {
    setEditing(null);
    reset({ name: '', category: 'Technical', isActive: true });
    setModalOpen(true);
  };

  const openEdit = (skill: AdminSkill) => {
    setEditing(skill);
    reset({ name: skill.name, category: skill.category, isActive: skill.isActive });
    setModalOpen(true);
  };

  const onSubmit = async (values: SkillFormValues) => {
    try {
      await adminReader.saveSkill(editing ? editing.id : null, values);
      showToast(`Skill ${editing ? 'updated' : 'created'} successfully.`, 'success');
      setModalOpen(false);
      loadSkills();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to save skill.'), 'error');
    }
  };

  const columns: TableColumn<AdminSkill>[] = [
    { key: 'name', header: 'Skill Name', render: (s) => <span className="font-medium text-slate-900">{s.name}</span> },
    {
      key: 'category',
      header: 'Category',
      render: (s) => <StatusBadge label={s.category} variant={s.category === 'Technical' ? 'info' : 'neutral'} />,
    },
    { key: 'usage', header: 'Students', render: (s) => s.studentUsageCount },
    {
      key: 'status',
      header: 'Status',
      render: (s) => <StatusBadge label={s.isActive ? 'Active' : 'Inactive'} variant={s.isActive ? 'success' : 'danger'} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (s) => (
        <Button variant="secondary" onClick={() => openEdit(s)}>
          Edit
        </Button>
      ),
    },
  ];

  return (
    <Card
      title="Skills Catalog"
      subtitle="Manage technical and soft skills used in eligibility matching"
      action={
        <Button onClick={openCreate}>
          <Plus className="h-4 w-4" />
          Add Skill
        </Button>
      }
    >
      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {loading ? (
        <LoadingSpinner label="Loading skills..." />
      ) : (
        <DataTable columns={columns} rows={skills} rowKey={(s) => s.id} emptyMessage="No skills configured." />
      )}

      <Modal open={modalOpen} title={editing ? 'Edit Skill' : 'Add Skill'} onClose={() => setModalOpen(false)}>
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
          <FormInput label="Skill Name" placeholder="Docker" error={errors.name?.message} {...register('name')} />
          <FormSelect
            label="Category"
            options={[
              { value: 'Technical', label: 'Technical' },
              { value: 'Soft', label: 'Soft' },
            ]}
            error={errors.category?.message}
            {...register('category')}
          />
          <label className="flex items-center gap-2 text-sm text-slate-700">
            <input type="checkbox" className="h-4 w-4 rounded border-slate-300" {...register('isActive')} />
            Active
          </label>
          <div className="flex justify-end gap-2">
            <Button type="button" variant="secondary" onClick={() => setModalOpen(false)}>
              Cancel
            </Button>
            <Button type="submit" isLoading={isSubmitting}>
              Save Skill
            </Button>
          </div>
        </form>
      </Modal>
    </Card>
  );
}
