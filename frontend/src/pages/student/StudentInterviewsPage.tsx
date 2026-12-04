import { useEffect, useState } from 'react';
import { CalendarClock } from 'lucide-react';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { pipelineReader } from '../../services/pipelineReader';
import type { InterviewItem } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function StudentInterviewsPage() {
  const [interviews, setInterviews] = useState<InterviewItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    pipelineReader
      .getMyInterviews(controller.signal)
      .then((res) => setInterviews(res))
      .catch((err) => {
        if (!controller.signal.aborted) setError(extractErrorMessage(err, 'Failed to load interviews.'));
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, []);

  if (loading) return <LoadingSpinner label="Loading interview schedule..." />;

  return (
    <Card title="Interview Schedule" subtitle="Your upcoming and completed interview rounds">
      {error && (
        <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
          {error}
        </div>
      )}

      {interviews.length === 0 ? (
        <EmptyState
          icon={CalendarClock}
          title="No interviews scheduled yet"
          description="When a recruiter schedules an interview round, date, time, and meeting link or venue will appear here."
        />
      ) : (
        <div className="space-y-3">
          {interviews.map((i) => (
            <div key={i.interviewId} className="rounded-xl border border-slate-200 p-4">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <p className="text-base font-semibold text-slate-900">
                    Round {i.roundNumber}: {i.roundName} — {i.jobTitle}
                  </p>
                  <p className="text-sm text-brand-700">{i.companyName}</p>
                  <p className="mt-1 text-xs text-slate-600">
                    {formatUtcToLocal(i.scheduledAtUtc)} · {i.durationMinutes} mins · Mode: {i.mode}
                  </p>
                  <p className="mt-1 text-xs text-slate-700">
                    <span className="font-semibold">{i.mode === 'Online' ? 'Meeting Link:' : 'Venue:'}</span>{' '}
                    {i.meetingLinkOrVenue}
                  </p>
                  {i.instructions && <p className="mt-1 text-xs text-slate-500">Instructions: {i.instructions}</p>}
                  {i.feedback && <p className="mt-1 text-xs text-slate-600">Feedback: {i.feedback}</p>}
                </div>
                <div className="flex items-center gap-2">
                  <StatusBadge label={i.status} variant={i.status === 'Completed' ? 'success' : 'info'} />
                  <StatusBadge
                    label={`Result: ${i.result}`}
                    variant={i.result === 'Passed' ? 'success' : i.result === 'Failed' ? 'danger' : 'neutral'}
                  />
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </Card>
  );
}
