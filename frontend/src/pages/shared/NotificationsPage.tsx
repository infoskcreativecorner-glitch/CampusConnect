import { useCallback, useEffect, useState } from 'react';
import { Bell, CheckCheck } from 'lucide-react';
import { Button } from '../../components/common/Button';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { LoadingSpinner } from '../../components/common/LoadingSpinner';
import { StatusBadge } from '../../components/common/StatusBadge';
import { PaginationBar } from '../../components/tables/PaginationBar';
import { useToast } from '../../context/ToastContext';
import { insightsReader } from '../../services/insightsReader';
import type { NotificationPage } from '../../types/insights.types';
import { extractErrorMessage } from '../../utils/errorHandler';
import { formatUtcToLocal } from '../../utils/formatDate';

export function NotificationsPage() {
  const { showToast } = useToast();
  const [pageNumber, setPageNumber] = useState(1);
  const [data, setData] = useState<NotificationPage | null>(null);
  const [loading, setLoading] = useState(true);

  const loadNotifications = useCallback((signal?: AbortSignal) => {
    setLoading(true);
    insightsReader
      .getMyNotifications({ pageNumber, pageSize: 15 }, signal)
      .then((res) => setData(res))
      .catch((err) => {
        if (!signal?.aborted) showToast(extractErrorMessage(err, 'Failed to load notifications.'), 'error');
      })
      .finally(() => {
        if (!signal?.aborted) setLoading(false);
      });
  }, [pageNumber, showToast]);

  useEffect(() => {
    const controller = new AbortController();
    loadNotifications(controller.signal);
    return () => controller.abort();
  }, [loadNotifications]);

  const handleMarkRead = async (id: number) => {
    try {
      await insightsReader.markNotificationRead(id);
      loadNotifications();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to update notification.'), 'error');
    }
  };

  const handleMarkAllRead = async () => {
    try {
      await insightsReader.markAllNotificationsRead();
      showToast('All notifications marked as read.', 'success');
      loadNotifications();
    } catch (err) {
      showToast(extractErrorMessage(err, 'Failed to mark all as read.'), 'error');
    }
  };

  return (
    <Card
      title="Notifications"
      subtitle={data ? `${data.unreadCount} unread alert(s)` : 'Your placement alerts and updates'}
      action={
        data && data.unreadCount > 0 ? (
          <Button variant="secondary" onClick={handleMarkAllRead}>
            <CheckCheck className="h-4 w-4" />
            Mark All Read
          </Button>
        ) : undefined
      }
    >
      {loading ? (
        <LoadingSpinner label="Loading notifications..." />
      ) : !data || data.page.items.length === 0 ? (
        <EmptyState
          icon={Bell}
          title="No notifications yet"
          description="Application updates, interview schedules, and approval alerts will appear here."
        />
      ) : (
        <>
          <div className="space-y-3">
            {data.page.items.map((n) => (
              <div
                key={n.id}
                className={`flex flex-wrap items-start justify-between gap-3 rounded-xl border p-4 ${
                  n.isRead ? 'border-slate-200 bg-white' : 'border-brand-200 bg-brand-50/40'
                }`}
              >
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <p className="font-semibold text-slate-900">{n.title}</p>
                    <StatusBadge label={n.type} variant={n.isRead ? 'neutral' : 'info'} />
                  </div>
                  <p className="text-sm text-slate-600">{n.message}</p>
                  <p className="text-xs text-slate-400">{formatUtcToLocal(n.createdAtUtc)}</p>
                </div>
                {!n.isRead && (
                  <Button variant="secondary" onClick={() => handleMarkRead(n.id)}>
                    Mark Read
                  </Button>
                )}
              </div>
            ))}
          </div>
          <PaginationBar
            pageNumber={data.page.pageNumber}
            totalPages={data.page.totalPages}
            totalCount={data.page.totalCount}
            onPageChange={setPageNumber}
          />
        </>
      )}
    </Card>
  );
}
