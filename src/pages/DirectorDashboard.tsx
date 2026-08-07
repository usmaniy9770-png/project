import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import {
  Factory, Package, PercentCircle, DollarSign, Warehouse, Cog, AlertTriangle, MonitorPlay, Sparkles, ArrowRight,
} from 'lucide-react';
import { AreaChart, Area, XAxis, YAxis, Tooltip, CartesianGrid, ResponsiveContainer, PieChart, Pie, Cell, Legend } from 'recharts';
import { PageHeader } from '../components/ui/PageHeader';
import { StatCard } from '../components/ui/StatCard';
import { Card, CardHeader } from '../components/ui/Card';
import { Button } from '../components/ui/Button';
import { Badge } from '../components/ui/Badge';
import { OrdersTable } from '../components/OrdersTable';
import { DynamicIcon } from '../lib/icons';
import { useFactoryStore, selectDelayedOrders, selectActiveOrders } from '../store/factoryStore';
import { DEPARTMENT_CONFIGS } from '../config/departments';
import { ROLE_MAP } from '../config/roles';
import { stageIndex } from '../data/workflowStages';
import { WEEKLY_TREND } from '../data/trends';
import { AI_RECOMMENDATIONS } from '../data/aiRecommendations';
import { formatUsd } from '../lib/format';
import { OPERATOR_POOL } from '../data/operators';

const PRODUCTION_ROLES = ['pattern_shop', 'sand_printing', 'molding', 'melting', 'casting', 'cleaning', 'heat_treatment', 'cnc', 'milling', 'quality', 'laboratory', 'cmm', 'warehouse'] as const;

