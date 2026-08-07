import clsx from 'clsx';
import type { ReactNode } from 'react';

type Tone = 'accent' | 'emerald' | 'amber' | 'rose' | 'ink' | 'cyan';

const toneClasses: Record<Tone, string> = {
  accent: 'bg-accent-500/10 text-accent-300 border-accent-500/25',
  emerald: 'bg-emerald-500/10 text-emerald-300 border-emerald-500/25',
  amber: 'bg-amber-500/10 text-amber-300 border-amber-500/25',
  rose: 'bg-rose-500/10 text-rose-300 border-rose-500/25',
  ink: 'bg-ink-700/50 text-ink-300 border-ink-600/60',
  cyan: 'bg-cyan-500/10 text-cyan-300 border-cyan-500/25',
};

export function Badge({ tone = 'ink', children, className }: { tone?: Tone; children: ReactNode; className?: string }) {
  return (
    <span className={clsx('inline-flex items-center gap-1 rounded-full border px-2.5 py-1 text-xs font-medium whitespace-nowrap', toneClasses[tone], className)}>
      {children}
    </span>
  );
}

export function statusTone(status: string): Tone {
  switch (status) {
    case 'on_track':
    case 'running':
    case 'completed':
      return 'emerald';
    case 'delayed':
      return 'amber';
    case 'blocked':
    case 'stopped':
      return 'rose';
    case 'maintenance':
      return 'accent';
    default:
      return 'ink';
  }
}

export function statusLabel(status: string): string {
  const map: Record<string, string> = {
    on_track: "Rejadagi",
    delayed: 'Kechikmoqda',
    completed: 'Yakunlandi',
    blocked: "To'xtatilgan",
    running: 'Ishlamoqda',
    idle: 'Bo‘sh',
    maintenance: "Ta'mirlashda",
    stopped: "To'xtatilgan",
  };
  return map[status] ?? status;
}
