import { useCallback, useEffect, useState } from 'react';
import { ExternalLink, Search } from 'lucide-react';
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
import type { AdminCompany } from '../../types/admin.types';
import type { PagedResult } from '../../types/api.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function CompanyVerificationPage() {
  const { showToast } = useToast();
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<AdminCompany> | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [decisionTarget, setDecisionTarget] = useState<{
    company: AdminCompany;
    decision: 'Verified' | 'Rejected';
  } | null>(null);
  const [notes, setNotes] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const loadCompanies = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    adminReader
      .getCompanies(
        { search, verificationStatus: statusFilter, pageNumber, pageSize: 10 },
        signal,
      )
      .then((res) => {
        setData(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load companies.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [search, statusFilter, pageNumber]);

  useEffect(() => {
    const controller = new AbortController();
    loadCompanies(controller.signal);
    return () => controller.abort();
  }, [loadCompanies]);

  const handleSubmitDecision = async () => {
    if (!decisionTarget) return;
    setSubmitting(true);
    try {
      await adminReader.updateCompanyVerification(
        decisionTarget.company.companyId,
        decisionTarget.decision,
        notes,
      );
      showToast(`Company marked as ${decisionTarget.decision.toLowerCase()}.`, 'success');
      setDecisionTarget(null);
      setNotes('');
      loadCompanies();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update company verification.'), 'error');
    } finally {
      setSubmitting(false);
    }
  };

  const columns: TableColumn<AdminCompany>[] = [
    {
      key: 'name',
      header: 'Company',
      render: (c) => (
        <div>
          <p className="font-medium text-slate-900">{c.name}</p>
          {c.website && (
            <a
              href={c.website}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1 text-xs text-brand-600 hover:underline"
            >
              {c.website}
              <ExternalLink className="h-3 w-3" />
            </a>
          )}
        </div>
      ),
    },
    {
      key: 'activity',
      header: 'Recruiters / Jobs',
      render: (c) => (
        <span className="text-slate-700">
          {c.recruiterCount} recruiters · {c.jobCount} jobs
        </span>
      ),
    },
    {
      key: 'status',
      header: 'Verification',
      render: (c) => (
        <StatusBadge
          label={c.verificationStatus}
          variant={
            c.verificationStatus === 'Verified'
              ? 'success'
              : c.verificationStatus === 'Rejected'
                ? 'danger'
                : 'warning'
          }
        />
      ),
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (c) => (
        <div className="flex items-center gap-2">
          {c.verificationStatus !== 'Verified' && (
            <Button
              onClick={() => {
                setNotes('');
                setDecisionTarget({ company: c, decision: 'Verified' });
              }}
            >
              Verify
            </Button>
          )}
          {c.verificationStatus !== 'Rejected' && (
            <Button
              variant="danger"
              onClick={() => {
                setNotes('');
                setDecisionTarget({ company: c, decision: 'Rejected' });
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
    <Card title="Company Verification" subtitle="Verify hiring organizations before job publishing">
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
            placeholder="Search company name, industry, or location..."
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
            { value: 'Verified', label: 'Verified' },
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
        <LoadingSpinner label="Loading companies..." />
      ) : (
        <>
          <DataTable
            columns={columns}
            rows={data?.items ?? []}
            rowKey={(c) => c.companyId}
            emptyMessage="No companies found."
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
        title={`${decisionTarget?.decision === 'Verified' ? 'Verify' : 'Reject'} Company`}
        onClose={() => setDecisionTarget(null)}
      >
        <div className="space-y-4">
          <p className="text-sm text-slate-600">
            Company: <span className="font-semibold text-slate-900">{decisionTarget?.company.name}</span>
          </p>
          <div>
            <label className="mb-1.5 block text-sm font-medium text-slate-700">
              Verification Notes (optional)
            </label>
            <textarea
              rows={3}
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="Enter verification notes..."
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
              Confirm
            </Button>
          </div>
        </div>
      </Modal>
    </Card>
  );
}
