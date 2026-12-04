import { useEffect, useState } from 'react';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { InterviewItem } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function InterviewMonitoringPage() {
  const { showToast } = useToast();
  const [statusFilter, setStatusFilter] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<InterviewItem> | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    pipelineReader
      .getAdminInterviews({ status: statusFilter, pageNumber, pageSize: 10 }, controller.signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!controller.signal.aborted) showToast(extractErrorMessage(err, 'Failed to load interviews.'), 'error');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, [statusFilter, pageNumber, showToast]);

  const columns: TableColumn<InterviewItem>[] = [
    { key: 'student', header: 'Student', render: (i) => i.studentName },
    { key: 'company', header: 'Company & Role', render: (i) => `${i.companyName} — ${i.jobTitle}` },
    { key: 'round', header: 'Round', render: (i) => `R${i.roundNumber}: ${i.roundName}` },
    { key: 'when', header: 'Scheduled Time', render: (i) => formatUtcToLocal(i.scheduledAtUtc) },
    { key: 'mode', header: 'Mode', render: (i) => i.mode },
    { key: 'status', header: 'Status / Result', render: (i) => <StatusBadge label={`${i.status} (${i.result})`} variant={i.result === 'Passed' ? 'success' : 'info'} /> },
  ];

  return (
    <Card title="Interview Monitoring" subtitle="All campus interview schedules across recruiters">
      <div className="mb-4 flex justify-end">
        <ThemedSelect
          value={statusFilter}
          onValueChange={(val) => {
            setStatusFilter(val);
            setPageNumber(1);
          }}
          placeholder="All Statuses"
          options={[
            { value: 'Scheduled', label: 'Scheduled' },
            { value: 'Completed', label: 'Completed' },
            { value: 'Rescheduled', label: 'Rescheduled' },
            { value: 'Cancelled', label: 'Cancelled' },
          ]}
          className="w-full sm:w-48"
        />
      </div>
      {loading ? <LoadingSpinner label="Loading interviews..." /> : (
        <>
          <DataTable columns={columns} rows={data?.items ?? []} rowKey={(i) => i.interviewId} emptyMessage="No interviews scheduled." />
          <PaginationBar pageNumber={data?.pageNumber ?? 1} totalPages={data?.totalPages ?? 1} totalCount={data?.totalCount ?? 0} onPageChange={setPageNumber} />
        </>
      )}
    </Card>
  );
}
