import { useCallback, useEffect, useState } from 'react';
import { Briefcase, MapPin, Search } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { JobSummary } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function BrowseJobsPage() {
  const [search, setSearch] = useState('');
  const [jobType, setJobType] = useState('');
  const [workMode, setWorkMode] = useState('');
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<JobSummary> | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const loadJobs = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    pipelineReader
      .browseJobs({ search, jobType, workMode, pageNumber, pageSize: 10 }, signal)
      .then((res) => {
        setData(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load job postings.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [search, jobType, workMode, pageNumber]);

  useEffect(() => {
    const controller = new AbortController();
    loadJobs(controller.signal);
    return () => controller.abort();
  }, [loadJobs]);

  return (
    <Card title="Browse Placement Jobs" subtitle="Search open campus opportunities ranked by your skill match">
      <div className="mb-5 flex flex-wrap items-center gap-3">
        <div className="relative min-w-[220px] flex-1">
          <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPageNumber(1);
            }}
            placeholder="Search by role, company, location, or skill..."
            className="h-10 w-full rounded-xl border border-slate-200 bg-slate-50/75 pl-10 pr-3.5 text-sm text-slate-900 transition-all placeholder:text-slate-400 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 sm:h-11"
          />
        </div>
        <ThemedSelect
          value={jobType}
          onValueChange={(val) => {
            setJobType(val);
            setPageNumber(1);
          }}
          placeholder="All Job Types"
          options={[
            { value: 'FullTime', label: 'Full Time' },
            { value: 'Internship', label: 'Internship' },
            { value: 'PartTime', label: 'Part Time' },
            { value: 'Contract', label: 'Contract' },
          ]}
          className="w-full sm:w-44"
        />
        <ThemedSelect
          value={workMode}
          onValueChange={(val) => {
            setWorkMode(val);
            setPageNumber(1);
          }}
          placeholder="All Work Modes"
          options={[
            { value: 'OnSite', label: 'On-Site' },
            { value: 'Hybrid', label: 'Hybrid' },
            { value: 'Remote', label: 'Remote' },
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
        <LoadingSpinner label="Finding job opportunities..." />
      ) : !data || data.items.length === 0 ? (
        <EmptyState
          icon={Briefcase}
          title="No active job opportunities"
          description="Check back later or broaden your search filters."
        />
      ) : (
        <>
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            {data.items.map((job) => (
              <div key={job.jobId} className="flex flex-col justify-between rounded-xl border border-slate-200 p-5 transition hover:border-brand-500">
                <div>
                  <div className="flex flex-wrap items-start justify-between gap-2">
                    <div>
                      <h3 className="text-base font-semibold text-slate-900">{job.title}</h3>
                      <p className="text-sm font-medium text-brand-700">{job.companyName}</p>
                    </div>
                    <div className="flex flex-wrap gap-1.5">
                      <StatusBadge label={job.jobType} variant="info" />
                      {job.hasApplied && <StatusBadge label="Applied" variant="success" />}
                    </div>
                  </div>
                  <p className="mt-2 flex items-center gap-1.5 text-xs text-slate-500">
                    <MapPin className="h-3.5 w-3.5" />
                    {job.location} · {job.workMode}
                    {job.salaryMax ? ` · Up to ${job.currency} ${job.salaryMax.toLocaleString()}` : ''}
                  </p>
                  <p className="mt-2 line-clamp-2 text-sm text-slate-600">{job.description}</p>
                </div>

                <div className="mt-4 flex flex-wrap items-center justify-between gap-2 border-t border-slate-100 pt-3">
                  <div className="text-xs text-slate-500">
                    {job.totalRequiredSkills > 0 && (
                      <span className="mr-3 font-medium text-navy-900">
                        Skill Match: {job.matchedSkillCount}/{job.totalRequiredSkills}
                      </span>
                    )}
                    <span>Deadline: {formatUtcToLocal(job.applicationDeadlineUtc)}</span>
                  </div>
                  <Link
                    to={`/student/jobs/${job.jobId}`}
                    className="rounded-lg bg-navy-900 px-3.5 py-1.5 text-xs font-semibold text-white hover:bg-navy-800"
                  >
                    View & Check Eligibility
                  </Link>
                </div>
              </div>
            ))}
          </div>
          <PaginationBar
            pageNumber={data.pageNumber}
            totalPages={data.totalPages}
            totalCount={data.totalCount}
            onPageChange={setPageNumber}
          />
        </>
      )}
    </Card>
  );
}
