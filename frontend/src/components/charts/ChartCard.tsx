import type { ReactNode } from 'react';
import { Card } from '../common/Card';

interface ChartCardProps {
  title: string;
  subtitle?: string;
  children: ReactNode;
}

export function ChartCard({ title, subtitle, children }: ChartCardProps) {
  return (
    <Card title={title} subtitle={subtitle}>
      <div className="h-72 w-full">{children}</div>
    </Card>
  );
}
