import { useCallback, useEffect, useRef, useState } from 'react';
import { CheckCircle2, Download, FileText, Trash2, Upload } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { ConfirmDialog } from '../../components/common/ConfirmDialog';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { FormInput } from '../../components/forms/FormInput';
import { useToast } from '../../context/ToastContext';
import { studentReader } from '../../services/studentReader';
import type { StudentResume } from '../../types/student.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function ResumeManagementPage() {
  const { showToast } = useToast();
  const fileInputRef = useRef<HTMLInputElement | null>(null);
  const [resumes, setResumes] = useState<StudentResume[]>([]);
  const [loading, setLoading] = useState(true);
  const [uploading, setUploading] = useState(false);
  const [title, setTitle] = useState('');
  const [isDefault, setIsDefault] = useState(true);
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [pendingDelete, setPendingDelete] = useState<StudentResume | null>(null);

  const loadResumes = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    studentReader
      .getResumes(signal)
      .then((data) => setResumes(data))
      .catch((err) => {
        if (!signal?.aborted) showToast(extractErrorMessage(err, 'Failed to load resumes.'), 'error');
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [showToast]);

  useEffect(() => {
    const controller = new AbortController();
    loadResumes(controller.signal);
    return () => controller.abort();
  }, [loadResumes]);

  const handleUpload = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedFile) {
      showToast('Please select a PDF file.', 'error');
      return;
    }
    setUploading(true);
    try {
      await studentReader.uploadResume(title.trim() || selectedFile.name, isDefault, selectedFile);
      showToast('Resume uploaded securely.', 'success');
      setTitle('');
      setSelectedFile(null);
      if (fileInputRef.current) fileInputRef.current.value = '';
      loadResumes();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to upload resume.'), 'error');
    } finally {
      setUploading(false);
    }
  };

  const handleDownload = async (resume: StudentResume) => {
    try {
      const blob = await studentReader.downloadResumeBlob(resume.id);
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = resume.originalFileName;
      a.click();
      URL.revokeObjectURL(url);
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to download resume.'), 'error');
    }
  };

  const handleSetDefault = async (resumeId: number) => {
    try {
      await studentReader.setDefaultResume(resumeId);
      showToast('Default resume updated.', 'success');
      loadResumes();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to set default resume.'), 'error');
    }
  };

  const handleDelete = async () => {
    if (!pendingDelete) return;
    try {
      await studentReader.deleteResume(pendingDelete.id);
      showToast('Resume deleted.', 'info');
      setPendingDelete(null);
      loadResumes();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Cannot delete resume.'), 'error');
      setPendingDelete(null);
    }
  };

  return (
    <div className="space-y-6">
      <Card title="Upload PDF Resume" subtitle="PDF files only (max 5 MB). Resumes are stored privately outside the public web root.">
        <form onSubmit={handleUpload} className="space-y-4">
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <FormInput
              label="Resume Title"
              placeholder="Software Engineer Resume 2026"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              required
            />
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">PDF File</label>
              <input
                ref={fileInputRef}
                type="file"
                accept=".pdf,application/pdf"
                onChange={(e) => setSelectedFile(e.target.files?.[0] ?? null)}
                className="block w-full rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-sm file:mr-3 file:rounded-md file:border-0 file:bg-navy-900 file:px-3 file:py-1 file:text-xs file:font-semibold file:text-white"
              />
            </div>
          </div>
          <div className="flex flex-wrap items-center justify-between gap-3">
            <label className="flex items-center gap-2 text-sm text-slate-700">
              <input
                type="checkbox"
                checked={isDefault}
                onChange={(e) => setIsDefault(e.target.checked)}
                className="h-4 w-4 rounded border-slate-300"
              />
              Set as default resume for job applications
            </label>
            <Button type="submit" isLoading={uploading}>
              <Upload className="h-4 w-4" />
              Upload PDF
            </Button>
          </div>
        </form>
      </Card>

      <Card title="Uploaded Resume Versions" subtitle="Manage versions and choose which resume to submit with applications">
        {loading ? (
          <LoadingSpinner label="Loading resumes..." />
        ) : resumes.length === 0 ? (
          <EmptyState
            icon={FileText}
            title="No resumes uploaded"
            description="Upload your PDF resume above before applying to campus placements."
          />
        ) : (
          <div className="space-y-3">
            {resumes.map((r) => (
              <div key={r.id} className="flex flex-wrap items-center justify-between gap-4 rounded-lg border border-slate-200 p-4">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <p className="font-semibold text-slate-900">{r.title}</p>
                    <StatusBadge label={`v${r.versionNumber}`} variant="neutral" />
                    {r.isDefault && <StatusBadge label="Default" variant="success" />}
                  </div>
                  <p className="text-xs text-slate-500">
                    {r.originalFileName} · {(r.fileSizeBytes / 1024).toFixed(1)} KB · Uploaded {formatUtcToLocal(r.uploadedAtUtc)}
                  </p>
                </div>
                <div className="flex items-center gap-2">
                  {!r.isDefault && (
                    <Button variant="secondary" onClick={() => handleSetDefault(r.id)}>
                      <CheckCircle2 className="h-4 w-4" />
                      Set Default
                    </Button>
                  )}
                  <Button variant="secondary" onClick={() => handleDownload(r)}>
                    <Download className="h-4 w-4" />
                    Download
                  </Button>
                  <Button variant="danger" onClick={() => setPendingDelete(r)}>
                    <Trash2 className="h-4 w-4" />
                  </Button>
                </div>
              </div>
            ))}
          </div>
        )}
      </Card>

      <ConfirmDialog
        open={Boolean(pendingDelete)}
        title="Delete Resume Version?"
        description={`Delete "${pendingDelete?.title ?? ''}"? Resumes linked to submitted applications cannot be deleted.`}
        confirmLabel="Delete"
        danger
        onCancel={() => setPendingDelete(null)}
        onConfirm={handleDelete}
      />
    </div>
  );
}
