import { useMemo } from 'react';
import { Droplets, ListChecks, Clock, DollarSign } from 'lucide-react';
import { PageHeader } from '../../components/ui/PageHeader';
import { StatCard } from '../../components/ui/StatCard';
import { Card, CardHeader } from '../../components/ui/Card';
import { Badge, statusLabel, statusTone } from '../../components/ui/Badge';
import { CompleteStageAction } from '../../components/CompleteStageAction';
import { useFactoryStore, selectOrdersAtStage } from '../../store/factoryStore';
import { formatDuration, formatUsd } from '../../lib/format';
import { LATEST_ACTIVITY_AT } from '../../data/orders';

export function CastingPage() {
  const orders = useFactoryStore((s) => s.orders);
  const active = useMemo(() => [...selectOrdersAtStage(orders, 'casting'), ...selectOrdersAtStage(orders, 'cooling')], [orders]);

  const history = orders.flatMap((o) => o.history.filter((h) => h.stageKey === 'casting' || h.stageKey === 'cooling'));
  const today = LATEST_ACTIVITY_AT.toDateString();
  const completedToday = history.filter((h) => new Date(h.finishedAt).toDateString() === today).length;
  const avgDuration = history.length ? Math.round(history.reduce((s, h) => s + h.durationMin, 0) / history.length) : 0;
  const totalCost = history.reduce((s, h) => s + h.cost, 0);

  return (
    <div>
      <PageHeader title="Quyish operatori" subtitle="Quyish va sovitish jarayonlari" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Faol quyishlar" value={String(active.length)} icon={<ListChecks size={16} />} />
        <StatCard label="Bugun bajarildi" value={String(completedToday)} icon={<Droplets size={16} />} tone="emerald" />
        <StatCard label="O'rtacha vaqt" value={formatDuration(avgDuration)} icon={<Clock size={16} />} tone="amber" />
        <StatCard label="Jami xarajat" value={formatUsd(totalCost)} icon={<DollarSign size={16} />} tone="cyan" />
      </div>

      <Card>
        <CardHeader title="Bugungi quyish jadvali" icon={<Droplets size={17} />} />
        <div className="overflow-x-auto -mx-5">
          <table className="w-full text-sm">
            <thead>
              <tr className="text-left text-[11px] uppercase tracking-wide text-ink-500 border-b border-white/[0.06]">
                <th className="font-medium px-5 py-3">Buyurtma</th>
                <th className="font-medium px-5 py-3">Quyish vaqti</th>
                <th className="font-medium px-5 py-3">Qolip raqami</th>
                <th className="font-medium px-5 py-3">Eritma raqami</th>
                <th className="font-medium px-5 py-3">Operator</th>
                <th className="font-medium px-5 py-3">Holat</th>
                <th className="font-medium px-5 py-3 text-right">Amal</th>
              </tr>
            </thead>
            <tbody>
              {active.map((o, i) => (
                <tr key={o.id} className="border-b border-white/[0.04]">
                  <td className="px-5 py-3.5">
                    <p className="font-semibold text-ink-100">{o.orderNumber}</p>
                    <p className="text-xs text-ink-500">{o.partName}</p>
                  </td>
                  <td className="px-5 py-3.5 text-ink-200">{new Date().toLocaleTimeString('uz-UZ', { hour: '2-digit', minute: '2-digit' })}</td>
                  <td className="px-5 py-3.5 text-ink-200 kpi-value">QM-{1000 + i * 7}</td>
                  <td className="px-5 py-3.5 text-ink-200 kpi-value">ER-{500 + i * 3}</td>
                  <td className="px-5 py-3.5 text-ink-200">{o.history.at(-1)?.operator ?? '—'}</td>
                  <td className="px-5 py-3.5">
                    <Badge tone={statusTone(o.status)}>{statusLabel(o.status)}</Badge>
                  </td>
                  <td className="px-5 py-3.5 text-right">
                    <CompleteStageAction order={o} label="Yakunlash" />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          {active.length === 0 && <p className="text-sm text-ink-500 text-center py-8">Hozircha vazifalar yo'q</p>}
        </div>
      </Card>
    </div>
  );
}
