import { useMemo, useState } from 'react';
import { Flame, ListChecks, Clock, DollarSign, Thermometer, Play, CheckCircle2 } from 'lucide-react';
import { PageHeader } from '../../components/ui/PageHeader';
import { StatCard } from '../../components/ui/StatCard';
import { Card, CardHeader } from '../../components/ui/Card';
import { Badge } from '../../components/ui/Badge';
import { Button } from '../../components/ui/Button';
import { useFactoryStore, selectOrdersAtStage } from '../../store/factoryStore';
import { useAuthStore } from '../../store/authStore';
import { getRecipe } from '../../data/recipes';
import { LATEST_ACTIVITY_AT } from '../../data/orders';
import { formatDuration, formatUsd } from '../../lib/format';

export function MeltingPage() {
  const orders = useFactoryStore((s) => s.orders);
  const equipment = useFactoryStore((s) => s.equipment);
  const completeStage = useFactoryStore((s) => s.completeStage);
  const { currentUser } = useAuthStore();
  const active = useMemo(() => selectOrdersAtStage(orders, 'melting'), [orders]);
  const furnaces = equipment.filter((e) => e.department === 'melting');
  const [started, setStarted] = useState<Record<string, boolean>>({});

  const history = orders.flatMap((o) => o.history.filter((h) => h.stageKey === 'melting'));
  const today = LATEST_ACTIVITY_AT.toDateString();
  const completedToday = history.filter((h) => new Date(h.finishedAt).toDateString() === today).length;
  const avgDuration = history.length ? Math.round(history.reduce((s, h) => s + h.durationMin, 0) / history.length) : 0;
  const totalCost = history.reduce((s, h) => s + h.cost, 0);

  return (
    <div>
      <PageHeader title="Eritish sexi" subtitle="Metall eritish jarayonini nazorat qilish" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Faol partiyalar" value={String(active.length)} icon={<ListChecks size={16} />} />
        <StatCard label="Bugun bajarildi" value={String(completedToday)} icon={<Flame size={16} />} tone="emerald" />
        <StatCard label="O'rtacha vaqt" value={formatDuration(avgDuration)} icon={<Clock size={16} />} tone="amber" />
        <StatCard label="Jami xarajat" value={formatUsd(totalCost)} icon={<DollarSign size={16} />} tone="cyan" />
      </div>

      <Card className="mb-6">
        <CardHeader title="Pechlar holati" icon={<Thermometer size={17} />} />
        <div className="grid sm:grid-cols-3 gap-3">
          {furnaces.map((f) => (
            <div key={f.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
              <div className="flex items-center justify-between mb-2">
                <p className="text-sm font-semibold text-ink-100">{f.name}</p>
                <Badge tone={f.status === 'running' ? 'rose' : 'ink'}>{f.status === 'running' ? 'Ishlamoqda' : 'Bo‘sh'}</Badge>
              </div>
              <p className="text-2xl font-bold kpi-value text-amber-400">{f.tempC ?? '—'}°C</p>
              {f.currentOrderNumber && <p className="text-xs text-ink-500 mt-1">Buyurtma: {f.currentOrderNumber}</p>}
            </div>
          ))}
        </div>
      </Card>

      <Card>
        <CardHeader title="Bugungi vazifalar" icon={<Flame size={17} />} />
        <div className="space-y-3">
          {active.map((o, i) => {
            const recipe = getRecipe(o.recipeId);
            const furnace = furnaces[i % furnaces.length];
            const isStarted = started[o.id];
            return (
              <div key={o.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
                <div className="grid sm:grid-cols-6 gap-3 items-center">
                  <div className="sm:col-span-2">
                    <p className="font-semibold text-ink-100">{o.orderNumber}</p>
                    <p className="text-xs text-ink-500">{o.partName}</p>
                  </div>
                  <FieldMini label="Pech raqami" value={furnace?.name ?? '—'} />
                  <FieldMini label="Harorat" value={`${furnace?.tempC ?? 1450}°C`} />
                  <FieldMini label="Metall miqdori" value={`${(recipe!.metal.qtyKg * o.quantity).toLocaleString()} kg`} />
                  <FieldMini label="Operator" value={currentUser?.fullName ?? '—'} />
                </div>
                <div className="flex justify-end gap-2 mt-3">
                  <Button
                    size="sm"
                    variant={isStarted ? 'secondary' : 'primary'}
                    disabled={isStarted}
                    onClick={() => setStarted((s) => ({ ...s, [o.id]: true }))}
                  >
                    <Play size={13} /> Boshlash
                  </Button>
                  <Button
                    size="sm"
                    variant="secondary"
                    disabled={!isStarted}
                    onClick={() => completeStage(o.id, currentUser?.fullName ?? 'Operator')}
                  >
                    <CheckCircle2 size={13} /> Tugatish
                  </Button>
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
