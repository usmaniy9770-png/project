import clsx from 'clsx';
import { Check } from 'lucide-react';
import { WORKFLOW_STAGES } from '../data/workflowStages';
import { DynamicIcon } from '../lib/icons';

export function MiniStageProgress({ currentStageIndex, status }: { currentStageIndex: number; status: string }) {
  const stage = WORKFLOW_STAGES[Math.min(currentStageIndex, WORKFLOW_STAGES.length - 1)];
  const pct = Math.round((currentStageIndex / WORKFLOW_STAGES.length) * 100);
  const tone = status === 'delayed' ? 'bg-amber-500' : status === 'blocked' ? 'bg-rose-500' : status === 'completed' ? 'bg-emerald-500' : 'bg-accent-500';
  return (
    <div className="min-w-[140px]">
      <div className="flex items-center justify-between text-xs mb-1">
        <span className="text-ink-200 font-medium truncate">{currentStageIndex >= WORKFLOW_STAGES.length ? 'Yakunlandi' : stage.shortLabel}</span>
        <span className="text-ink-500 kpi-value">{pct}%</span>
      </div>
      <div className="h-1.5 w-full rounded-full bg-ink-700/70 overflow-hidden">
        <div className={clsx('h-full rounded-full transition-all', tone)} style={{ width: `${pct}%` }} />
      </div>
    </div>
  );
}

export function StagePipeline({ currentStageIndex }: { currentStageIndex: number }) {
  return (
    <div className="flex flex-wrap gap-2">
      {WORKFLOW_STAGES.map((stage, i) => {
        const done = i < currentStageIndex;
        const active = i === currentStageIndex;
        return (
          <div
            key={stage.key}
            className={clsx(
              'flex items-center gap-1.5 rounded-full border px-3 py-1.5 text-[11px] font-medium transition-colors',
              done && 'bg-emerald-500/10 border-emerald-500/25 text-emerald-300',
              active && 'bg-accent-500/15 border-accent-500/40 text-accent-200 accent-ring',
              !done && !active && 'bg-ink-800/40 border-ink-700/50 text-ink-500',
            )}
          >
            {done ? <Check size={12} /> : <DynamicIcon name={stage.icon} size={12} />}
            {stage.shortLabel}
          </div>
        );
      })}
    </div>
  );
}
