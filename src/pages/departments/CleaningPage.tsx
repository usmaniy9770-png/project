import { useMemo } from 'react';
import { Sparkles, ListChecks, Clock, DollarSign } from 'lucide-react';
import { PageHeader } from '../../components/ui/PageHeader';
import { StatCard } from '../../components/ui/StatCard';
import { Card, CardHeader } from '../../components/ui/Card';
import { Badge, statusLabel, statusTone } from '../../components/ui/Badge';
import { CompleteStageAction } from '../../components/CompleteStageAction';
import { useFactoryStore, selectOrdersAtStage } from '../../store/factoryStore';
import { formatDuration, formatUsd, formatDateTime } from '../../lib/format';
import { LATEST_ACTIVITY_AT } from '../../data/orders';

export function CleaningPage() {
  const orders = useFactoryStore((s) => s.orders);
  const active = useMemo(() => [...selectOrdersAtStage(orders, 'shakeout'), ...selectOrdersAtStage(orders, 'cleaning')], [orders]);

  const history = orders.flatMap((o) => o.history.filter((h) => h.stageKey === 'shakeout' || h.stageKey === 'cleaning'));
  const today = LATEST_ACTIVITY_AT.toDateString();
  const completedToday = history.filter((h) => new Date(h.finishedAt).toDateString() === today).length;
  const avgDuration = history.length ? Math.round(history.reduce((s, h) => s + h.durationMin, 0) / history.length) : 0;
  const totalCost = history.reduce((s, h) => s + h.cost, 0);

  return (
    <div>
      <PageHeader title="Tozalash sexi" subtitle="Qolipdan ajratish va tozalash operatsiyalari" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Faol detallar" value={String(active.length)} icon={<ListChecks size={16} />} />
        <StatCard label="Bugun bajarildi" value={String(completedToday)} icon={<Sparkles size={16} />} tone="emerald" />
        <StatCard label="O'rtacha vaqt" value={formatDuration(avgDuration)} icon={<Clock size={16} />} tone="amber" />
        <StatCard label="Jami xarajat" value={formatUsd(totalCost)} icon={<DollarSign size={16} />} tone="cyan" />
      </div>

      <Card>
        <CardHeader title="Bugungi detallar ro'yxati" icon={<Sparkles size={17} />} />
        <div className="space-y-2">
          {active.map((o) => {
            const lastEntry = o.history.at(-1);
            return (
              <div key={o.id} className="grid sm:grid-cols-6 items-center gap-3 rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
                <div className="sm:col-span-2">
                  <p className="font-semibold text-ink-100">{o.partName}</p>
                  <p className="text-xs text-ink-500">{o.orderNumber}</p>
                </div>
                <FieldMini label="Operator" value={lastEntry?.operator ?? '—'} />
                <FieldMini label="Boshlanish" value={lastEntry ? formatDateTime(lastEntry.finishedAt) : '—'} />
                <FieldMini label="Tugash (rejalashtirilgan)" value={formatDateTime(new Date(Date.now() + 3600_000).toISOString())} />
                <div className="flex items-center justify-between gap-2">
                  <Badge tone={statusTone(o.status)}>{statusLabel(o.status)}</Badge>
                  <CompleteStageAction order={o} label="Yakunlash" />
                </div>
              </div>
            );
          })}
          {active.length === 0 && <p className="text-sm text-ink-500 text-center py-8">Hozircha vazifalar yo'q</p>}
        </div>
      </Card>
    </div>
  );
}

function FieldMini({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <p className="text-[10px] uppercase tracking-wide text-ink-500 mb-0.5">{label}</p>
      <p className="text-sm font-medium text-ink-100 truncate">{value}</p>
    </div>
  );
}
