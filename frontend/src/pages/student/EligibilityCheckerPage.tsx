import { useEffect, useState } from 'react';
import { ClipboardCheck } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { pipelineReader } from '../../services/pipelineReader';
import type { EligibilityEvaluation, JobSummary } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function EligibilityCheckerPage() {
  const [jobs, setJobs] = useState<JobSummary[]>([]);
  const [selectedJobId, setSelectedJobId] = useState<number>(0);
  const [evaluation, setEvaluation] = useState<EligibilityEvaluation | null>(null);
  const [loadingJobs, setLoadingJobs] = useState(true);
  const [checking, setChecking] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    pipelineReader
      .browseJobs({ pageNumber: 1, pageSize: 50 }, controller.signal)
      .then((res) => {
        setJobs(res.items);
        if (res.items[0]) setSelectedJobId(res.items[0].jobId);
      })
      .catch((err) => {
        if (!controller.signal.aborted) setError(extractErrorMessage(err, 'Failed to load active jobs.'));
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoadingJobs(false);
      });
    return () => controller.abort();
  }, []);

  const handleCheck = async () => {
    if (!selectedJobId) return;
    setChecking(true);
    setError(null);
    try {
      const res = await pipelineReader.checkEligibility(selectedJobId);
      setEvaluation(res);
    } catch (err) {
      setError(extractErrorMessage(err, 'Eligibility check failed.'));
    } finally {
      setChecking(false);
    }
  };

  if (loadingJobs) return <LoadingSpinner label="Loading jobs..." />;

  return (
    <div className="space-y-6">
      <Card title="Smart Eligibility Checker" subtitle="Verify your eligibility against any active job criteria before applying">
        <div className="flex flex-wrap items-end gap-3">
          <div className="min-w-[240px] flex-1">
            <ThemedSelect
              label="Select Job Opportunity"
              includeEmptyOption={false}
              value={selectedJobId}
              onValueChange={(val) => setSelectedJobId(Number(val))}
              placeholder={jobs.length === 0 ? 'No active jobs available' : 'Select a job opportunity'}
              options={
                jobs.length === 0
                  ? [{ value: 0, label: 'No active jobs available' }]
                  : jobs.map((j) => ({
                      value: j.jobId,
                      label: `${j.title} — ${j.companyName}`,
                    }))
              }
            />
          </div>
          <Button onClick={handleCheck} isLoading={checking} disabled={!selectedJobId}>
            <ClipboardCheck className="h-4 w-4" />
            Check Eligibility
          </Button>
        </div>
        {error && <p className="mt-3 text-sm text-rose-600">{error}</p>}
      </Card>

      {evaluation && (
        <Card
          title={evaluation.jobTitle}
          subtitle={`Skill Match: ${evaluation.skillMatchPercentage}%`}
          action={
            <StatusBadge
              label={evaluation.isEligible ? 'Eligible' : 'Not Eligible'}
              variant={evaluation.isEligible ? 'success' : 'danger'}
            />
          }
        >
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            <div>
              <h4 className="text-sm font-semibold text-emerald-800">Satisfied Conditions</h4>
              <ul className="mt-2 space-y-1 text-sm text-slate-700">
                {evaluation.satisfiedConditions.map((c, idx) => (
                  <li key={idx}>• {c}</li>
                ))}
              </ul>
            </div>
            <div>
              <h4 className="text-sm font-semibold text-rose-800">Unsatisfied Mandatory Conditions</h4>
              {evaluation.unsatisfiedMandatoryConditions.length === 0 ? (
                <p className="mt-2 text-sm text-emerald-700">None — you satisfy all mandatory criteria.</p>
              ) : (
                <ul className="mt-2 space-y-1 text-sm text-rose-700">
                  {evaluation.unsatisfiedMandatoryConditions.map((c, idx) => (
                    <li key={idx}>• {c}</li>
                  ))}
                </ul>
              )}
            </div>
          </div>
          <div className="mt-4 flex justify-end">
            <Link
              to={`/student/jobs/${evaluation.jobId}`}
              className="rounded-lg bg-navy-900 px-4 py-2 text-sm font-semibold text-white hover:bg-navy-800"
            >
              Open Job & Apply
            </Link>
          </div>
        </Card>
      )}
    </div>
  );
}
