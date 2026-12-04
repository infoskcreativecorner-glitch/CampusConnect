import { useEffect, useState } from 'react';
import { Award } from 'lucide-react';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { pipelineReader } from '../../services/pipelineReader';
import type { PlacementRecord } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function PlacementHistoryPage() {
  const [records, setRecords] = useState<PlacementRecord[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    pipelineReader
      .getStudentPlacements(controller.signal)
      .then((res) => setRecords(res))
      .catch((err) => {
        if (!controller.signal.aborted) setError(extractErrorMessage(err, 'Failed to load placement history.'));
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, []);

  const columns: TableColumn<PlacementRecord>[] = [
    { key: 'company', header: 'Company', render: (p) => <span className="font-semibold text-slate-900">{p.companyName}</span> },
    { key: 'role', header: 'Role', render: (p) => p.jobTitle },
    { key: 'pkg', header: 'Package Offered', render: (p) => (p.packageOffered ? `${p.currency} ${p.packageOffered.toLocaleString()}` : '—') },
    { key: 'date', header: 'Offer Date', render: (p) => formatUtcToLocal(p.offerDate) },
    { key: 'status', header: 'Offer Status', render: (p) => <StatusBadge label={p.offerStatus} variant="success" /> },
  ];

  if (loading) return <LoadingSpinner label="Loading placement history..." />;

  return (
    <Card title="Placement History" subtitle="Your confirmed placement offers">
      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {records.length === 0 ? (
        <EmptyState
          icon={Award}
          title="No placement offers yet"
          description="Confirmed placement records appear here once a recruiter marks your application as Selected."
        />
      ) : (
        <DataTable columns={columns} rows={records} rowKey={(p) => p.placementId} />
      )}
    </Card>
  );
}
