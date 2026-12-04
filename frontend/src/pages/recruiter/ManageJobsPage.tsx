import { useCallback, useEffect, useState } from 'react';
import { Briefcase, Plus } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { ConfirmDialog } from '../../components/common/ConfirmDialog';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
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

export function ManageJobsPage() {
  const { showToast } = useToast();
  const [statusFilter, setStatusFilter] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<JobSummary> | null>(null);
  const [loading, setLoading] = useState(true);
  const [pendingClose, setPendingClose] = useState<JobSummary | null>(null);

  const loadJobs = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    pipelineReader
      .getRecruiterJobs({ status: statusFilter, pageNumber, pageSize: 10 }, signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!signal?.aborted) showToast(extractErrorMessage(err, 'Failed to load jobs.'), 'error');
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [statusFilter, pageNumber, showToast]);

  useEffect(() => {
    const controller = new AbortController();
    loadJobs(controller.signal);
    return () => controller.abort();
  }, [loadJobs]);

  const handleCloseJob = async () => {
    if (!pendingClose) return;
    try {
      await pipelineReader.closeRecruiterJob(pendingClose.jobId);
      showToast('Job posting closed.', 'info');
      setPendingClose(null);
      loadJobs();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to close job.'), 'error');
    }
  };

  const columns: TableColumn<JobSummary>[] = [
    {
      key: 'title',
      header: 'Job Title',
      render: (j) => (
        <div>
          <p className="font-medium text-slate-900">{j.title}</p>
          <p className="text-xs text-slate-500">{j.location} · {j.jobType}</p>
        </div>
      ),
    },
    { key: 'applicants', header: 'Applicants', render: (j) => j.applicantCount },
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
      header: 'Actions',
      render: (j) => (
        <div className="flex items-center gap-2">
          <Link to="/recruiter/applications" className="text-xs font-semibold text-brand-600 hover:underline">
            Applicants
          </Link>
          {j.status === 'Active' && (
            <Button variant="secondary" onClick={() => setPendingClose(j)}>
              Close
            </Button>
          )}
        </div>
      ),
    },
  ];

  return (
    <Card
      title="Manage Job Postings"
      subtitle="Monitor posted vacancies and applicant counts"
      action={
        <Link
          to="/recruiter/jobs/new"
          className="inline-flex items-center gap-1.5 rounded-lg bg-navy-900 px-3.5 py-2 text-sm font-semibold text-white hover:bg-navy-800"
        >
          <Plus className="h-4 w-4" />
          Post New Job
        </Link>
      }
    >
      <div className="mb-4 flex justify-end">
        <ThemedSelect
          value={statusFilter}
          onValueChange={(val) => {
            setStatusFilter(val);
            setPageNumber(1);
          }}
          placeholder="All Statuses"
          options={[
            { value: 'Active', label: 'Active' },
            { value: 'PendingApproval', label: 'Pending Approval' },
            { value: 'Draft', label: 'Draft' },
            { value: 'Closed', label: 'Closed' },
            { value: 'Rejected', label: 'Rejected' },
          ]}
          className="w-full sm:w-48"
        />
      </div>

      {loading ? (
        <LoadingSpinner label="Loading jobs..." />
      ) : !data || data.items.length === 0 ? (
        <EmptyState icon={Briefcase} title="No job postings yet" description="Post your first campus job vacancy to begin screening candidates." />
      ) : (
        <>
          <DataTable columns={columns} rows={data.items} rowKey={(j) => j.jobId} />
          <PaginationBar pageNumber={data.pageNumber} totalPages={data.totalPages} totalCount={data.totalCount} onPageChange={setPageNumber} />
        </>
      )}

      <ConfirmDialog
        open={Boolean(pendingClose)}
        title="Close Job Posting?"
        description={`Stop accepting applications for "${pendingClose?.title ?? ''}"?`}
        confirmLabel="Close Job"
        danger
        onCancel={() => setPendingClose(null)}
        onConfirm={handleCloseJob}
      />
    </Card>
  );
}
