import { useMemo } from 'react';
import { ShieldCheck, ListChecks, AlertOctagon, FileBarChart } from 'lucide-react';
import { BarChart, Bar, XAxis, YAxis, Tooltip, CartesianGrid, ResponsiveContainer } from 'recharts';
import { PageHeader } from '../../components/ui/PageHeader';
import { StatCard } from '../../components/ui/StatCard';
import { Card, CardHeader } from '../../components/ui/Card';
import { Badge, statusLabel, statusTone } from '../../components/ui/Badge';
import { Button } from '../../components/ui/Button';
import { CompleteStageAction } from '../../components/CompleteStageAction';
import { useFactoryStore, selectOrdersAtStage } from '../../store/factoryStore';

const DEFECT_REASONS = [
  { name: 'Gaz g‘ovakligi', count: 8 },
  { name: 'Cho‘kish nuqsoni', count: 5 },
  { name: 'Trещina', count: 3 },
  { name: 'O‘lcham xatosi', count: 6 },
  { name: 'Sirt nuqsoni', count: 4 },
];

export function QualityPage() {
  const orders = useFactoryStore((s) => s.orders);
  const active = useMemo(() => [...selectOrdersAtStage(orders, 'quality_control'), ...selectOrdersAtStage(orders, 'finished_goods')], [orders]);

  return (
    <div>
      <PageHeader title="Sifat nazorati" subtitle="Tekshirish, nuqsonlar tahlili va hisobotlar" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Tekshiriladigan detallar" value={String(active.length)} icon={<ListChecks size={16} />} />
        <StatCard label="Aniqlangan nuqsonlar" value="26" icon={<AlertOctagon size={16} />} tone="rose" />
        <StatCard label="O'rtacha brak" value="3.4%" icon={<ShieldCheck size={16} />} tone="amber" />
        <StatCard label="Tasdiqlangan partiyalar" value="142" icon={<ShieldCheck size={16} />} tone="emerald" />
      </div>

      <div className="grid grid-cols-1 xl:grid-cols-[1fr_360px] gap-6 mb-6">
        <Card>
          <CardHeader title="Tekshiriladigan detallar" subtitle="O'lchamlar va nuqsonlar bo'yicha nazorat" icon={<ShieldCheck size={17} />} />
          <div className="space-y-3">
            {active.map((o) => (
              <div key={o.id} className="grid sm:grid-cols-6 items-center gap-3 rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
                <div className="sm:col-span-2">
                  <p className="font-semibold text-ink-100">{o.partName}</p>
                  <p className="text-xs text-ink-500">{o.orderNumber} · {o.partCode}</p>
                </div>
                <FieldMini label="O'lchamlar" value="Me'yorida (±0.05mm)" />
                <FieldMini label="Nuqsonlar" value="Aniqlanmadi" />
                <FieldMini label="Brak sababi" value="—" />
                <div className="flex items-center justify-between gap-2">
                  <Badge tone={statusTone(o.status)}>{statusLabel(o.status)}</Badge>
                  <CompleteStageAction order={o} label="Tasdiqlash" />
                </div>
              </div>
            ))}
            {active.length === 0 && <p className="text-sm text-ink-500 text-center py-8">Hozircha tekshiriladigan detal yo'q</p>}
          </div>
        </Card>

        <Card>
          <CardHeader title="Brak sabablari" icon={<AlertOctagon size={17} />} />
          <ResponsiveContainer width="100%" height={240}>
            <BarChart data={DEFECT_REASONS} layout="vertical" margin={{ left: 10 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.06)" horizontal={false} />
              <XAxis type="number" stroke="#56637e" fontSize={11} tickLine={false} axisLine={false} />
              <YAxis type="category" dataKey="name" stroke="#8996b0" fontSize={11} tickLine={false} axisLine={false} width={110} />
              <Tooltip contentStyle={{ background: '#0d1220', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 12, fontSize: 12 }} />
              <Bar dataKey="count" fill="#f43f5e" radius={[0, 6, 6, 0]} />
            </BarChart>
          </ResponsiveContainer>
          <Button variant="secondary" className="w-full mt-4">
            <FileBarChart size={15} /> Sifat hisobotini yaratish
          </Button>
        </Card>
      </div>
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
