import { useEffect, useState } from 'react';
import { Factory, AlertTriangle, Cog, Gauge, Thermometer } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card, CardHeader } from '../components/ui/Card';
import { Badge, statusLabel, statusTone } from '../components/ui/Badge';
import { StagePipeline } from '../components/WorkflowPipeline';
import { ProgressBar } from '../components/ui/ProgressBar';
import { useFactoryStore, selectActiveOrders, selectDelayedOrders } from '../store/factoryStore';
import { WORKFLOW_STAGES } from '../data/workflowStages';
import { LATEST_ACTIVITY_AT } from '../data/orders';
import { formatUsd } from '../lib/format';

export function LiveFactoryDashboard() {
  const orders = useFactoryStore((s) => s.orders);
  const equipment = useFactoryStore((s) => s.equipment);
  const [now, setNow] = useState(new Date());

  useEffect(() => {
    const t = setInterval(() => setNow(new Date()), 1000);
    return () => clearInterval(t);
  }, []);

  const active = selectActiveOrders(orders);
  const delayed = selectDelayedOrders(orders);
  const dayMs = 24 * 60 * 60 * 1000;
  const totalCostToday = orders.reduce(
    (s, o) => s + o.history.filter((h) => LATEST_ACTIVITY_AT.getTime() - new Date(h.finishedAt).getTime() < dayMs).reduce((a, h) => a + h.cost, 0),
    0,
  );

  return (
    <div>
      <PageHeader
        title="Live Factory Dashboard"
        subtitle="Katta ekran uchun — real vaqt ishlab chiqarish holati"
        action={
          <div className="text-right">
            <p className="text-3xl font-bold kpi-value text-ink-50">{now.toLocaleTimeString('uz-UZ')}</p>
            <p className="text-xs text-ink-500">{now.toLocaleDateString('uz-UZ', { weekday: 'long', day: '2-digit', month: 'long', year: 'numeric' })}</p>
          </div>
        }
      />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <LiveStat label="Faol buyurtmalar" value={active.length} icon={<Factory size={18} />} tone="accent" />
        <LiveStat label="Kechikmoqda" value={delayed.length} icon={<AlertTriangle size={18} />} tone="amber" />
        <LiveStat label="Ishlayotgan uskunalar" value={equipment.filter((e) => e.status === 'running').length} icon={<Cog size={18} />} tone="emerald" />
        <LiveStat label="So'nggi 24 soat xarajati" value={formatUsd(totalCostToday)} icon={<Gauge size={18} />} tone="cyan" isText />
      </div>

      <Card className="mb-6">
        <CardHeader title="Ishlab chiqarish quvur liniyasi (Production Pipeline)" subtitle="21 bosqichli avtomatlashtirilgan jarayon" icon={<Factory size={17} />} />
        <div className="space-y-5 max-h-[440px] overflow-y-auto pr-1">
          {active.map((o) => (
            <div key={o.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
              <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
                <div className="flex items-center gap-3">
                  <span className="font-semibold text-ink-100">{o.orderNumber}</span>
                  <span className="text-ink-500 text-sm">{o.partName} · {o.customer}</span>
                </div>
                <Badge tone={statusTone(o.status)}>{statusLabel(o.status)}</Badge>
              </div>
              <StagePipeline currentStageIndex={o.currentStageIndex} />
            </div>
          ))}
        </div>
      </Card>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Card>
          <CardHeader title="Uskunalar holati" subtitle="Real vaqt monitoring" icon={<Cog size={17} />} />
          <div className="grid sm:grid-cols-2 gap-3 max-h-[420px] overflow-y-auto pr-1">
            {equipment.map((eq) => (
              <div key={eq.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
                <div className="flex items-start justify-between mb-2">
                  <div>
                    <p className="text-sm font-semibold text-ink-100">{eq.name}</p>
                    <p className="text-xs text-ink-500">{eq.type}</p>
                  </div>
                  <Badge tone={statusTone(eq.status)}>{statusLabel(eq.status)}</Badge>
                </div>
                {eq.status === 'running' && (
                  <>
                    <div className="flex items-center justify-between text-xs text-ink-400 mb-1">
                      <span>Yuklama</span>
                      <span className="kpi-value text-ink-200">{eq.utilization}%</span>
                    </div>
                    <ProgressBar value={eq.utilization} tone={eq.utilization > 85 ? 'amber' : 'accent'} />
                  </>
                )}
                {eq.tempC && (
                  <div className="flex items-center gap-1.5 mt-2 text-xs text-amber-400">
                    <Thermometer size={12} /> {eq.tempC}°C
                  </div>
                )}
                {eq.currentOrderNumber && <p className="text-[11px] text-ink-500 mt-2">Buyurtma: {eq.currentOrderNumber}</p>}
              </div>
            ))}
          </div>
        </Card>

        <Card>
          <CardHeader title="Kechikish nuqtalari" subtitle="Diqqat talab qiladigan bosqichlar" icon={<AlertTriangle size={17} />} />
          <div className="space-y-3">
            {delayed.map((o) => (
              <div key={o.id} className="rounded-xl border border-amber-500/20 bg-amber-500/[0.05] p-4">
                <div className="flex items-center justify-between mb-1">
                  <p className="text-sm font-semibold text-ink-100">{o.orderNumber}</p>
                  <Badge tone="amber">{WORKFLOW_STAGES[o.currentStageIndex]?.label}</Badge>
                </div>
                <p className="text-xs text-ink-400">{o.customer} · {o.partName}</p>
              </div>
            ))}
            {delayed.length === 0 && <p className="text-sm text-ink-500 text-center py-8">Hozircha kechikish yo'q</p>}
          </div>
        </Card>
      </div>
    </div>
  );
}

function LiveStat({ label, value, icon, tone, isText }: { label: string; value: number | string; icon: React.ReactNode; tone: 'accent' | 'amber' | 'emerald' | 'cyan'; isText?: boolean }) {
  const toneClasses: Record<string, string> = {
    accent: 'bg-accent-500/10 text-accent-400 border-accent-500/20',
    amber: 'bg-amber-500/10 text-amber-400 border-amber-500/20',
    emerald: 'bg-emerald-500/10 text-emerald-400 border-emerald-500/20',
    cyan: 'bg-cyan-500/10 text-cyan-400 border-cyan-500/20',
  };
  return (
    <div className="glass-card rounded-2xl p-5 flex items-center gap-4">
      <div className={`flex h-11 w-11 items-center justify-center rounded-xl border ${toneClasses[tone]}`}>{icon}</div>
      <div>
        <p className="text-[11px] uppercase tracking-wide text-ink-400">{label}</p>
        <p className={`font-bold text-ink-50 kpi-value ${isText ? 'text-xl' : 'text-2xl'}`}>{value}</p>
      </div>
    </div>
  );
}
