import { useEffect, useState } from 'react';
import { AlertCircle, CheckCircle2, Info } from 'lucide-react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import { studentReader } from '../../services/studentReader';
import type { EligibilityEvaluation, JobDetail } from '../../types/pipeline.types';
import type { StudentResume } from '../../types/student.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function JobDetailsPage() {
  const { id } = useParams();
  const jobId = Number(id);
  const navigate = useNavigate();
  const { showToast } = useToast();

  const [detail, setDetail] = useState<JobDetail | null>(null);
  const [eligibility, setEligibility] = useState<EligibilityEvaluation | null>(null);
  const [resumes, setResumes] = useState<StudentResume[]>([]);
  const [selectedResumeId, setSelectedResumeId] = useState<number>(0);
  const [coverNote, setCoverNote] = useState('');
  const [loading, setLoading] = useState(true);
  const [applying, setApplying] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!jobId) return;
    const controller = new AbortController();
    Promise.all([
      pipelineReader.getJobDetail(jobId, controller.signal),
      pipelineReader.checkEligibility(jobId, controller.signal),
      studentReader.getResumes(controller.signal),
    ])
      .then(([jobRes, eligRes, resumeList]) => {
        setDetail(jobRes);
        setEligibility(eligRes);
        setResumes(resumeList);
        const def = resumeList.find((r) => r.isDefault) ?? resumeList[0];
        if (def) setSelectedResumeId(def.id);
        setError(null);
      })
      .catch((err) => {
        if (!controller.signal.aborted) setError(extractErrorMessage(err, 'Failed to load job details.'));
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [jobId]);

  const handleApply = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedResumeId) {
      showToast('Upload and select a PDF resume before applying.', 'error');
      return;
    }
    setApplying(true);
    try {
      await pipelineReader.applyForJob({
        jobId,
        resumeId: selectedResumeId,
        coverNote: coverNote.trim() || undefined,
      });
      showToast('Application submitted successfully!', 'success');
      navigate('/student/applications');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Unable to submit application.'), 'error');
    } finally {
      setApplying(false);
    }
  };

  if (loading) return <LoadingSpinner label="Evaluating job requirements and eligibility..." />;
  if (error || !detail) {
    return (
      <Card title="Job Details">
        <p className="text-sm text-rose-600">{error ?? 'Job not found.'}</p>
      </Card>
    );
  }

  const { job } = detail;

  return (
    <div className="space-y-6">
      <Card
        title={job.title}
        subtitle={`${job.companyName} · ${job.location} (${job.workMode}) · ${job.jobType}`}
        action={
          <div className="flex items-center gap-2">
            <StatusBadge label={job.status} variant={job.status === 'Active' ? 'success' : 'neutral'} />
            {job.hasApplied && <StatusBadge label="Already Applied" variant="info" />}
          </div>
        }
      >
        <div className="space-y-4 text-sm text-slate-700">
          <p className="whitespace-pre-line">{job.description}</p>
          <div className="grid grid-cols-1 gap-3 rounded-lg bg-slate-50 p-4 sm:grid-cols-3">
            <div>
              <p className="text-xs text-slate-500">Compensation</p>
              <p className="font-semibold text-slate-900">
                {job.salaryMin || job.salaryMax
                  ? `${job.currency} ${job.salaryMin ?? '—'} - ${job.salaryMax ?? '—'}`
                  : 'As per company norms'}
              </p>
            </div>
            <div>
              <p className="text-xs text-slate-500">Openings</p>
              <p className="font-semibold text-slate-900">{job.openingsCount}</p>
            </div>
            <div>
              <p className="text-xs text-slate-500">Application Deadline</p>
              <p className="font-semibold text-slate-900">{formatUtcToLocal(job.applicationDeadlineUtc)}</p>
            </div>
          </div>
        </div>
      </Card>

      {eligibility && (
        <Card
          title="Smart Eligibility Check"
          subtitle="Verified dynamically by the backend against your academic and skill profile"
          action={
            <StatusBadge
              label={eligibility.isEligible ? 'Eligible' : 'Not Eligible'}
              variant={eligibility.isEligible ? 'success' : 'danger'}
            />
          }
        >
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="space-y-2 rounded-lg border border-emerald-200 bg-emerald-50/50 p-4">
              <p className="flex items-center gap-1.5 text-sm font-semibold text-emerald-900">
                <CheckCircle2 className="h-4 w-4 text-emerald-600" />
                Satisfied Conditions
              </p>
              {eligibility.satisfiedConditions.length === 0 ? (
                <p className="text-xs text-slate-500">No conditions matched yet.</p>
              ) : (
                <ul className="space-y-1 text-xs text-emerald-900">
                  {eligibility.satisfiedConditions.map((c, idx) => (
                    <li key={idx}>• {c}</li>
                  ))}
                </ul>
              )}
            </div>

            <div className="space-y-2 rounded-lg border border-rose-200 bg-rose-50/50 p-4">
              <p className="flex items-center gap-1.5 text-sm font-semibold text-rose-900">
                <AlertCircle className="h-4 w-4 text-rose-600" />
                Unmet Mandatory Conditions
              </p>
              {eligibility.unsatisfiedMandatoryConditions.length === 0 ? (
                <p className="text-xs text-emerald-700">All mandatory criteria satisfied.</p>
              ) : (
                <ul className="space-y-1 text-xs text-rose-900">
                  {eligibility.unsatisfiedMandatoryConditions.map((c, idx) => (
                    <li key={idx}>• {c}</li>
                  ))}
                </ul>
              )}

              {eligibility.unmetPreferredConditions.length > 0 && (
                <div className="mt-3 border-t border-rose-200 pt-2">
                  <p className="flex items-center gap-1 text-xs font-semibold text-amber-800">
                    <Info className="h-3.5 w-3.5" />
                    Preferred (Non-blocking)
                  </p>
                  <ul className="mt-1 space-y-0.5 text-xs text-amber-900">
                    {eligibility.unmetPreferredConditions.map((c, idx) => (
                      <li key={idx}>• {c}</li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          </div>
        </Card>
      )}

      {!job.hasApplied && job.status === 'Active' && (
        <Card title="Submit Application" subtitle="Select which resume version to attach to this application">
          {resumes.length === 0 ? (
            <p className="text-sm text-amber-700">
              You have not uploaded a PDF resume yet.{' '}
              <Link to="/student/resumes" className="font-semibold underline">
                Upload a resume first
              </Link>
              .
            </p>
          ) : (
            <form onSubmit={handleApply} className="space-y-4">
              <ThemedSelect
                label="Resume Version"
                includeEmptyOption={false}
                value={selectedResumeId}
                onValueChange={(val) => setSelectedResumeId(Number(val))}
                options={resumes.map((r) => ({
                  value: r.id,
                  label: `${r.title} (v${r.versionNumber})${r.isDefault ? ' [Default]' : ''}`,
                }))}
              />
              <div>
                <label className="mb-1.5 block text-sm font-semibold text-navy-950">Cover Note (optional)</label>
                <textarea
                  rows={3}
                  value={coverNote}
                  onChange={(e) => setCoverNote(e.target.value)}
                  placeholder="Share why you are a strong fit for this role..."
                  className="w-full rounded-xl border border-slate-200 bg-slate-50/75 p-3 text-sm text-slate-900 transition-all placeholder:text-slate-400 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20"
                />
              </div>
              <div className="flex justify-end">
                <Button
                  type="submit"
                  isLoading={applying}
                  disabled={Boolean(eligibility && !eligibility.canApply)}
                >
                  Apply Now
                </Button>
              </div>
            </form>
          )}
        </Card>
      )}
    </div>
  );
}
