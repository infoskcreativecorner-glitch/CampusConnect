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
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { useToast } from '../../context/ToastContext';
import { adminReader } from '../../services/adminReader';
import type { AdminDepartment } from '../../types/admin.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { departmentSchema, type DepartmentFormValues } from '../../validations/admin.schema';

export function DepartmentsPage() {
  const { showToast } = useToast();
  const [departments, setDepartments] = useState<AdminDepartment[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<AdminDepartment | null>(null);

  const {
    register,
    reset,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<DepartmentFormValues>({
    resolver: zodResolver(departmentSchema),
    defaultValues: { isActive: true },
  });

  const loadDepartments = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    adminReader
      .getDepartments(signal)
      .then((res) => {
        setDepartments(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load departments.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    loadDepartments(controller.signal);
    return () => controller.abort();
  }, [loadDepartments]);

  const openCreate = () => {
    setEditing(null);
    reset({ name: '', code: '', isActive: true });
    setModalOpen(true);
  };

  const openEdit = (dept: AdminDepartment) => {
    setEditing(dept);
    reset({ name: dept.name, code: dept.code, isActive: dept.isActive });
    setModalOpen(true);
  };

  const onSubmit = async (values: DepartmentFormValues) => {
    try {
      await adminReader.saveDepartment(editing ? editing.id : null, values);
      showToast(`Department ${editing ? 'updated' : 'created'} successfully.`, 'success');
      setModalOpen(false);
      loadDepartments();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to save department.'), 'error');
    }
  };

  const columns: TableColumn<AdminDepartment>[] = [
    { key: 'code', header: 'Code', render: (d) => <span className="font-semibold text-navy-900">{d.code}</span> },
    { key: 'name', header: 'Department Name', render: (d) => d.name },
    { key: 'courses', header: 'Courses / Students', render: (d) => `${d.courseCount} courses · ${d.studentCount} students` },
    {
      key: 'status',
      header: 'Status',
      render: (d) => <StatusBadge label={d.isActive ? 'Active' : 'Inactive'} variant={d.isActive ? 'success' : 'danger'} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (d) => (
        <Button variant="secondary" onClick={() => openEdit(d)}>
          Edit
        </Button>
      ),
    },
  ];

  return (
    <Card
      title="Departments"
      subtitle="Manage academic departments across the campus"
      action={
        <Button onClick={openCreate}>
          <Plus className="h-4 w-4" />
          Add Department
        </Button>
      }
    >
      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {loading ? (
        <LoadingSpinner label="Loading departments..." />
      ) : (
        <DataTable columns={columns} rows={departments} rowKey={(d) => d.id} emptyMessage="No departments configured." />
      )}

      <Modal open={modalOpen} title={editing ? 'Edit Department' : 'Add Department'} onClose={() => setModalOpen(false)}>
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
          <FormInput label="Department Name" placeholder="Computer Science and Engineering" error={errors.name?.message} {...register('name')} />
          <FormInput label="Code" placeholder="CSE" error={errors.code?.message} {...register('code')} />
          <label className="flex items-center gap-2 text-sm text-slate-700">
            <input type="checkbox" className="h-4 w-4 rounded border-slate-300" {...register('isActive')} />
            Active
          </label>
          <div className="flex justify-end gap-2">
            <Button type="button" variant="secondary" onClick={() => setModalOpen(false)}>
              Cancel
            </Button>
            <Button type="submit" isLoading={isSubmitting}>
              Save Department
            </Button>
          </div>
        </form>
      </Modal>
    </Card>
  );
}
