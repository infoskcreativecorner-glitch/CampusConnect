import { useCallback, useEffect, useMemo, useState } from 'react';
import { Plus, Sparkles, Trash2 } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { useToast } from '../../context/ToastContext';
import { studentReader } from '../../services/studentReader';
import type { StudentSkillsBundle } from '../../types/student.types';
import { extractErrorMessage } from '../../utils/errorHandler';

export function StudentSkillsPage() {
  const { showToast } = useToast();
  const [bundle, setBundle] = useState<StudentSkillsBundle | null>(null);
  const [selectedSkillId, setSelectedSkillId] = useState<number>(0);
  const [proficiency, setProficiency] = useState<'Beginner' | 'Intermediate' | 'Advanced'>('Intermediate');
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const loadSkills = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    studentReader
      .getSkills(signal)
      .then((res) => {
        setBundle(res);
        setError(null);
      })
      .catch((err) => {
        if (!signal?.aborted) setError(extractErrorMessage(err, 'Failed to load skills.'));
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    loadSkills(controller.signal);
    return () => controller.abort();
  }, [loadSkills]);

  const unaddedSkills = useMemo(() => {
    if (!bundle) return [];
    const ownedIds = new Set(bundle.mySkills.map((s) => s.skillId));
    return bundle.availableSkills.filter((s) => !ownedIds.has(s.id));
  }, [bundle]);

  const handleAddSkill = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedSkillId) return;
    setSubmitting(true);
    try {
      await studentReader.addSkill(selectedSkillId, proficiency);
      showToast('Skill added to your profile.', 'success');
      setSelectedSkillId(0);
      loadSkills();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to add skill.'), 'error');
    } finally {
      setSubmitting(false);
    }
  };

  const handleRemove = async (skillId: number) => {
    try {
      await studentReader.removeSkill(skillId);
      showToast('Skill removed.', 'info');
      loadSkills();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to remove skill.'), 'error');
    }
  };

  if (loading) return <LoadingSpinner label="Loading skills..." />;

  return (
    <div className="space-y-6">
      {error && (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-700">
          {error}
        </div>
      )}

      <Card title="Add Skill" subtitle="Select technical and soft skills from the campus catalog">
        <form onSubmit={handleAddSkill} className="flex flex-wrap items-end gap-3">
          <div className="min-w-[220px] flex-1">
            <ThemedSelect
              label="Skill"
              value={selectedSkillId || ''}
              onValueChange={(val) => setSelectedSkillId(Number(val))}
              placeholder="Select a skill..."
              options={unaddedSkills.map((sk) => ({
                value: sk.id,
                label: `${sk.name} (${sk.category})`,
              }))}
            />
          </div>
          <div className="w-full sm:w-44">
            <ThemedSelect
              label="Proficiency"
              includeEmptyOption={false}
              value={proficiency}
              onValueChange={(val) =>
                setProficiency(val as 'Beginner' | 'Intermediate' | 'Advanced')
              }
              options={[
                { value: 'Beginner', label: 'Beginner' },
                { value: 'Intermediate', label: 'Intermediate' },
                { value: 'Advanced', label: 'Advanced' },
              ]}
            />
          </div>
          <Button type="submit" isLoading={submitting} disabled={!selectedSkillId}>
            <Plus className="h-4 w-4" />
            Add Skill
          </Button>
        </form>
      </Card>

      <Card title="My Skills" subtitle="Used by Smart Eligibility Checker and job recommendations">
        {!bundle || bundle.mySkills.length === 0 ? (
          <EmptyState
            icon={Sparkles}
            title="No skills added yet"
            description="Add technical and soft skills above to improve job matches."
          />
        ) : (
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {bundle.mySkills.map((sk) => (
              <div key={sk.id} className="flex items-center justify-between rounded-lg border border-slate-200 p-3.5">
                <div>
                  <p className="font-medium text-slate-900">{sk.skillName}</p>
                  <div className="mt-1 flex items-center gap-2">
                    <StatusBadge label={sk.category} variant={sk.category === 'Technical' ? 'info' : 'neutral'} />
                    <span className="text-xs text-slate-500">{sk.proficiencyLevel}</span>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => handleRemove(sk.skillId)}
                  className="rounded-md p-1.5 text-slate-400 hover:bg-rose-50 hover:text-rose-600"
                  aria-label={`Remove ${sk.skillName}`}
                >
                  <Trash2 className="h-4 w-4" />
                </button>
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  );
}
