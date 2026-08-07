import { useState } from 'react';
import { FlaskConical, Clock, DollarSign, Users, Layers } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card, CardHeader } from '../components/ui/Card';
import { RECIPES } from '../data/recipes';
import { formatUsd } from '../lib/format';
import clsx from 'clsx';

const FIELD_ROWS: { key: keyof typeof RECIPES[number]; label: string; render: (v: any) => string }[] = [
  { key: 'sand', label: 'Qum', render: (v) => `${v.type} — ${v.qtyKg} kg` },
  { key: 'resin', label: 'Smola', render: (v) => `${v.type} — ${v.qtyKg} kg` },
  { key: 'catalyst', label: 'Katalizator', render: (v) => `${v.type} — ${v.qtyKg} kg` },
  { key: 'acid', label: 'Kislota', render: (v) => `${v.type} — ${v.qtyL} L` },
  { key: 'paint', label: "Bo'yoq", render: (v) => `${v.type} — ${v.qtyL} L` },
  { key: 'glue', label: 'Yelim', render: (v) => `${v.type} — ${v.qtyKg} kg` },
  { key: 'metal', label: 'Metall', render: (v) => `${v.alloy} — ${v.qtyKg} kg` },
  { key: 'core', label: 'Yadro', render: (v) => (v.qty > 0 ? `${v.type} — ${v.qty} dona` : "Yadrosiz") },
];

export function RecipesPage() {
  const [selectedId, setSelectedId] = useState(RECIPES[0].id);
  const recipe = RECIPES.find((r) => r.id === selectedId)!;

  return (
    <div>
      <PageHeader title="Retseptlar" subtitle="Har bir detal uchun material tarkibi va texnologik parametrlar" />

      <div className="grid grid-cols-1 lg:grid-cols-[280px_1fr] gap-6">
        <Card padded={false} className="p-2 h-fit">
          <div className="space-y-1 p-2">
            {RECIPES.map((r) => (
              <button
                key={r.id}
                onClick={() => setSelectedId(r.id)}
                className={clsx(
                  'w-full text-left rounded-xl px-3.5 py-3 transition-colors border',
                  r.id === selectedId ? 'bg-accent-500/15 border-accent-500/30 text-accent-100' : 'border-transparent hover:bg-white/[0.03] text-ink-300',
                )}
              >
                <p className="text-sm font-semibold">{r.partName}</p>
                <p className="text-xs text-ink-500 mt-0.5">{r.partCode}</p>
              </button>
            ))}
          </div>
        </Card>

        <div className="space-y-6">
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <MiniStat icon={<Clock size={16} />} label="Taxminiy vaqt" value={`${recipe.estTimeHours} soat`} />
            <MiniStat icon={<DollarSign size={16} />} label="Taxminiy xarajat" value={formatUsd(recipe.estCostUsd)} />
            <MiniStat icon={<Users size={16} />} label="Operatorlar soni" value={`${recipe.operatorsRequired} kishi`} />
            <MiniStat icon={<Layers size={16} />} label="Brak nishoni" value={`${recipe.scrapRateTarget}%`} />
          </div>

          <Card>
            <CardHeader title={`${recipe.partName} — Material tarkibi`} subtitle={recipe.partCode} icon={<FlaskConical size={17} />} />
            <div className="grid sm:grid-cols-2 gap-3">
              {FIELD_ROWS.map((f) => (
                <div key={f.label} className="flex items-center justify-between rounded-xl border border-white/[0.05] bg-white/[0.02] px-4 py-3">
                  <span className="text-xs text-ink-400">{f.label}</span>
                  <span className="text-sm font-medium text-ink-100 text-right">{f.render((recipe as any)[f.key])}</span>
                </div>
              ))}
            </div>
          </Card>

          <Card>
            <CardHeader title="Material sarfi (partiya uchun, 1 dona)" icon={<Layers size={17} />} />
            <div className="grid sm:grid-cols-3 gap-3 text-sm">
              <SarfBar label="Qum" value={recipe.sand.qtyKg} max={450} unit="kg" />
              <SarfBar label="Metall" value={recipe.metal.qtyKg} max={200} unit="kg" />
              <SarfBar label="Smola" value={recipe.resin.qtyKg} max={12} unit="kg" />
            </div>
          </Card>
        </div>
      </div>
    </div>
  );
}

function MiniStat({ icon, label, value }: { icon: React.ReactNode; label: string; value: string }) {
  return (
    <div className="glass-card rounded-2xl p-4 flex items-center gap-3">
      <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-accent-500/10 text-accent-400 border border-accent-500/20">{icon}</div>
      <div className="min-w-0">
        <p className="text-[11px] text-ink-400 uppercase tracking-wide truncate">{label}</p>
        <p className="text-sm font-bold text-ink-50 kpi-value">{value}</p>
      </div>
    </div>
  );
}

function SarfBar({ label, value, max, unit }: { label: string; value: number; max: number; unit: string }) {
  const pct = Math.min(100, (value / max) * 100);
  return (
    <div>
      <div className="flex items-center justify-between mb-1.5">
        <span className="text-ink-300">{label}</span>
        <span className="text-ink-100 font-medium kpi-value">
          {value} {unit}
        </span>
      </div>
      <div className="h-2 rounded-full bg-ink-700/70 overflow-hidden">
        <div className="h-full rounded-full bg-gradient-to-r from-accent-500 to-cyan-400" style={{ width: `${pct}%` }} />
      </div>
    </div>
  );
}
