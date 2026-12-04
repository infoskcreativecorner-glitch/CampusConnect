import { useCallback, useEffect, useState } from 'react';
import { CalendarClock } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { Modal } from '../../components/common/Modal';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { InterviewItem } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function RecruiterInterviewsPage() {
  const { showToast } = useToast();
  const [interviews, setInterviews] = useState<InterviewItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [editing, setEditing] = useState<InterviewItem | null>(null);
  const [status, setStatus] = useState('Completed');
  const [result, setResult] = useState('Passed');
  const [feedback, setFeedback] = useState('');
  const [saving, setSaving] = useState(false);

  const loadInterviews = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    pipelineReader
      .getRecruiterInterviews({}, signal)
      .then((res) => setInterviews(res))
      .catch((err) => {
        if (!signal?.aborted) showToast(extractErrorMessage(err, 'Failed to load interviews.'), 'error');
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [showToast]);

  useEffect(() => {
    const controller = new AbortController();
    loadInterviews(controller.signal);
    return () => controller.abort();
  }, [loadInterviews]);

  const handleSave = async () => {
    if (!editing) return;
    setSaving(true);
    try {
      await pipelineReader.updateInterview(editing.interviewId, { status, result, feedback });
      showToast('Interview feedback saved.', 'success');
      setEditing(null);
      loadInterviews();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update interview.'), 'error');
    } finally {
      setSaving(false);
    }
  };

  if (loading) return <LoadingSpinner label="Loading scheduled interviews..." />;

  return (
    <Card title="Interview Scheduling & Results" subtitle="Manage multi-round interviews and record candidate feedback">
      {interviews.length === 0 ? (
        <EmptyState
          icon={CalendarClock}
          title="No interviews scheduled yet"
          description="Open View Applications and click Schedule on shortlisted candidates."
        />
      ) : (
        <div className="space-y-3">
          {interviews.map((i) => (
            <div key={i.interviewId} className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-slate-200 p-4">
              <div>
                <p className="font-semibold text-slate-900">
                  {i.studentName} · Round {i.roundNumber}: {i.roundName}
                </p>
                <p className="text-xs text-slate-500">
                  {i.jobTitle} · {formatUtcToLocal(i.scheduledAtUtc)} · {i.mode}: {i.meetingLinkOrVenue}
                </p>
                {i.feedback && <p className="mt-1 text-xs text-slate-600">Feedback: {i.feedback}</p>}
              </div>
              <div className="flex items-center gap-2">
                <StatusBadge label={i.status} variant={i.status === 'Completed' ? 'success' : 'info'} />
                <StatusBadge label={i.result} variant={i.result === 'Passed' ? 'success' : i.result === 'Failed' ? 'danger' : 'neutral'} />
                <Button
                  variant="secondary"
                  onClick={() => {
                    setEditing(i);
                    setStatus(i.status === 'Scheduled' ? 'Completed' : i.status);
                    setResult(i.result);
                    setFeedback(i.feedback ?? '');
                  }}
                >
                  Update Result
                </Button>
              </div>
            </div>
          ))}
        </div>
      )}

      <Modal open={Boolean(editing)} title="Update Interview Result" onClose={() => setEditing(null)}>
        <div className="space-y-4">
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <ThemedSelect
              label="Interview Status"
              includeEmptyOption={false}
              value={status}
              onValueChange={setStatus}
              options={[
                { value: 'Scheduled', label: 'Scheduled' },
                { value: 'Rescheduled', label: 'Rescheduled' },
                { value: 'Completed', label: 'Completed' },
                { value: 'Cancelled', label: 'Cancelled' },
              ]}
            />
            <ThemedSelect
              label="Result"
              includeEmptyOption={false}
              value={result}
              onValueChange={setResult}
              options={[
                { value: 'Pending', label: 'Pending' },
                { value: 'Passed', label: 'Passed' },
                { value: 'Failed', label: 'Failed' },
              ]}
            />
          </div>
          <div>
            <label className="mb-1.5 block text-sm font-semibold text-navy-950">Interviewer Feedback</label>
            <textarea
              rows={3}
              value={feedback}
              onChange={(e) => setFeedback(e.target.value)}
              className="w-full rounded-xl border border-slate-200 bg-slate-50/75 p-3 text-sm text-slate-900 transition-all focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20"
            />
          </div>
          <div className="flex justify-end gap-2">
            <Button variant="secondary" onClick={() => setEditing(null)}>Cancel</Button>
            <Button isLoading={saving} onClick={handleSave}>Save Result</Button>
          </div>
        </div>
      </Modal>
    </Card>
  );
}
