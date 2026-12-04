import { useCallback, useEffect, useState } from 'react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { ThemedSelect } from '../../components/forms/ThemedSelect';
import { useToast } from '../../context/ToastContext';
import { insightsReader } from '../../services/insightsReader';
import type { SystemSettingItem } from '../../types/insights.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function SystemSettingsPage() {
  const { showToast } = useToast();
  const [settings, setSettings] = useState<SystemSettingItem[]>([]);
  const [draftValues, setDraftValues] = useState<Record<string, string>>({});
  const [loading, setLoading] = useState(true);
  const [savingKey, setSavingKey] = useState<string | null>(null);

  const loadSettings = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    insightsReader
      .getSystemSettings(signal)
      .then((res) => {
        setSettings(res);
        const map: Record<string, string> = {};
        res.forEach((s) => {
          map[s.settingKey] = s.settingValue;
        });
        setDraftValues(map);
      })
      .catch((err) => {
        if (!signal?.aborted) showToast(extractErrorMessage(err, 'Failed to load system settings.'), 'error');
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [showToast]);

  useEffect(() => {
    const controller = new AbortController();
    loadSettings(controller.signal);
    return () => controller.abort();
  }, [loadSettings]);

  const handleSave = async (settingKey: string) => {
    setSavingKey(settingKey);
    try {
      const updated = await insightsReader.updateSystemSetting(settingKey, draftValues[settingKey] ?? '');
      setSettings((prev) => prev.map((s) => (s.settingKey === updated.settingKey ? updated : s)));
      showToast(`Updated ${settingKey}.`, 'success');
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to save setting.'), 'error');
    } finally {
      setSavingKey(null);
    }
  };

  if (loading) return <LoadingSpinner label="Loading campus placement settings..." />;

  return (
    <Card title="System Settings" subtitle="Configure campus-wide placement rules and policies">
      <div className="space-y-4">
        {settings.map((s) => (
          <div key={s.id} className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-slate-200 p-4">
            <div className="max-w-xl space-y-1">
              <div className="flex items-center gap-2">
                <p className="font-semibold text-slate-900">{s.settingKey}</p>
                <StatusBadge label={s.valueType} variant="neutral" />
              </div>
              {s.description && <p className="text-sm text-slate-600">{s.description}</p>}
              <p className="text-xs text-slate-400">Updated {formatUtcToLocal(s.updatedAtUtc)}</p>
            </div>

            <div className="flex w-full flex-wrap items-center gap-2 sm:w-auto">
              {s.valueType === 'Boolean' ? (
                <ThemedSelect
                  includeEmptyOption={false}
                  value={draftValues[s.settingKey] ?? 'false'}
                  onValueChange={(val) =>
                    setDraftValues((prev) => ({ ...prev, [s.settingKey]: val }))
                  }
                  options={[
                    { value: 'true', label: 'Enabled (true)' },
                    { value: 'false', label: 'Disabled (false)' },
                  ]}
                  className="min-w-[165px] flex-1 sm:flex-none"
                />
              ) : (
                <input
                  type="text"
                  value={draftValues[s.settingKey] ?? ''}
                  onChange={(e) => setDraftValues((prev) => ({ ...prev, [s.settingKey]: e.target.value }))}
                  className="h-10 min-w-[165px] flex-1 rounded-xl border border-slate-200 bg-slate-50/75 px-3.5 text-sm text-slate-900 transition-all focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 sm:h-11 sm:flex-none"
                />
              )}
              <Button isLoading={savingKey === s.settingKey} onClick={() => handleSave(s.settingKey)}>
                Save
              </Button>
            </div>
          </div>
        ))}
      </div>
    </Card>
  );
}
