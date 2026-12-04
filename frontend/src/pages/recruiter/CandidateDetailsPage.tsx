import { useEffect, useState } from 'react';
import { Download } from 'lucide-react';
import { useParams } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { ApplicationDetail } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function CandidateDetailsPage() {
  const { id } = useParams();
  const applicationId = Number(id);
  const { showToast } = useToast();
  const [detail, setDetail] = useState<ApplicationDetail | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!applicationId) return;
    const controller = new AbortController();
    pipelineReader
      .getApplicationDetail(applicationId, controller.signal)
      .then((res) => setDetail(res))
      .catch((err) => {
        if (!controller.signal.aborted) showToast(extractErrorMessage(err, 'Failed to load candidate details.'), 'error');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, [applicationId, showToast]);

  const handleDownload = async () => {
    if (!detail) return;
    try {
      const blob = await pipelineReader.downloadApplicantResumeBlob(detail.application.resumeId);
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = detail.application.resumeFileName;
      a.click();
      URL.revokeObjectURL(url);
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to download resume.'), 'error');
    }
  };

  if (loading) return <LoadingSpinner label="Loading candidate profile..." />;
  if (!detail) return <Card title="Candidate Details"><p className="text-sm text-slate-500">Application not found.</p></Card>;

  const { application: a } = detail;

  return (
    <div className="space-y-6">
      <Card
        title={a.studentName}
        subtitle={`${a.studentEmail} · ${a.departmentName} (${a.courseName}) · Batch ${a.graduationYear}`}
        action={<StatusBadge label={a.currentStatus} variant="info" />}
      >
        <div className="grid grid-cols-1 gap-4 text-sm sm:grid-cols-3">
          <div>
            <p className="text-xs text-slate-500">Current CGPA / Arrears</p>
            <p className="font-semibold text-slate-900">
              {a.currentCgpa ?? '—'} CGPA · {a.currentArrears ?? 0} arrears
            </p>
          </div>
          <div>
            <p className="text-xs text-slate-500">Applied Role</p>
            <p className="font-semibold text-slate-900">{a.jobTitle}</p>
          </div>
          <div>
            <Button variant="secondary" onClick={handleDownload}>
              <Download className="h-4 w-4" />
              Download Resume ({a.resumeTitle})
            </Button>
          </div>
        </div>
        {a.coverNote && (
          <p className="mt-4 rounded-lg bg-slate-50 p-3 text-sm text-slate-700">
            <span className="font-semibold">Cover Note:</span> {a.coverNote}
          </p>
        )}
      </Card>

      <Card title="Status History & Interview Rounds">
        <div className="space-y-3">
          {detail.history.map((h) => (
            <div key={h.id} className="rounded-lg border border-slate-200 p-3 text-sm">
              <div className="flex justify-between">
                <span className="font-semibold text-navy-900">{h.fromStatus ? `${h.fromStatus} → ` : ''}{h.toStatus}</span>
                <span className="text-xs text-slate-500">{formatUtcToLocal(h.changedAtUtc)}</span>
              </div>
              <p className="text-xs text-slate-600">{h.changedByName}{h.remarks ? ` — ${h.remarks}` : ''}</p>
            </div>
          ))}
        </div>
      </Card>
    </div>
  );
}
