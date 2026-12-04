import { useCallback, useEffect, useState } from 'react';
import { Search } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { Modal } from '../../components/common/Modal';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { adminReader } from '../../services/adminReader';
import type { AdminRecruiter } from '../../types/admin.types';
import type { PagedResult } from '../../types/api.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function ManageRecruitersPage() {
  const { showToast } = useToast();
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<AdminRecruiter> | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [decisionTarget, setDecisionTarget] = useState<{
    recruiter: AdminRecruiter;
    decision: 'Approved' | 'Rejected';
  } | null>(null);
  const [notes, setNotes] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const loadRecruiters = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    adminReader
      .getRecruiters(
        { search, approvalStatus: statusFilter, pageNumber, pageSize: 10 },
        signal,
      )
      .then((res) => {
        setData(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load recruiters.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [search, statusFilter, pageNumber]);

  useEffect(() => {
    const controller = new AbortController();
    loadRecruiters(controller.signal);
    return () => controller.abort();
  }, [loadRecruiters]);

  const handleSubmitDecision = async () => {
    if (!decisionTarget) return;
    setSubmitting(true);
    try {
      await adminReader.updateRecruiterApproval(
        decisionTarget.recruiter.recruiterId,
        decisionTarget.decision,
        notes,
      );
      showToast(`Recruiter ${decisionTarget.decision.toLowerCase()} successfully.`, 'success');
      setDecisionTarget(null);
      setNotes('');
      loadRecruiters();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update recruiter approval.'), 'error');
    } finally {
      setSubmitting(false);
    }
  };

  const columns: TableColumn<AdminRecruiter>[] = [
    {
      key: 'recruiter',
      header: 'Recruiter',
      render: (r) => (
        <div>
          <p className="font-medium text-slate-900">{r.fullName}</p>
          <p className="text-xs text-slate-500">{r.officialEmail} · {r.designation}</p>
        </div>
      ),
    },
    {
      key: 'company',
      header: 'Company',
      render: (r) => (
        <div>
          <p className="text-slate-900">{r.companyName}</p>
          <p className="text-xs text-slate-500">Company: {r.companyVerificationStatus}</p>
        </div>
      ),
    },
    {
      key: 'status',
      header: 'Approval Status',
      render: (r) => (
        <StatusBadge
          label={r.approvalStatus}
          variant={
            r.approvalStatus === 'Approved'
              ? 'success'
              : r.approvalStatus === 'Rejected'
                ? 'danger'
                : 'warning'
          }
        />
      ),
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (r) => (
        <div className="flex items-center gap-2">
          {r.approvalStatus !== 'Approved' && (
            <Button
              onClick={() => {
                setNotes('');
                setDecisionTarget({ recruiter: r, decision: 'Approved' });
              }}
            >
              Approve
            </Button>
          )}
          {r.approvalStatus !== 'Rejected' && (
            <Button
              variant="danger"
              onClick={() => {
                setNotes('');
                setDecisionTarget({ recruiter: r, decision: 'Rejected' });
              }}
            >
              Reject
            </Button>
          )}
        </div>
      ),
    },
  ];

  return (
    <Card title="Manage Recruiters" subtitle="Approve or reject recruiter registrations">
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
            placeholder="Search recruiter or company..."
            className="h-10 w-full rounded-xl border border-slate-200 bg-slate-50/75 pl-10 pr-3.5 text-sm text-slate-900 transition-all placeholder:text-slate-400 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 sm:h-11"
          />
        </div>
        <ThemedSelect
          value={statusFilter}
          onValueChange={(val) => {
            setStatusFilter(val);
            setPageNumber(1);
          }}
          placeholder="All Statuses"
          options={[
            { value: 'Pending', label: 'Pending' },
            { value: 'Approved', label: 'Approved' },
            { value: 'Rejected', label: 'Rejected' },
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
        <LoadingSpinner label="Loading recruiters..." />
      ) : (
        <>
          <DataTable
            columns={columns}
            rows={data?.items ?? []}
            rowKey={(r) => r.recruiterId}
            emptyMessage="No recruiter registrations found."
          />
          <PaginationBar
            pageNumber={data?.pageNumber ?? 1}
            totalPages={data?.totalPages ?? 1}
            totalCount={data?.totalCount ?? 0}
            onPageChange={setPageNumber}
          />
        </>
      )}

      <Modal
        open={Boolean(decisionTarget)}
        title={`${decisionTarget?.decision ?? ''} Recruiter`}
        onClose={() => setDecisionTarget(null)}
      >
        <div className="space-y-4">
          <p className="text-sm text-slate-600">
            Recruiter: <span className="font-semibold text-slate-900">{decisionTarget?.recruiter.fullName}</span> (
            {decisionTarget?.recruiter.companyName})
          </p>
          <div>
            <label className="mb-1.5 block text-sm font-medium text-slate-700">
              Remarks (optional)
            </label>
            <textarea
              rows={3}
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="Enter approval or rejection notes..."
              className="w-full rounded-lg border border-slate-300 p-2.5 text-sm focus:border-brand-600 focus:outline-none"
            />
          </div>
          <div className="flex justify-end gap-2">
            <Button variant="secondary" onClick={() => setDecisionTarget(null)}>
              Cancel
            </Button>
            <Button
              variant={decisionTarget?.decision === 'Rejected' ? 'danger' : 'primary'}
              isLoading={submitting}
              onClick={handleSubmitDecision}
            >
              Confirm {decisionTarget?.decision}
            </Button>
          </div>
        </div>
      </Modal>
    </Card>
  );
}
