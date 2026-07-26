import type { ReactNode } from 'react';
import clsx from 'clsx';
import { TrendingUp, TrendingDown } from 'lucide-react';

interface StatCardProps {
  label: string;
  value: string;
  icon: ReactNode;
  trend?: { value: string; direction: 'up' | 'down'; positive?: boolean };
  tone?: 'accent' | 'emerald' | 'amber' | 'rose' | 'cyan';
  hint?: string;
}

const toneClasses: Record<string, string> = {
  accent: 'bg-accent-500/10 text-accent-400 border-accent-500/20',
  emerald: 'bg-emerald-500/10 text-emerald-400 border-emerald-500/20',
  amber: 'bg-amber-500/10 text-amber-400 border-amber-500/20',
  rose: 'bg-rose-500/10 text-rose-400 border-rose-500/20',
  cyan: 'bg-cyan-500/10 text-cyan-400 border-cyan-500/20',
};

export function StatCard({ label, value, icon, trend, tone = 'accent', hint }: StatCardProps) {
  return (
    <div className="glass-card rounded-2xl p-5 flex flex-col gap-3 min-w-0">
      <div className="flex items-center justify-between">
        <span className="text-xs font-medium text-ink-300 uppercase tracking-wide">{label}</span>
        <div className={clsx('flex h-8 w-8 items-center justify-center rounded-lg border', toneClasses[tone])}>
          {icon}
        </div>
      </div>
      <div className="kpi-value text-2xl font-bold text-ink-50 truncate">{value}</div>
      {trend && (
        <div
          className={clsx(
            'flex items-center gap-1 text-xs font-medium',
            trend.positive === false ? 'text-rose-400' : trend.positive === true ? 'text-emerald-400' : 'text-ink-400',
          )}
        >
          {trend.direction === 'up' ? <TrendingUp size={14} /> : <TrendingDown size={14} />}
          <span>{trend.value}</span>
        </div>
      )}
      {hint && <span className="text-xs text-ink-400">{hint}</span>}
    </div>
  );
}
