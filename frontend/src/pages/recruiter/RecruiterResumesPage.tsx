import { useEffect, useState } from 'react';
import { Download } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { PagedResult } from '../../types/api.types';
import type { JobApplication } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function RecruiterResumesPage() {
  const { showToast } = useToast();
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<PagedResult<JobApplication> | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    pipelineReader
      .getRecruiterApplications({ pageNumber, pageSize: 10 }, controller.signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!controller.signal.aborted) showToast(extractErrorMessage(err, 'Failed to load resumes.'), 'error');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, [pageNumber, showToast]);

  const handleDownload = async (app: JobApplication) => {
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

  const columns: TableColumn<JobApplication>[] = [
    { key: 'student', header: 'Candidate', render: (a) => <span className="font-medium text-slate-900">{a.studentName}</span> },
    { key: 'role', header: 'Applied Role', render: (a) => a.jobTitle },
    { key: 'resume', header: 'Resume Version', render: (a) => `${a.resumeTitle} (v${a.resumeVersion})` },
    {
      key: 'download',
      header: 'PDF File',
      render: (a) => (
        <Button variant="secondary" onClick={() => handleDownload(a)}>
          <Download className="h-4 w-4" />
          Download
        </Button>
      ),
    },
  ];

  return (
    <Card title="Authorized Applicant Resumes" subtitle="Only resumes submitted to your company's job postings are accessible">
      {loading ? (
        <LoadingSpinner label="Loading applicant resumes..." />
      ) : (
        <>
          <DataTable columns={columns} rows={data?.items ?? []} rowKey={(a) => a.applicationId} emptyMessage="No applicant resumes available." />
          <PaginationBar pageNumber={data?.pageNumber ?? 1} totalPages={data?.totalPages ?? 1} totalCount={data?.totalCount ?? 0} onPageChange={setPageNumber} />
        </>
      )}
    </Card>
  );
}
