import { useCallback, useEffect, useState } from 'react';
import { Download, Search } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { Modal } from '../../components/common/Modal';
import { StatusBadge } from '../../components/common/StatusBadge';
import { FormInput } from '../../components/forms/FormInput';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { JobApplication } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';

interface RecruiterApplicationsPageProps {
  title?: string;
  subtitle?: string;
  initialStatus?: string;
}

export function RecruiterApplicationsPage({
  title = 'Candidate Applications',
  subtitle = 'Screen applicants for your company jobs, download resumes, and manage statuses',
  initialStatus = '',
}: RecruiterApplicationsPageProps) {
  const { showToast } = useToast();
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState(initialStatus);
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<JobApplication> | null>(null);
  const [loading, setLoading] = useState(true);

  const [statusModalApp, setStatusModalApp] = useState<JobApplication | null>(null);
  const [newStatus, setNewStatus] = useState('Shortlisted');
  const [remarks, setRemarks] = useState('');
  const [rejectionReason, setRejectionReason] = useState('');
  const [packageOffered, setPackageOffered] = useState('');
  const [savingStatus, setSavingStatus] = useState(false);

  const [interviewApp, setInterviewApp] = useState<JobApplication | null>(null);
  const [roundName, setRoundName] = useState('Technical Interview');
  const [scheduledAt, setScheduledAt] = useState('2026-12-10T10:00');
  const [mode, setMode] = useState<'Online' | 'Offline'>('Online');
  const [linkOrVenue, setLinkOrVenue] = useState('');
  const [instructions, setInstructions] = useState('');
  const [scheduling, setScheduling] = useState(false);

  useEffect(() => {
    setStatusFilter(initialStatus);
    setPageNumber(1);
  }, [initialStatus]);

  const loadApps = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    pipelineReader
      .getRecruiterApplications({ search, status: statusFilter, pageNumber, pageSize: 10 }, signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!signal?.aborted) showToast(extractErrorMessage(err, 'Failed to load applications.'), 'error');
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [search, statusFilter, pageNumber, showToast]);

  useEffect(() => {
    const controller = new AbortController();
    loadApps(controller.signal);
    return () => controller.abort();
  }, [loadApps]);

  const handleDownloadResume = async (app: JobApplication) => {
    try {
      const blob = await pipelineReader.downloadApplicantResumeBlob(app.resumeId);
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = app.resumeFileName;
      a.click();
      URL.revokeObjectURL(url);
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to download resume.'), 'error');
    }
  };

  const handleUpdateStatus = async () => {
    if (!statusModalApp) return;
    setSavingStatus(true);
    try {
      await pipelineReader.updateApplicationStatus(statusModalApp.applicationId, {
        newStatus,
        remarks: remarks.trim() || undefined,
        rejectionReason: newStatus === 'Rejected' ? rejectionReason.trim() : undefined,
        packageOffered: newStatus === 'Selected' && packageOffered ? Number(packageOffered) : null,
      });
      showToast(`Candidate status updated to ${newStatus}.`, 'success');
      setStatusModalApp(null);
      loadApps();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update status.'), 'error');
    } finally {
      setSavingStatus(false);
    }
  };

  const handleScheduleInterview = async () => {
    if (!interviewApp) return;
    setScheduling(true);
    try {
      await pipelineReader.scheduleInterview({
        applicationId: interviewApp.applicationId,
        roundName,
        scheduledAtUtc: new Date(scheduledAt).toISOString(),
        durationMinutes: 45,
        mode,
        meetingLinkOrVenue: linkOrVenue,
        instructions: instructions.trim() || undefined,
      });
      showToast('Interview round scheduled.', 'success');
      setInterviewApp(null);
      loadApps();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to schedule interview.'), 'error');
    } finally {
      setScheduling(false);
    }
  };

  const columns: TableColumn<JobApplication>[] = [
    {
      key: 'candidate',
      header: 'Candidate',
      render: (a) => (
        <div>
          <Link to={`/recruiter/applications/${a.applicationId}`} className="font-semibold text-brand-700 hover:underline">
            {a.studentName}
          </Link>
          <p className="text-xs text-slate-500">{a.courseName} · CGPA: {a.currentCgpa ?? '—'} · Arrears: {a.currentArrears ?? 0}</p>
        </div>
      ),
    },
    { key: 'job', header: 'Applied Role', render: (a) => a.jobTitle },
    {
      key: 'resume',
      header: 'Resume',
      render: (a) => (
        <Button variant="ghost" onClick={() => handleDownloadResume(a)}>
          <Download className="h-4 w-4" />
          v{a.resumeVersion}
        </Button>
      ),
    },
    {
      key: 'status',
      header: 'Status',
      render: (a) => (
        <StatusBadge
          label={a.currentStatus}
          variant={a.currentStatus === 'Selected' ? 'success' : a.currentStatus === 'Rejected' ? 'danger' : 'info'}
        />
      ),
    },
    {
      key: 'actions',
      header: 'Actions',
      render: (a) => (
        <div className="flex items-center gap-2">
          {a.currentStatus !== 'Selected' && a.currentStatus !== 'Rejected' && (
            <>
              <Button
                variant="secondary"
                onClick={() => {
                  setStatusModalApp(a);
                  setNewStatus('Shortlisted');
                  setRemarks('');
                  setRejectionReason('');
                  setPackageOffered('');
                }}
              >
                Update Status
              </Button>
              <Button
                onClick={() => {
                  setInterviewApp(a);
                  setLinkOrVenue('');
                  setInstructions('');
                }}
              >
                Schedule
              </Button>
            </>
          )}
        </div>
      ),
    },
  ];

  return (
    <Card title={title} subtitle={subtitle}>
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
            placeholder="Search candidate name, email, or job title..."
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

      {loading ? (
        <LoadingSpinner label="Loading candidate applications..." />
      ) : (
        <>
          <DataTable
            columns={columns}
            rows={data?.items ?? []}
            rowKey={(a) => a.applicationId}
            emptyMessage="No applications matched your filter."
          />
          <PaginationBar
            pageNumber={data?.pageNumber ?? 1}
            totalPages={data?.totalPages ?? 1}
            totalCount={data?.totalCount ?? 0}
            onPageChange={setPageNumber}
          />
        </>
      )}

      <Modal open={Boolean(statusModalApp)} title="Update Application Status" onClose={() => setStatusModalApp(null)}>
        <div className="space-y-4">
          <p className="text-sm text-slate-600">
            Candidate: <span className="font-semibold text-slate-900">{statusModalApp?.studentName}</span>
          </p>
          <ThemedSelect
            label="New Status"
            includeEmptyOption={false}
            value={newStatus}
            onValueChange={setNewStatus}
            options={[
              { value: 'UnderReview', label: 'Under Review' },
              { value: 'Shortlisted', label: 'Shortlisted' },
              { value: 'Selected', label: 'Selected (Create Placement)' },
              { value: 'Rejected', label: 'Rejected' },
            ]}
          />
          {newStatus === 'Selected' && (
            <FormInput label="Package Offered (INR)" type="number" value={packageOffered} onChange={(e) => setPackageOffered(e.target.value)} placeholder="650000" />
          )}
          {newStatus === 'Rejected' && (
            <FormInput label="Rejection Reason (Required)" value={rejectionReason} onChange={(e) => setRejectionReason(e.target.value)} placeholder="Did not clear technical round" />
          )}
          <FormInput label="Remarks (optional)" value={remarks} onChange={(e) => setRemarks(e.target.value)} placeholder="Notes for audit history" />
          <div className="flex justify-end gap-2">
            <Button variant="secondary" onClick={() => setStatusModalApp(null)}>Cancel</Button>
            <Button variant={newStatus === 'Rejected' ? 'danger' : 'primary'} isLoading={savingStatus} onClick={handleUpdateStatus}>
              Save Status
            </Button>
          </div>
        </div>
      </Modal>

      <Modal open={Boolean(interviewApp)} title="Schedule Interview Round" onClose={() => setInterviewApp(null)}>
        <div className="space-y-3.5">
          <FormInput label="Round Name" value={roundName} onChange={(e) => setRoundName(e.target.value)} placeholder="Technical Round 1" />
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <FormInput label="Date & Time" type="datetime-local" value={scheduledAt} onChange={(e) => setScheduledAt(e.target.value)} />
            <ThemedSelect
              label="Mode"
              includeEmptyOption={false}
              value={mode}
              onValueChange={(val) => setMode(val as 'Online' | 'Offline')}
              options={[
                { value: 'Online', label: 'Online' },
                { value: 'Offline', label: 'Offline' },
              ]}
            />
          </div>
          <FormInput label={mode === 'Online' ? 'Meeting Link' : 'Campus Venue / Room'} value={linkOrVenue} onChange={(e) => setLinkOrVenue(e.target.value)} placeholder="https://meet.google.com/..." />
          <FormInput label="Instructions" value={instructions} onChange={(e) => setInstructions(e.target.value)} placeholder="Join 10 minutes early with college ID" />
          <div className="flex justify-end gap-2">
            <Button variant="secondary" onClick={() => setInterviewApp(null)}>Cancel</Button>
            <Button isLoading={scheduling} onClick={handleScheduleInterview}>Schedule Interview</Button>
          </div>
        </div>
      </Modal>
    </Card>
  );
}
