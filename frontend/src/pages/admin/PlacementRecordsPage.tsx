import { useEffect, useState } from 'react';
import { Search } from 'lucide-react';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { PlacementRecord } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function PlacementRecordsPage() {
  const { showToast } = useToast();
  const [search, setSearch] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<PlacementRecord> | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    pipelineReader
      .getAdminPlacements({ search, pageNumber, pageSize: 10 }, controller.signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!controller.signal.aborted) showToast(extractErrorMessage(err, 'Failed to load placement records.'), 'error');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, [search, pageNumber, showToast]);

  const columns: TableColumn<PlacementRecord>[] = [
    { key: 'student', header: 'Student', render: (p) => <div><p className="font-medium text-slate-900">{p.studentName}</p><p className="text-xs text-slate-500">{p.departmentName} · {p.courseName}</p></div> },
    { key: 'company', header: 'Company & Role', render: (p) => <div><p className="text-slate-900">{p.companyName}</p><p className="text-xs text-slate-500">{p.jobTitle}</p></div> },
    { key: 'pkg', header: 'Package', render: (p) => (p.packageOffered ? `${p.currency} ${p.packageOffered.toLocaleString()}` : '—') },
    { key: 'date', header: 'Offer Date', render: (p) => formatUtcToLocal(p.offerDate) },
    { key: 'status', header: 'Offer Status', render: (p) => <StatusBadge label={p.offerStatus} variant="success" /> },
  ];

  return (
    <Card title="Placement Records" subtitle="Verified final campus placement records">
      <div className="mb-4">
        <div className="relative max-w-md">
          <Search className="pointer-events-none absolute left-3 top-2.5 h-4 w-4 text-slate-400" />
          <input type="text" value={search} onChange={(e) => { setSearch(e.target.value); setPageNumber(1); }} placeholder="Search student, company, or role..." className="w-full rounded-lg border border-slate-300 py-2 pl-9 pr-3 text-sm" />
        </div>
      </div>
      {loading ? <LoadingSpinner label="Loading placements..." /> : (
        <>
          <DataTable columns={columns} rows={data?.items ?? []} rowKey={(p) => p.placementId} emptyMessage="No placement records yet." />
          <PaginationBar pageNumber={data?.pageNumber ?? 1} totalPages={data?.totalPages ?? 1} totalCount={data?.totalCount ?? 0} onPageChange={setPageNumber} />
        </>
      )}
    </Card>
  );
}