export function DirectorDashboard({ variant = 'director' }: { variant?: 'director' | 'production_head' }) {
  const orders = useFactoryStore((s) => s.orders);
  const equipment = useFactoryStore((s) => s.equipment);

  const activeOrders = selectActiveOrders(orders);
  const delayedOrders = selectDelayedOrders(orders);
  const completedOrders = orders.filter((o) => o.status === 'completed');
  const totalCost = orders.reduce((s, o) => s + o.totalCost, 0);
  const runningEquipment = equipment.filter((e) => e.status === 'running').length;
  const totalOperators = Object.values(OPERATOR_POOL).reduce((s, arr) => s + (arr?.length ?? 0), 0);
  const avgScrap = 3.4;
  const warehouseHealth = 78;

  const statusDistribution = useMemo(
    () => [
      { name: 'Rejadagi', value: activeOrders.filter((o) => o.status === 'on_track').length, color: '#2f7ef0' },
      { name: 'Kechikmoqda', value: delayedOrders.length, color: '#f59e0b' },
      { name: 'Yakunlangan', value: completedOrders.length, color: '#22c55e' },
    ],
    [activeOrders, delayedOrders, completedOrders],
  );

  const departmentTiles = PRODUCTION_ROLES.map((role) => {
    const config = DEPARTMENT_CONFIGS[role];
    const idxSet = new Set(config.stageKeys.map((k) => stageIndex(k)));
    const count = orders.filter((o) => idxSet.has(o.currentStageIndex) && o.status !== 'completed').length;
    return { role, config, count };
  });

  return (
    <div>
      <PageHeader
        title={variant === 'director' ? 'Direktor paneli' : "Ishlab chiqarish boshqaruvi"}
        subtitle="Zavod bo'yicha real vaqt nazorati va tahlil"
        action={
          <Link to="/live-factory">
            <Button>
              <MonitorPlay size={15} /> Live Factory Dashboard
            </Button>
          </Link>
        }
      />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Bugungi ishlab chiqarish" value="121 dona" icon={<Factory size={16} />} trend={{ value: '+8.2% kechagiga nisbatan', direction: 'up', positive: true }} />
        <StatCard label="Faol buyurtmalar" value={String(activeOrders.length)} icon={<Package size={16} />} tone="cyan" />
        <StatCard label="Tugallangan buyurtmalar" value={String(completedOrders.length)} icon={<Package size={16} />} tone="emerald" />
        <StatCard label="Kechikayotgan buyurtmalar" value={String(delayedOrders.length)} icon={<AlertTriangle size={16} />} tone="amber" trend={{ value: `${delayedOrders.length} ta e'tibor talab qiladi`, direction: 'up', positive: false }} />
        <StatCard label="Brak foizi" value={`${avgScrap}%`} icon={<PercentCircle size={16} />} tone="rose" trend={{ value: '-0.4% shu oyda', direction: 'down', positive: true }} />
        <StatCard label="Material xarajati" value={formatUsd(totalCost)} icon={<DollarSign size={16} />} />
        <StatCard label="Ombor holati" value={`${warehouseHealth}%`} icon={<Warehouse size={16} />} tone="cyan" hint="Yetarli zaxira darajasi" />
        <StatCard label="Ishlayotgan uskunalar" value={`${runningEquipment}/${equipment.length}`} icon={<Cog size={16} />} tone="emerald" />
      </div>

      <div className="grid grid-cols-1 xl:grid-cols-[1fr_360px] gap-6 mb-6">
        <Card>
          <CardHeader title="Haftalik ishlab chiqarish dinamikasi" subtitle="Dona va xarajat ($)" icon={<Factory size={17} />} />
          <ResponsiveContainer width="100%" height={280}>
            <AreaChart data={WEEKLY_TREND} margin={{ left: -20, right: 10 }}>
              <defs>
                <linearGradient id="colorOutput" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#2f7ef0" stopOpacity={0.5} />
                  <stop offset="95%" stopColor="#2f7ef0" stopOpacity={0} />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.06)" vertical={false} />
              <XAxis dataKey="day" stroke="#56637e" fontSize={12} tickLine={false} axisLine={false} />
              <YAxis stroke="#56637e" fontSize={12} tickLine={false} axisLine={false} />
              <Tooltip
                contentStyle={{ background: '#0d1220', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 12, fontSize: 13 }}
                labelStyle={{ color: '#dde3ee' }}
              />
              <Area type="monotone" dataKey="output" name="Ishlab chiqarish (dona)" stroke="#2f7ef0" strokeWidth={2.5} fill="url(#colorOutput)" />
            </AreaChart>
          </ResponsiveContainer>
        </Card>

        <Card>
          <CardHeader title="Buyurtmalar holati" icon={<Package size={17} />} />
          <ResponsiveContainer width="100%" height={220}>
            <PieChart>
              <Pie data={statusDistribution} dataKey="value" nameKey="name" innerRadius={55} outerRadius={85} paddingAngle={3}>
                {statusDistribution.map((entry, i) => (
                  <Cell key={i} fill={entry.color} stroke="none" />
                ))}
              </Pie>
              <Tooltip contentStyle={{ background: '#0d1220', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 12, fontSize: 13 }} />
              <Legend
                verticalAlign="bottom"
                height={36}
                formatter={(value) => <span style={{ color: '#b7c1d6', fontSize: 12 }}>{value}</span>}
              />
            </PieChart>
          </ResponsiveContainer>
          <div className="flex items-center justify-between mt-2 px-2 text-xs text-ink-500">
            <span>Jami operatorlar</span>
            <span className="text-ink-200 font-semibold kpi-value">{totalOperators} kishi</span>
          </div>
        </Card>
      </div>

      <Card className="mb-6">
        <CardHeader title="Bo'limlar bo'yicha real vaqt holati" subtitle="Har bir bo'limdagi faol vazifalar soni" icon={<Cog size={17} />} />
        <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 xl:grid-cols-7 gap-3">
          {departmentTiles.map(({ role, config, count }) => (
            <Link
              key={role}
              to={ROLE_MAP[role].route}
              className="rounded-xl border border-white/[0.06] bg-white/[0.02] hover:bg-white/[0.05] hover:border-accent-500/30 transition-colors p-3.5 flex flex-col gap-2"
            >
              <div className="flex items-center justify-between">
                <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-accent-500/10 text-accent-400 border border-accent-500/20">
                  <DynamicIcon name={config.icon} size={14} />
                </div>
                <span className="text-lg font-bold text-ink-50 kpi-value">{count}</span>
              </div>
              <p className="text-[11px] font-medium text-ink-300 leading-tight">{config.title}</p>
            </Link>
          ))}
        </div>
      </Card>

      <div className="grid grid-cols-1 xl:grid-cols-[1fr_360px] gap-6">
        <Card padded>
          <CardHeader
            title="Kechikayotgan buyurtmalar"
            subtitle="Zudlik bilan e'tibor talab qiladi"
            icon={<AlertTriangle size={17} />}
          />
          <OrdersTable orders={delayedOrders} />
        </Card>

        <Card>
          <CardHeader title="AI tavsiyalari" icon={<Sparkles size={17} />} action={
            <Link to="/ai-yordamchi" className="text-xs text-accent-400 hover:text-accent-300 flex items-center gap-1">
              Barchasi <ArrowRight size={12} />
            </Link>
          } />
          <div className="space-y-3">
            {AI_RECOMMENDATIONS.slice(0, 3).map((rec) => (
              <div key={rec.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-3.5">
                <p className="text-sm font-semibold text-ink-100 mb-1">{rec.title}</p>
                <p className="text-xs text-ink-400 leading-relaxed">{rec.detail}</p>
                <div className="flex items-center justify-between mt-2">
                  <Badge tone="accent">{rec.impact}</Badge>
                  <span className="text-[11px] text-ink-500">{rec.confidence}%</span>
                </div>
              </div>
            ))}
          </div>
        </Card>
      </div>
    </div>
  );
}
