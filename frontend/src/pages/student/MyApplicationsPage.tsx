import { useCallback, useEffect, useState } from 'react';
import { Layers } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { Modal } from '../../components/common/Modal';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { ApplicationDetail, JobApplication } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function MyApplicationsPage() {
  const [statusFilter, setStatusFilter] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<JobApplication> | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [detail, setDetail] = useState<ApplicationDetail | null>(null);
  const [detailOpen, setDetailOpen] = useState(false);

  const loadApps = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    pipelineReader
      .getMyApplications({ status: statusFilter, pageNumber, pageSize: 10 }, signal)
      .then((res) => {
        setData(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load applications.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [statusFilter, pageNumber]);

  useEffect(() => {
    const controller = new AbortController();
    loadApps(controller.signal);
    return () => controller.abort();
  }, [loadApps]);

  const openTimeline = async (appId: number) => {
    setDetailOpen(true);
    setDetail(null);
    try {
      const res = await pipelineReader.getApplicationDetail(appId);
      setDetail(res);
    } catch (err) {
      setError(extractErrorMessage(err, 'Failed to load application history.'));
    }
  };

  const statusVariant = (status: string) =>
    status === 'Selected'
      ? 'success'
      : status === 'Rejected'
        ? 'danger'
        : status === 'Shortlisted' || status === 'InterviewScheduled'
          ? 'info'
          : 'neutral';

  const columns: TableColumn<JobApplication>[] = [
    {
      key: 'job',
      header: 'Job & Company',
      render: (a) => (
        <div>
          <p className="font-medium text-slate-900">{a.jobTitle}</p>
          <p className="text-xs text-slate-500">{a.companyName} · {a.jobLocation}</p>
        </div>
      ),
    },
    { key: 'resume', header: 'Resume Used', render: (a) => `${a.resumeTitle} (v${a.resumeVersion})` },
    { key: 'applied', header: 'Applied On', render: (a) => formatUtcToLocal(a.appliedAtUtc) },
    {
      key: 'status',
      header: 'Status',
      render: (a) => <StatusBadge label={a.currentStatus} variant={statusVariant(a.currentStatus)} />,
    },
    {
      key: 'actions',
      header: 'Timeline',
      render: (a) => (
        <Button variant="secondary" onClick={() => openTimeline(a.applicationId)}>
          View History
        </Button>
      ),
    },
  ];

  return (
    <Card title="My Job Applications" subtitle="Track your application statuses, feedback, and status history">
      <div className="mb-4 flex items-center justify-end">
        <ThemedSelect
          value={statusFilter}
          onValueChange={(val) => {
            setStatusFilter(val);
            setPageNumber(1);
          }}
          placeholder="All Statuses"
          options={[
            { value: 'Applied', label: 'Applied' },
            { value: 'UnderReview', label: 'Under Review' },
            { value: 'Shortlisted', label: 'Shortlisted' },
            { value: 'InterviewScheduled', label: 'Interview Scheduled' },
            { value: 'Selected', label: 'Selected' },
            { value: 'Rejected', label: 'Rejected' },
          ]}
          className="w-full sm:w-52"
        />
      </div>

      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {loading ? (
        <LoadingSpinner label="Loading applications..." />
      ) : !data || data.items.length === 0 ? (
        <EmptyState
          icon={Layers}
          title="No applications submitted yet"
          description="Browse open jobs, verify your eligibility, and apply with your default resume."
        />
      ) : (
        <>
          <DataTable columns={columns} rows={data.items} rowKey={(a) => a.applicationId} />
          <PaginationBar
            pageNumber={data.pageNumber}
            totalPages={data.totalPages}
            totalCount={data.totalCount}
            onPageChange={setPageNumber}
          />
        </>
      )}

      <Modal open={detailOpen} title="Application Status Timeline" onClose={() => setDetailOpen(false)}>
        {!detail ? (
          <LoadingSpinner label="Loading history..." />
        ) : (
          <div className="space-y-4">
            {detail.application.rejectionReason && (
              <div className="rounded-lg border border-rose-200 bg-rose-50 p-3 text-sm text-rose-800">
                <span className="font-semibold">Rejection Reason:</span> {detail.application.rejectionReason}
              </div>
            )}
            <div className="space-y-2.5">
              {detail.history.map((h) => (
                <div key={h.id} className="rounded-lg border border-slate-200 p-3 text-sm">
                  <div className="flex items-center justify-between">
                    <span className="font-semibold text-navy-900">
                      {h.fromStatus ? `${h.fromStatus} → ` : ''}{h.toStatus}
                    </span>
                    <span className="text-xs text-slate-500">{formatUtcToLocal(h.changedAtUtc)}</span>
                  </div>
                  <p className="mt-1 text-xs text-slate-600">
                    By {h.changedByName}{h.remarks ? ` — ${h.remarks}` : ''}
                  </p>
                </div>
              ))}
            </div>
          </div>
        )}
      </Modal>
    </Card>
  );
}
