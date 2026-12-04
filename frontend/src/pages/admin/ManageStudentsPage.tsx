import { useCallback, useEffect, useState } from 'react';
import { Search } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { ConfirmDialog } from '../../components/common/ConfirmDialog';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { Modal } from '../../components/common/Modal';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { adminReader } from '../../services/adminReader';
import type { AdminStudent } from '../../types/admin.types';
import type { PagedResult } from '../../types/api.types';
import type { AcademicRecord } from '../../types/student.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function ManageStudentsPage() {
  const { showToast } = useToast();
  const [search, setSearch] = useState('');
  const [isActiveFilter, setIsActiveFilter] = useState<'' | 'true' | 'false'>('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<AdminStudent> | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [pendingToggle, setPendingToggle] = useState<AdminStudent | null>(null);
  const [academicsTarget, setAcademicsTarget] = useState<AdminStudent | null>(null);
  const [academics, setAcademics] = useState<AcademicRecord[]>([]);
  const [loadingAcademics, setLoadingAcademics] = useState(false);

  const loadStudents = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    adminReader
      .getStudents(
        {
          search,
          isActive: isActiveFilter === '' ? '' : isActiveFilter === 'true',
          pageNumber,
          pageSize: 10,
        },
        signal,
      )
      .then((res) => {
        setData(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load students.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [search, isActiveFilter, pageNumber]);

  useEffect(() => {
    const controller = new AbortController();
    loadStudents(controller.signal);
    return () => controller.abort();
  }, [loadStudents]);

  const handleConfirmToggle = async () => {
    if (!pendingToggle) return;
    const nextActive = !pendingToggle.isActive;
    try {
      await adminReader.toggleUserActive(pendingToggle.userId, nextActive);
      showToast(`Student account ${nextActive ? 'activated' : 'deactivated'}.`, 'success');
      setPendingToggle(null);
      loadStudents();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update student status.'), 'error');
    }
  };

  const openAcademics = async (student: AdminStudent) => {
    setAcademicsTarget(student);
    setLoadingAcademics(true);
    try {
      const list = await adminReader.getStudentAcademicRecords(student.studentId);
      setAcademics(list);
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to load academic records.'), 'error');
    } finally {
      setLoadingAcademics(false);
    }
  };

  const handleVerifyAcademic = async (record: AcademicRecord) => {
    try {
      const updated = await adminReader.verifyAcademicRecord(record.id, !record.isVerified);
      setAcademics((prev) => prev.map((r) => (r.id === updated.id ? updated : r)));
      showToast(`Academic record ${updated.isVerified ? 'verified' : 'unverified'}.`, 'success');
      loadStudents();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update verification.'), 'error');
    }
  };

  const columns: TableColumn<AdminStudent>[] = [
    {
      key: 'student',
      header: 'Student',
      render: (s) => (
        <div>
          <p className="font-medium text-slate-900">{s.fullName}</p>
          <p className="text-xs text-slate-500">{s.email}</p>
        </div>
      ),
    },
    {
      key: 'academics',
      header: 'Department & Course',
      render: (s) => (
        <div>
          <p className="text-slate-900">{s.courseName}</p>
          <p className="text-xs text-slate-500">{s.departmentName} · Batch {s.graduationYear}</p>
        </div>
      ),
    },
    {
      key: 'placement',
      header: 'Placement',
      render: (s) => (
        <StatusBadge
          label={s.placementStatus}
          variant={s.placementStatus === 'Placed' ? 'success' : 'neutral'}
        />
      ),
    },
    {
      key: 'status',
      header: 'Account',
      render: (s) => (
        <StatusBadge
          label={s.isActive ? 'Active' : 'Inactive'}
          variant={s.isActive ? 'success' : 'danger'}
        />
      ),
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (s) => (
        <div className="flex items-center gap-2">
          <Button variant="secondary" onClick={() => openAcademics(s)}>
            Academics
          </Button>
          <Button
            variant={s.isActive ? 'secondary' : 'primary'}
            onClick={() => setPendingToggle(s)}
          >
            {s.isActive ? 'Deactivate' : 'Activate'}
          </Button>
        </div>
      ),
    },
  ];

  return (
    <Card title="Manage Students" subtitle="Search students and control account access">
      <div className="mb-4 flex flex-wrap items-center gap-3">
        <div className="relative flex-1 min-w-[220px]">
          <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPageNumber(1);
            }}
            placeholder="Search by name, email, or register number..."
            className="h-10 w-full rounded-xl border border-slate-200 bg-slate-50/75 pl-10 pr-3.5 text-sm text-slate-900 transition-all placeholder:text-slate-400 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 sm:h-11"
          />
        </div>
        <ThemedSelect
          value={isActiveFilter}
          onValueChange={(val) => {
            setIsActiveFilter(val as '' | 'true' | 'false');
            setPageNumber(1);
          }}
          placeholder="All Statuses"
          options={[
            { value: 'true', label: 'Active Only' },
            { value: 'false', label: 'Inactive Only' },
          ]}
          className="w-full sm:w-44"
        />
      </div>

      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {loading ? (
        <LoadingSpinner label="Loading students..." />
      ) : (
        <>
          <DataTable
            columns={columns}
            rows={data?.items ?? []}
            rowKey={(s) => s.studentId}
            emptyMessage="No students matched your search."
          />
          <PaginationBar
            pageNumber={data?.pageNumber ?? 1}
            totalPages={data?.totalPages ?? 1}
            totalCount={data?.totalCount ?? 0}
            onPageChange={setPageNumber}
          />
        </>
      )}

      <ConfirmDialog
        open={Boolean(pendingToggle)}
        title={pendingToggle?.isActive ? 'Deactivate Student Account?' : 'Activate Student Account?'}
        description={`Confirm status change for ${pendingToggle?.fullName ?? ''}.`}
        confirmLabel={pendingToggle?.isActive ? 'Deactivate' : 'Activate'}
        danger={Boolean(pendingToggle?.isActive)}
        onCancel={() => setPendingToggle(null)}
        onConfirm={handleConfirmToggle}
      />

      <Modal
        open={Boolean(academicsTarget)}
        title={`Academic Records – ${academicsTarget?.fullName ?? ''}`}
        onClose={() => setAcademicsTarget(null)}
      >
        {loadingAcademics ? (
          <LoadingSpinner label="Loading academic records..." />
        ) : academics.length === 0 ? (
          <p className="text-sm text-slate-500">No academic records submitted by this student yet.</p>
        ) : (
          <div className="space-y-3">
            {academics.map((rec) => (
              <div key={rec.id} className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-slate-200 p-3">
                <div>
                  <p className="text-sm font-semibold text-slate-900">
                    {rec.qualificationLevel} · {rec.cgpa !== null && rec.cgpa !== undefined ? `${rec.cgpa} CGPA` : `${rec.percentage ?? '—'}%`}
                  </p>
                  <p className="text-xs text-slate-500">
                    {rec.institutionName} · Arrears: {rec.activeArrears}
                  </p>
                </div>
                <div className="flex items-center gap-2">
                  <StatusBadge label={rec.isVerified ? 'Verified' : 'Pending'} variant={rec.isVerified ? 'success' : 'warning'} />
                  <Button
                    variant={rec.isVerified ? 'secondary' : 'primary'}
                    onClick={() => handleVerifyAcademic(rec)}
                  >
                    {rec.isVerified ? 'Unverify' : 'Verify'}
                  </Button>
                </div>
              </div>
            ))}
          </div>
        )}
      </Modal>
    </Card>
  );
}
