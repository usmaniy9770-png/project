import clsx from 'clsx';

export function ProgressBar({ value, tone = 'accent', className }: { value: number; tone?: 'accent' | 'emerald' | 'amber' | 'rose'; className?: string }) {
  const toneClasses: Record<string, string> = {
    accent: 'bg-accent-500',
    emerald: 'bg-emerald-500',
    amber: 'bg-amber-500',
    rose: 'bg-rose-500',
  };
  return (
    <div className={clsx('h-1.5 w-full rounded-full bg-ink-700/70 overflow-hidden', className)}>
      <div
        className={clsx('h-full rounded-full transition-all duration-700', toneClasses[tone])}
        style={{ width: `${Math.min(100, Math.max(0, value))}%` }}
      />
    </div>
  );
}
