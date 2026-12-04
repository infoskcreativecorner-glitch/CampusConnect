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
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { JobSummary } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function ManageJobPostsPage() {
  const { showToast } = useToast();
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<JobSummary> | null>(null);
  const [loading, setLoading] = useState(true);
  const [target, setTarget] = useState<{ job: JobSummary; decision: 'Active' | 'Rejected' | 'Closed' } | null>(null);
  const [notes, setNotes] = useState('');
  const [saving, setSaving] = useState(false);

  const loadJobs = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    pipelineReader
      .getAdminJobs({ search, status: statusFilter, pageNumber, pageSize: 10 }, signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!signal?.aborted) showToast(extractErrorMessage(err, 'Failed to load job postings.'), 'error');
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [search, statusFilter, pageNumber, showToast]);

  useEffect(() => {
    const controller = new AbortController();
    loadJobs(controller.signal);
    return () => controller.abort();
  }, [loadJobs]);

  const handleModerate = async () => {
    if (!target) return;
    setSaving(true);
    try {
      await pipelineReader.moderateJob(target.job.jobId, target.decision, notes);
      showToast(`Job status updated to ${target.decision}.`, 'success');
      setTarget(null);
      setNotes('');
      loadJobs();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to moderate job.'), 'error');
    } finally {
      setSaving(false);
    }
  };

  const columns: TableColumn<JobSummary>[] = [
    {
      key: 'job',
      header: 'Job & Company',
      render: (j) => (
        <div>
          <p className="font-medium text-slate-900">{j.title}</p>
          <p className="text-xs text-slate-500">{j.companyName} · {j.location}</p>
        </div>
      ),
    },
    { key: 'deadline', header: 'Deadline', render: (j) => formatUtcToLocal(j.applicationDeadlineUtc) },
    {
      key: 'status',
      header: 'Status',
      render: (j) => (
        <StatusBadge
          label={j.status}
          variant={j.status === 'Active' ? 'success' : j.status === 'Rejected' ? 'danger' : j.status === 'PendingApproval' ? 'warning' : 'neutral'}
        />
      ),
    },
    {
      key: 'actions',
      header: 'Moderation',
      render: (j) => (
        <div className="flex items-center gap-2">
          {j.status !== 'Active' && (
            <Button onClick={() => { setNotes(''); setTarget({ job: j, decision: 'Active' }); }}>
              Approve
            </Button>
          )}
          {j.status !== 'Rejected' && (
            <Button variant="danger" onClick={() => { setNotes(''); setTarget({ job: j, decision: 'Rejected' }); }}>
              Reject
            </Button>
          )}
        </div>
      ),
    },
  ];

  return (
    <Card title="Manage Job Postings" subtitle="Review and approve recruiter job vacancies before students can apply">
      <div className="mb-4 flex flex-wrap items-center gap-3">
        <div className="relative min-w-[220px] flex-1">
          <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPageNumber(1);
            }}
            placeholder="Search job title, company, or location..."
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
            { value: 'PendingApproval', label: 'Pending Approval' },
            { value: 'Active', label: 'Active' },
            { value: 'Closed', label: 'Closed' },
            { value: 'Rejected', label: 'Rejected' },
          ]}
          className="w-full sm:w-48"
        />
      </div>

      {loading ? (
        <LoadingSpinner label="Loading job postings..." />
      ) : (
        <>
          <DataTable columns={columns} rows={data?.items ?? []} rowKey={(j) => j.jobId} emptyMessage="No job postings found." />
          <PaginationBar pageNumber={data?.pageNumber ?? 1} totalPages={data?.totalPages ?? 1} totalCount={data?.totalCount ?? 0} onPageChange={setPageNumber} />
        </>
      )}

      <Modal open={Boolean(target)} title={`Moderate Job: ${target?.decision ?? ''}`} onClose={() => setTarget(null)}>
        <div className="space-y-4">
          <p className="text-sm text-slate-600">{target?.job.title} ({target?.job.companyName})</p>
          <textarea rows={3} value={notes} onChange={(e) => setNotes(e.target.value)} placeholder="Moderation notes (optional)" className="w-full rounded-lg border border-slate-300 p-2.5 text-sm" />
          <div className="flex justify-end gap-2">
            <Button variant="secondary" onClick={() => setTarget(null)}>Cancel</Button>
            <Button variant={target?.decision === 'Rejected' ? 'danger' : 'primary'} isLoading={saving} onClick={handleModerate}>Confirm</Button>
          </div>
        </div>
      </Modal>
    </Card>
  );
}
