import { useEffect, useState } from 'react';
import { Search } from 'lucide-react';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { JobApplication } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function ManageApplicationsPage() {
  const { showToast } = useToast();
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<JobApplication> | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    pipelineReader
      .getAdminApplications({ search, status: statusFilter, pageNumber, pageSize: 10 }, controller.signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!controller.signal.aborted) showToast(extractErrorMessage(err, 'Failed to load applications.'), 'error');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, [search, statusFilter, pageNumber, showToast]);

  const columns: TableColumn<JobApplication>[] = [
    { key: 'student', header: 'Student', render: (a) => <div><p className="font-medium text-slate-900">{a.studentName}</p><p className="text-xs text-slate-500">{a.departmentName}</p></div> },
    { key: 'job', header: 'Company & Role', render: (a) => <div><p className="text-slate-900">{a.jobTitle}</p><p className="text-xs text-slate-500">{a.companyName}</p></div> },
    { key: 'applied', header: 'Applied', render: (a) => formatUtcToLocal(a.appliedAtUtc) },
    { key: 'status', header: 'Status', render: (a) => <StatusBadge label={a.currentStatus} variant={a.currentStatus === 'Selected' ? 'success' : a.currentStatus === 'Rejected' ? 'danger' : 'info'} /> },
  ];

  return (
    <Card title="Monitor Applications" subtitle="Campus-wide student applications overview">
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
            placeholder="Search student, company, or role..."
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
      {loading ? <LoadingSpinner label="Loading applications..." /> : (
        <>
          <DataTable columns={columns} rows={data?.items ?? []} rowKey={(a) => a.applicationId} emptyMessage="No applications found." />
          <PaginationBar pageNumber={data?.pageNumber ?? 1} totalPages={data?.totalPages ?? 1} totalCount={data?.totalCount ?? 0} onPageChange={setPageNumber} />
        </>
      )}
    </Card>
  );
}
