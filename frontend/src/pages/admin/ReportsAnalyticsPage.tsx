import { useEffect, useState } from 'react';
import { Download, FileSpreadsheet } from 'lucide-react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Legend,
  Line,
  LineChart,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { ChartCard } from '../../components/charts/ChartCard';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { DataTable, type TableColumn } from '../../components/tables/DataTable';
import { useToast } from '../../context/ToastContext';
import { insightsReader } from '../../services/insightsReader';
import type { JobApplicationStat, PlacementAnalytics } from '../../types/insights.types';
import { extractErrorMessage } from '../../utils/errorHandler';

const PIE_COLORS = ['#0F294A', '#2563EB', '#10B981', '#F59E0B', '#EF4444', '#6366F1'];

export function ReportsAnalyticsPage() {
  const { showToast } = useToast();
  const [analytics, setAnalytics] = useState<PlacementAnalytics | null>(null);
  const [loading, setLoading] = useState(true);
  const [exporting, setExporting] = useState<'excel' | 'pdf' | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    insightsReader
      .getPlacementAnalytics(controller.signal)
      .then((res) => setAnalytics(res))
      .catch((err) => {
        if (!controller.signal.aborted) showToast(extractErrorMessage(err, 'Failed to load analytics.'), 'error');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, [showToast]);

  const handleExport = async (format: 'excel' | 'pdf') => {
    setExporting(format);
    try {
      const blob = await insightsReader.exportPlacementsReport(format);
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = format === 'excel' ? 'CampusConnect-Placements.xlsx' : 'CampusConnect-Placements.pdf';
      a.click();
      URL.revokeObjectURL(url);
      showToast(`Exported ${format.toUpperCase()} report.`, 'success');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Export failed.'), 'error');
    } finally {
      setExporting(null);
    }
  };

  if (loading) return <LoadingSpinner label="Generating live placement analytics..." />;
  if (!analytics) return null;

  const jobColumns: TableColumn<JobApplicationStat>[] = [
    { key: 'title', header: 'Job Title', render: (j) => <span className="font-medium text-slate-900">{j.jobTitle}</span> },
    { key: 'company', header: 'Company', render: (j) => j.companyName },
    { key: 'openings', header: 'Openings', render: (j) => j.openingsCount },
    { key: 'applicants', header: 'Applicants', render: (j) => j.applicantCount },
    { key: 'shortlisted', header: 'Shortlisted', render: (j) => j.shortlistedCount },
    { key: 'selected', header: 'Selected', render: (j) => j.selectedCount },
    { key: 'rejected', header: 'Rejected', render: (j) => j.rejectedCount },
  ];

  return (
    <div className="space-y-6">
      <Card
        title="Placement Reports & Analytics"
        subtitle="All 7 analytical datasets powered dynamically from MySQL"
        action={
          <div className="flex flex-wrap gap-2">
            <Button variant="secondary" isLoading={exporting === 'excel'} onClick={() => handleExport('excel')}>
              <FileSpreadsheet className="h-4 w-4" />
              Export Excel
            </Button>
            <Button isLoading={exporting === 'pdf'} onClick={() => handleExport('pdf')}>
              <Download className="h-4 w-4" />
              Export PDF
            </Button>
          </div>
        }
      >
        <p className="text-sm text-slate-500">
          Review department-wise, course-wise, company-wise, monthly, year-wise, and job-level placement performance.
        </p>
      </Card>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <ChartCard title="1. Department-Wise Placements" subtitle="Total vs. placed students per department">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={analytics.departmentPlacements}>
              <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
              <XAxis dataKey="departmentCode" tick={{ fontSize: 12 }} />
              <YAxis allowDecimals={false} />
              <Tooltip />
              <Legend />
              <Bar dataKey="totalStudents" name="Total Students" fill="#94a3b8" radius={[4, 4, 0, 0]} />
              <Bar dataKey="placedStudents" name="Placed" fill="#0F294A" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </ChartCard>

        <ChartCard title="2. Course-Wise Placements" subtitle="Placement distribution across degree programs">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={analytics.coursePlacements}>
              <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
              <XAxis dataKey="courseCode" tick={{ fontSize: 12 }} />
              <YAxis allowDecimals={false} />
              <Tooltip />
              <Legend />
              <Bar dataKey="totalStudents" name="Students" fill="#cbd5e1" radius={[4, 4, 0, 0]} />
              <Bar dataKey="placedStudents" name="Placed" fill="#2563EB" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </ChartCard>

        <ChartCard title="3. Company-Wise Recruitment" subtitle="Applications vs. final selections per company">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={analytics.companyRecruitment}>
              <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
              <XAxis dataKey="companyName" tick={{ fontSize: 12 }} />
              <YAxis allowDecimals={false} />
              <Tooltip />
              <Legend />
              <Bar dataKey="totalApplications" name="Applications" fill="#3B82F6" radius={[4, 4, 0, 0]} />
              <Bar dataKey="selectedCount" name="Selected" fill="#10B981" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </ChartCard>

        <ChartCard title="4. Monthly Applications" subtitle="Application volume and outcome trends by month">
          <ResponsiveContainer width="100%" height="100%">
            <LineChart data={analytics.monthlyApplications}>
              <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
              <XAxis dataKey="monthKey" tick={{ fontSize: 12 }} />
              <YAxis allowDecimals={false} />
              <Tooltip />
              <Legend />
              <Line type="monotone" dataKey="totalApplications" name="Total" stroke="#0F294A" strokeWidth={2} />
              <Line type="monotone" dataKey="selectedCount" name="Selected" stroke="#10B981" strokeWidth={2} />
              <Line type="monotone" dataKey="rejectedCount" name="Rejected" stroke="#EF4444" strokeWidth={2} />
            </LineChart>
          </ResponsiveContainer>
        </ChartCard>

        <ChartCard title="5. Year-Wise Placement Trends" subtitle="Graduation batch placement growth">
          <ResponsiveContainer width="100%" height="100%">
            <LineChart data={analytics.yearlyTrends}>
              <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
              <XAxis dataKey="graduationYear" tick={{ fontSize: 12 }} />
              <YAxis allowDecimals={false} />
              <Tooltip />
              <Legend />
              <Line type="monotone" dataKey="totalStudents" name="Students" stroke="#64748b" strokeWidth={2} />
              <Line type="monotone" dataKey="placedStudents" name="Placed" stroke="#2563EB" strokeWidth={2} />
            </LineChart>
          </ResponsiveContainer>
        </ChartCard>

        <ChartCard title="6. Application Outcome Breakdown" subtitle="Selected vs. rejected and active pipeline statuses">
          <ResponsiveContainer width="100%" height="100%">
            <PieChart>
              <Pie
                data={analytics.selectionBreakdown}
                dataKey="count"
                nameKey="status"
                cx="50%"
                cy="50%"
                outerRadius={90}
                label
              >
                {analytics.selectionBreakdown.map((_, idx) => (
                  <Cell key={idx} fill={PIE_COLORS[idx % PIE_COLORS.length]} />
                ))}
              </Pie>
              <Tooltip />
              <Legend />
            </PieChart>
          </ResponsiveContainer>
        </ChartCard>
      </div>

      <Card title="7. Job Application Statistics" subtitle="Breakdown of applicants, shortlisted, selected, and rejected candidates per vacancy">
        <DataTable columns={jobColumns} rows={analytics.jobApplicationStats} rowKey={(j) => j.jobId} emptyMessage="No job statistics yet." />
      </Card>
    </div>
  );
}
