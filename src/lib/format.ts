export function formatUsd(n: number): string {
  return `$${n.toLocaleString('en-US')}`;
}

export function formatNumber(n: number): string {
  return n.toLocaleString('en-US');
}

export function formatDate(iso: string): string {
  const d = new Date(iso);
  return d.toLocaleDateString('uz-UZ', { day: '2-digit', month: '2-digit', year: 'numeric' });
}

export function formatDateTime(iso: string): string {
  const d = new Date(iso);
  return d.toLocaleString('uz-UZ', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' });
}

export function formatDuration(min: number): string {
  const h = Math.floor(min / 60);
  const m = min % 60;
  if (h === 0) return `${m} daq`;
  return `${h} soat ${m} daq`;
}

export function daysUntil(iso: string, from: Date = new Date()): number {
  const target = new Date(iso).getTime();
  return Math.ceil((target - from.getTime()) / (1000 * 60 * 60 * 24));
}
