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
import type { AdminCourse, AdminDepartment } from '../../types/admin.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { courseSchema, type CourseFormValues } from '../../validations/admin.schema';

export function CoursesPage() {
  const { showToast } = useToast();
  const [courses, setCourses] = useState<AdminCourse[]>([]);
  const [departments, setDepartments] = useState<AdminDepartment[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<AdminCourse | null>(null);

  const {
    register,
    reset,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<CourseFormValues>({
    resolver: zodResolver(courseSchema),
    defaultValues: { degreeLevel: 'UG', durationYears: 3, isActive: true },
  });

  const loadData = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    Promise.all([adminReader.getCourses(signal), adminReader.getDepartments(signal)])
      .then(([courseList, deptList]) => {
        setCourses(courseList);
        setDepartments(deptList);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load courses.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    loadData(controller.signal);
    return () => controller.abort();
  }, [loadData]);

  const openCreate = () => {
    setEditing(null);
    reset({
      departmentId: departments[0]?.id ?? 0,
      name: '',
      code: '',
      degreeLevel: 'UG',
      durationYears: 3,
      isActive: true,
    });
    setModalOpen(true);
  };

  const openEdit = (course: AdminCourse) => {
    setEditing(course);
    reset({
      departmentId: course.departmentId,
      name: course.name,
      code: course.code,
      degreeLevel: course.degreeLevel,
      durationYears: course.durationYears,
      isActive: course.isActive,
    });
    setModalOpen(true);
  };

  const onSubmit = async (values: CourseFormValues) => {
    try {
      await adminReader.saveCourse(editing ? editing.id : null, values);
      showToast(`Course ${editing ? 'updated' : 'created'} successfully.`, 'success');
      setModalOpen(false);
      loadData();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to save course.'), 'error');
    }
  };

  const columns: TableColumn<AdminCourse>[] = [
    { key: 'code', header: 'Code', render: (c) => <span className="font-semibold text-navy-900">{c.code}</span> },
    { key: 'name', header: 'Course Name', render: (c) => c.name },
    { key: 'dept', header: 'Department', render: (c) => c.departmentName },
    { key: 'level', header: 'Degree / Duration', render: (c) => `${c.degreeLevel} · ${c.durationYears} yrs` },
    {
      key: 'status',
      header: 'Status',
      render: (c) => <StatusBadge label={c.isActive ? 'Active' : 'Inactive'} variant={c.isActive ? 'success' : 'danger'} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (c) => (
        <Button variant="secondary" onClick={() => openEdit(c)}>
          Edit
        </Button>
      ),
    },
  ];

  return (
    <Card
      title="Courses"
      subtitle="Manage degree programs under campus departments"
      action={
        <Button onClick={openCreate}>
          <Plus className="h-4 w-4" />
          Add Course
        </Button>
      }
    >
      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {loading ? (
        <LoadingSpinner label="Loading courses..." />
      ) : (
        <DataTable columns={columns} rows={courses} rowKey={(c) => c.id} emptyMessage="No courses configured." />
      )}

      <Modal open={modalOpen} title={editing ? 'Edit Course' : 'Add Course'} onClose={() => setModalOpen(false)}>
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
          <FormSelect
            label="Department"
            options={departments.map((d) => ({ value: d.id, label: `${d.name} (${d.code})` }))}
            error={errors.departmentId?.message}
            {...register('departmentId')}
          />
          <FormInput label="Course Name" placeholder="B.Sc Computer Science" error={errors.name?.message} {...register('name')} />
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
            <FormInput label="Code" placeholder="BSC-CS" error={errors.code?.message} {...register('code')} />
            <FormSelect
              label="Degree Level"
              options={[
                { value: 'Diploma', label: 'Diploma' },
                { value: 'UG', label: 'UG' },
                { value: 'PG', label: 'PG' },
                { value: 'PhD', label: 'PhD' },
              ]}
              error={errors.degreeLevel?.message}
              {...register('degreeLevel')}
            />
            <FormInput label="Years" type="number" error={errors.durationYears?.message} {...register('durationYears')} />
          </div>
          <label className="flex items-center gap-2 text-sm text-slate-700">
            <input type="checkbox" className="h-4 w-4 rounded border-slate-300" {...register('isActive')} />
            Active
          </label>
          <div className="flex justify-end gap-2">
            <Button type="button" variant="secondary" onClick={() => setModalOpen(false)}>
              Cancel
            </Button>
            <Button type="submit" isLoading={isSubmitting}>
              Save Course
            </Button>
          </div>
        </form>
      </Modal>
    </Card>
  );
}
