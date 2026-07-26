import { useMemo } from 'react';
import { Box, ListChecks, Clock, DollarSign, Beaker } from 'lucide-react';
import { PageHeader } from '../../components/ui/PageHeader';
import { StatCard } from '../../components/ui/StatCard';
import { Card, CardHeader } from '../../components/ui/Card';
import { Badge, statusLabel, statusTone } from '../../components/ui/Badge';
import { CompleteStageAction } from '../../components/CompleteStageAction';
import { useFactoryStore, selectOrdersAtStage } from '../../store/factoryStore';
import { getRecipe } from '../../data/recipes';
import { LATEST_ACTIVITY_AT } from '../../data/orders';
import { formatDuration, formatUsd } from '../../lib/format';

export function MoldingPage() {
  const orders = useFactoryStore((s) => s.orders);
  const active = useMemo(() => selectOrdersAtStage(orders, 'molding'), [orders]);

  const history = orders.flatMap((o) => o.history.filter((h) => h.stageKey === 'molding'));
  const today = LATEST_ACTIVITY_AT.toDateString();
  const completedToday = history.filter((h) => new Date(h.finishedAt).toDateString() === today).length;
  const avgDuration = history.length ? Math.round(history.reduce((s, h) => s + h.durationMin, 0) / history.length) : 0;
  const totalCost = history.reduce((s, h) => s + h.cost, 0);

  return (
    <div>
      <PageHeader title="Qoliplash bo'limi" subtitle="Qolip tayyorlash operatsiyalari va retsept nazorati" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Bugungi vazifalar" value={String(active.length)} icon={<ListChecks size={16} />} />
        <StatCard label="Bugun bajarildi" value={String(completedToday)} icon={<Box size={16} />} tone="emerald" />
        <StatCard label="O'rtacha vaqt" value={formatDuration(avgDuration)} icon={<Clock size={16} />} tone="amber" />
        <StatCard label="Jami xarajat" value={formatUsd(totalCost)} icon={<DollarSign size={16} />} tone="cyan" />
      </div>

      <Card>
        <CardHeader title="Bugungi vazifalar" subtitle="Har bir buyurtma uchun retsept parametrlari" icon={<Box size={17} />} />
        <div className="space-y-4">
          {active.map((o) => {
            const recipe = getRecipe(o.recipeId);
            if (!recipe) return null;
            return (
              <div key={o.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-5">
                <div className="flex flex-wrap items-center justify-between gap-3 mb-4">
                  <div>
                    <p className="font-semibold text-ink-100">{o.orderNumber} — {o.partName}</p>
                    <p className="text-xs text-ink-500">{o.customer} · {o.quantity} dona</p>
                  </div>
                  <div className="flex items-center gap-3">
                    <Badge tone={statusTone(o.status)}>{statusLabel(o.status)}</Badge>
                    <CompleteStageAction order={o} label="Operatsiyani yakunlash" />
                  </div>
                </div>

                <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
                  <Field label="Recipe" value={recipe.partCode} icon={<Beaker size={13} />} />
                  <Field label="Qum" value={`${recipe.sand.qtyKg * o.quantity} kg`} />
                  <Field label="Smola" value={`${(recipe.resin.qtyKg * o.quantity).toFixed(1)} kg`} />
                  <Field label="Katalizator" value={`${(recipe.catalyst.qtyKg * o.quantity).toFixed(1)} kg`} />
                  <Field label="Asit" value={`${(recipe.acid.qtyL * o.quantity).toFixed(1)} L`} />
                  <Field label="Yadro" value={recipe.core.qty > 0 ? `${recipe.core.qty} dona (${recipe.core.type})` : "Yadrosiz"} />
                  <Field label="Operatorlar" value={`${recipe.operatorsRequired} kishi`} />
                  <Field label="Ish holati" value={statusLabel(o.status)} />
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

function Field({ label, value, icon }: { label: string; value: string; icon?: React.ReactNode }) {
  return (
    <div className="rounded-lg border border-white/[0.05] bg-white/[0.02] px-3 py-2.5">
      <p className="text-[10px] uppercase tracking-wide text-ink-500 flex items-center gap-1 mb-1">
        {icon} {label}
      </p>
      <p className="text-sm font-medium text-ink-100 truncate">{value}</p>
    </div>
  );
}
