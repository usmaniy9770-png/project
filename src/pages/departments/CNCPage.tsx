import { useMemo } from 'react';
import { Cog, ListChecks, Clock, DollarSign, FileCode2 } from 'lucide-react';
import { PageHeader } from '../../components/ui/PageHeader';
import { StatCard } from '../../components/ui/StatCard';
import { Card, CardHeader } from '../../components/ui/Card';
import { Badge, statusLabel, statusTone } from '../../components/ui/Badge';
import { ProgressBar } from '../../components/ui/ProgressBar';
import { CompleteStageAction } from '../../components/CompleteStageAction';
import { useFactoryStore, selectOrdersAtStage } from '../../store/factoryStore';
import { formatDuration, formatUsd } from '../../lib/format';
import { LATEST_ACTIVITY_AT } from '../../data/orders';

export function CNCPage() {
  const orders = useFactoryStore((s) => s.orders);
  const equipment = useFactoryStore((s) => s.equipment);
  const active = useMemo(() => selectOrdersAtStage(orders, 'cnc'), [orders]);
  const machines = equipment.filter((e) => e.department === 'cnc');

  const history = orders.flatMap((o) => o.history.filter((h) => h.stageKey === 'cnc'));
  const today = LATEST_ACTIVITY_AT.toDateString();
  const completedToday = history.filter((h) => new Date(h.finishedAt).toDateString() === today).length;
  const avgDuration = history.length ? Math.round(history.reduce((s, h) => s + h.durationMin, 0) / history.length) : 0;
  const totalCost = history.reduce((s, h) => s + h.cost, 0);

  return (
    <div>
      <PageHeader title="CNC bo'limi" subtitle="CNC ishlov operatsiyalari va mashina holati" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Navbatdagi detallar" value={String(active.length)} icon={<ListChecks size={16} />} />
        <StatCard label="Bugun bajarildi" value={String(completedToday)} icon={<Cog size={16} />} tone="emerald" />
        <StatCard label="O'rtacha vaqt" value={formatDuration(avgDuration)} icon={<Clock size={16} />} tone="amber" />
        <StatCard label="Jami xarajat" value={formatUsd(totalCost)} icon={<DollarSign size={16} />} tone="cyan" />
      </div>

      <Card className="mb-6">
        <CardHeader title="Mashina holati" icon={<Cog size={17} />} />
        <div className="grid sm:grid-cols-3 gap-3">
          {machines.map((m) => (
            <div key={m.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
              <div className="flex items-center justify-between mb-2">
                <p className="text-sm font-semibold text-ink-100">{m.name}</p>
                <Badge tone={statusTone(m.status)}>{statusLabel(m.status)}</Badge>
              </div>
              <p className="text-xs text-ink-500 mb-2">{m.type}</p>
              <ProgressBar value={m.utilization} tone={m.utilization > 85 ? 'amber' : 'accent'} />
            </div>
          ))}
        </div>
      </Card>

      <Card>
        <CardHeader title="Navbatdagi detallar" icon={<FileCode2 size={17} />} />
        <div className="space-y-3">
          {active.map((o, i) => (
            <div key={o.id} className="grid sm:grid-cols-6 items-center gap-3 rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
              <div className="sm:col-span-2">
                <p className="font-semibold text-ink-100">{o.partName}</p>
                <p className="text-xs text-ink-500">{o.orderNumber}</p>
              </div>
              <FieldMini label="CAM fayli" value={`${o.partCode}_OP${i + 1}.nc`} />
              <FieldMini label="Mashina" value={machines[i % machines.length]?.name ?? '—'} />
              <FieldMini label="Operator" value={o.history.at(-1)?.operator ?? '—'} />
              <div className="flex items-center justify-between gap-2">
                <Badge tone={statusTone(o.status)}>{statusLabel(o.status)}</Badge>
                <CompleteStageAction order={o} label="Yakunlash" />
              </div>
            </div>
          ))}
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
