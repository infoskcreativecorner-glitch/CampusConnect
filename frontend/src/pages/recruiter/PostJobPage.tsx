import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { FormInput } from '../../components/forms/FormInput';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { useToast } from '../../context/ToastContext';
import { pipelineReader } from '../../services/pipelineReader';
import type { JobMetadataLookups } from '../../types/pipeline.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function PostJobPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [lookups, setLookups] = useState<JobMetadataLookups | null>(null);
  const [loadingLookups, setLoadingLookups] = useState(true);

  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [jobType, setJobType] = useState('FullTime');
  const [workMode, setWorkMode] = useState('OnSite');
  const [location, setLocation] = useState('');
  const [salaryMin, setSalaryMin] = useState('');
  const [salaryMax, setSalaryMax] = useState('');
  const [openingsCount, setOpeningsCount] = useState('1');
  const [deadline, setDeadline] = useState('2026-12-31T18:00');
  const [minCgpa, setMinCgpa] = useState('7.0');
  const [isCgpaMandatory, setIsCgpaMandatory] = useState(true);
  const [maxArrears, setMaxArrears] = useState('0');
  const [isArrearsMandatory, setIsArrearsMandatory] = useState(true);
  const [targetGradYear, setTargetGradYear] = useState('2026');
  const [isGradYearMandatory, setIsGradYearMandatory] = useState(true);
  const [minExperience, setMinExperience] = useState('0');
  const [isExpMandatory, setIsExpMandatory] = useState(false);
  const [enforceStrict, setEnforceStrict] = useState(true);

  const [selectedDeptIds, setSelectedDeptIds] = useState<number[]>([]);
  const [skillSelections, setSkillSelections] = useState<Record<number, { selected: boolean; mandatory: boolean }>>({});
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    const controller = new AbortController();
    pipelineReader
      .getJobLookups(controller.signal)
      .then((res) => setLookups(res))
      .catch((err) => {
        if (!controller.signal.aborted) showToast(extractErrorMessage(err, 'Failed to load job lookups.'), 'error');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoadingLookups(false);
      });
    return () => controller.abort();
  }, [showToast]);

  const toggleDept = (deptId: number) => {
    setSelectedDeptIds((prev) =>
      prev.includes(deptId) ? prev.filter((id) => id !== deptId) : [...prev, deptId],
    );
  };

  const toggleSkill = (skillId: number) => {
    setSkillSelections((prev) => {
      const curr = prev[skillId];
      return {
        ...prev,
        [skillId]: { selected: !curr?.selected, mandatory: curr?.mandatory ?? true },
      };
    });
  };

  const toggleSkillMandatory = (skillId: number) => {
    setSkillSelections((prev) => ({
      ...prev,
      [skillId]: { selected: true, mandatory: !(prev[skillId]?.mandatory ?? true) },
    }));
  };

  const handleSubmit = async (saveAsDraft: boolean) => {
    setSubmitting(true);
    try {
      const programRules = selectedDeptIds.map((deptId) => ({
        departmentId: deptId,
        courseId: null,
        isMandatory: true,
      }));

      const skillRules = Object.entries(skillSelections)
        .filter(([, cfg]) => cfg.selected)
        .map(([skillId, cfg]) => ({
          skillId: Number(skillId),
          isMandatory: cfg.mandatory,
        }));

      await pipelineReader.createJob({
        title,
        description,
        jobType,
        workMode,
        location,
        salaryMin: salaryMin ? Number(salaryMin) : null,
        salaryMax: salaryMax ? Number(salaryMax) : null,
        currency: 'INR',
        openingsCount: Number(openingsCount) || 1,
        applicationDeadlineUtc: new Date(deadline).toISOString(),
        saveAsDraft,
        minCgpa: minCgpa ? Number(minCgpa) : null,
        isCgpaMandatory,
        maxActiveArrears: maxArrears !== '' ? Number(maxArrears) : null,
        isArrearsMandatory,
        targetGraduationYear: targetGradYear ? Number(targetGradYear) : null,
        isGraduationYearMandatory: isGradYearMandatory,
        minExperienceMonths: Number(minExperience) || 0,
        isExperienceMandatory: isExpMandatory,
        enforceStrictEligibility: enforceStrict,
        programRules,
        skillRules,
      });

      showToast(
        saveAsDraft ? 'Job saved as draft.' : 'Job submitted for Admin approval.',
        'success',
      );
      navigate('/recruiter/jobs');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to save job posting.'), 'error');
    } finally {
      setSubmitting(false);
    }
  };

  if (loadingLookups) return <LoadingSpinner label="Loading job creation form..." />;

  return (
    <div className="space-y-6">
      <Card title="Post New Job Vacancy" subtitle="Define role details and Smart Eligibility Checker criteria">
        <div className="space-y-4">
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <FormInput label="Job Title" value={title} onChange={(e) => setTitle(e.target.value)} placeholder="Junior .NET Developer" required />
            <FormInput label="Location" value={location} onChange={(e) => setLocation(e.target.value)} placeholder="Chennai" required />
            <ThemedSelect
              label="Job Type"
              includeEmptyOption={false}
              value={jobType}
              onValueChange={setJobType}
              options={[
                { value: 'FullTime', label: 'Full Time' },
                { value: 'Internship', label: 'Internship' },
                { value: 'PartTime', label: 'Part Time' },
                { value: 'Contract', label: 'Contract' },
              ]}
            />
            <ThemedSelect
              label="Work Mode"
              includeEmptyOption={false}
              value={workMode}
              onValueChange={setWorkMode}
              options={[
                { value: 'OnSite', label: 'On-Site' },
                { value: 'Hybrid', label: 'Hybrid' },
                { value: 'Remote', label: 'Remote' },
              ]}
            />
            <FormInput label="Min Salary (INR)" type="number" value={salaryMin} onChange={(e) => setSalaryMin(e.target.value)} placeholder="400000" />
            <FormInput label="Max Salary (INR)" type="number" value={salaryMax} onChange={(e) => setSalaryMax(e.target.value)} placeholder="700000" />
            <FormInput label="Openings" type="number" value={openingsCount} onChange={(e) => setOpeningsCount(e.target.value)} />
            <FormInput label="Application Deadline" type="datetime-local" value={deadline} onChange={(e) => setDeadline(e.target.value)} />
          </div>

          <div>
            <label className="mb-1.5 block text-sm font-semibold text-navy-950">Job Description</label>
            <textarea
              rows={4}
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              placeholder="Describe responsibilities, tech stack, and selection process..."
              className="w-full rounded-xl border border-slate-200 bg-slate-50/75 p-3.5 text-sm text-slate-900 transition-all placeholder:text-slate-400 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20"
            />
          </div>
        </div>
      </Card>

      <Card title="Eligibility Criteria Configuration" subtitle="Configure mandatory vs. preferred screening rules">
        <div className="space-y-5">
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <div className="space-y-1.5">
              <FormInput label="Minimum CGPA" type="number" step="0.1" value={minCgpa} onChange={(e) => setMinCgpa(e.target.value)} />
              <label className="flex items-center gap-2 text-xs text-slate-600">
                <input type="checkbox" checked={isCgpaMandatory} onChange={(e) => setIsCgpaMandatory(e.target.checked)} />
                Mandatory
              </label>
            </div>
            <div className="space-y-1.5">
              <FormInput label="Max Active Arrears" type="number" value={maxArrears} onChange={(e) => setMaxArrears(e.target.value)} />
              <label className="flex items-center gap-2 text-xs text-slate-600">
                <input type="checkbox" checked={isArrearsMandatory} onChange={(e) => setIsArrearsMandatory(e.target.checked)} />
                Mandatory
              </label>
            </div>
            <div className="space-y-1.5">
              <FormInput label="Target Graduation Year" type="number" value={targetGradYear} onChange={(e) => setTargetGradYear(e.target.value)} />
              <label className="flex items-center gap-2 text-xs text-slate-600">
                <input type="checkbox" checked={isGradYearMandatory} onChange={(e) => setIsGradYearMandatory(e.target.checked)} />
                Mandatory
              </label>
            </div>
            <div className="space-y-1.5">
              <FormInput label="Min Experience (Months)" type="number" value={minExperience} onChange={(e) => setMinExperience(e.target.value)} />
              <label className="flex items-center gap-2 text-xs text-slate-600">
                <input type="checkbox" checked={isExpMandatory} onChange={(e) => setIsExpMandatory(e.target.checked)} />
                Mandatory
              </label>
            </div>
          </div>

          <div>
            <p className="mb-2 text-sm font-medium text-slate-700">Eligible Departments (leave unchecked for all)</p>
            <div className="flex flex-wrap gap-2">
              {lookups?.departments.map((d) => (
                <button
                  key={d.id}
                  type="button"
                  onClick={() => toggleDept(d.id)}
                  className={`rounded-lg border px-3 py-1.5 text-xs font-medium ${
                    selectedDeptIds.includes(d.id)
                      ? 'border-brand-600 bg-brand-50 text-brand-700'
                      : 'border-slate-300 bg-white text-slate-700'
                  }`}
                >
                  {d.name} ({d.code})
                </button>
              ))}
            </div>
          </div>

          <div>
            <p className="mb-2 text-sm font-medium text-slate-700">Required / Preferred Skills</p>
            <div className="grid grid-cols-1 gap-2 sm:grid-cols-2 lg:grid-cols-3">
              {lookups?.skills.map((sk) => {
                const state = skillSelections[sk.id];
                return (
                  <div key={sk.id} className="flex items-center justify-between rounded-lg border border-slate-200 px-3 py-2 text-xs">
                    <label className="flex items-center gap-2 font-medium text-slate-800">
                      <input type="checkbox" checked={Boolean(state?.selected)} onChange={() => toggleSkill(sk.id)} />
                      {sk.name}
                    </label>
                    {state?.selected && (
                      <button
                        type="button"
                        onClick={() => toggleSkillMandatory(sk.id)}
                        className={`rounded px-2 py-0.5 text-[11px] font-semibold ${
                          state.mandatory ? 'bg-rose-50 text-rose-700' : 'bg-amber-50 text-amber-700'
                        }`}
                      >
                        {state.mandatory ? 'Mandatory' : 'Preferred'}
                      </button>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          <label className="flex items-center gap-2 text-sm text-slate-700">
            <input type="checkbox" checked={enforceStrict} onChange={(e) => setEnforceStrict(e.target.checked)} />
            Block ineligible students from applying (strict backend enforcement)
          </label>

          <div className="flex justify-end gap-3 border-t border-slate-200 pt-4">
            <Button variant="secondary" isLoading={submitting} onClick={() => handleSubmit(true)}>
              Save as Draft
            </Button>
            <Button isLoading={submitting} onClick={() => handleSubmit(false)}>
              Publish Job
            </Button>
          </div>
        </div>
      </Card>
    </div>
  );
}
