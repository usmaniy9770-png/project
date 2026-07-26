import { useMemo } from 'react';
import { ListChecks, Clock, DollarSign, Gauge, AlertTriangle, PackageSearch } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { StatCard } from '../components/ui/StatCard';
import { Card, CardHeader } from '../components/ui/Card';
import { OrdersTable } from '../components/OrdersTable';
import { DynamicIcon } from '../lib/icons';
import { DEPARTMENT_CONFIGS } from '../config/departments';
import { useFactoryStore } from '../store/factoryStore';
import { WORKFLOW_STAGES, stageIndex } from '../data/workflowStages';
import { INVENTORY } from '../data/inventory';
import { LATEST_ACTIVITY_AT } from '../data/orders';
import { formatDuration, formatUsd } from '../lib/format';
import type { RoleKey } from '../types';
import { Badge } from '../components/ui/Badge';

export function GenericDepartmentPage({ role }: { role: RoleKey }) {
  const config = DEPARTMENT_CONFIGS[role];
  const orders = useFactoryStore((s) => s.orders);

  const stageIdxSet = useMemo(() => new Set(config.stageKeys.map((k) => stageIndex(k))), [config.stageKeys]);

  const activeOrders = useMemo(
    () => orders.filter((o) => stageIdxSet.has(o.currentStageIndex) && o.status !== 'completed'),
    [orders, stageIdxSet],
  );

  const relatedHistory = useMemo(
    () =>
      orders.flatMap((o) => o.history.filter((h) => config.stageKeys.includes(h.stageKey)).map((h) => ({ ...h, orderNumber: o.orderNumber }))),
    [orders, config.stageKeys],
  );

  const today = LATEST_ACTIVITY_AT.toDateString();
  const completedToday = relatedHistory.filter((h) => new Date(h.finishedAt).toDateString() === today).length;
  const avgDuration = relatedHistory.length
    ? Math.round(relatedHistory.reduce((s, h) => s + h.durationMin, 0) / relatedHistory.length)
    : 0;
  const totalCost = relatedHistory.reduce((s, h) => s + h.cost, 0);

  if (config.stageKeys.length === 0) {
    return <SupportDepartmentPage role={role} />;
  }

  return (
    <div>
      <PageHeader title={config.title} subtitle={config.subtitle} />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Faol vazifalar" value={String(activeOrders.length)} icon={<ListChecks size={16} />} />
        <StatCard label="Bugun bajarildi" value={String(completedToday)} icon={<Gauge size={16} />} tone="emerald" />
        <StatCard label="O'rtacha vaqt" value={formatDuration(avgDuration)} icon={<Clock size={16} />} tone="amber" />
        <StatCard label="Jami xarajat" value={formatUsd(totalCost)} icon={<DollarSign size={16} />} tone="cyan" />
      </div>

      <Card>
        <CardHeader
          title="Bugungi vazifalar"
          subtitle={`${config.title} navbatidagi buyurtmalar`}
          icon={<DynamicIcon name={config.icon} size={17} />}
        />
        <OrdersTable orders={activeOrders} showAction actionLabel="Operatsiyani yakunlash" />
      </Card>

      {relatedHistory.length > 0 && (
        <Card className="mt-6">
          <CardHeader title="So'nggi bajarilgan operatsiyalar" icon={<Clock size={17} />} />
          <div className="space-y-2">
            {relatedHistory
              .slice(-6)
              .reverse()
              .map((h, i) => (
                <div key={i} className="flex items-center justify-between rounded-xl border border-white/[0.05] bg-white/[0.02] px-4 py-3 text-sm">
                  <div>
                    <span className="font-medium text-ink-100">{h.orderNumber}</span>
                    <span className="text-ink-500"> · {WORKFLOW_STAGES.find((s) => s.key === h.stageKey)?.label}</span>
                  </div>
                  <div className="text-ink-400 text-xs flex items-center gap-4">
                    <span>{h.operator}</span>
                    <span>{formatDuration(h.durationMin)}</span>
                    <span className="text-ink-200 kpi-value">{formatUsd(h.cost)}</span>
                  </div>
                </div>
              ))}
          </div>
        </Card>
      )}
    </div>
  );
}

function SupportDepartmentPage({ role }: { role: RoleKey }) {
  const config = DEPARTMENT_CONFIGS[role];
  const lowStock = INVENTORY.filter((i) => i.stock <= i.minStock);

  return (
    <div>
      <PageHeader title={config.title} subtitle={config.subtitle} />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Kam qolgan materiallar" value={String(lowStock.length)} icon={<AlertTriangle size={16} />} tone="amber" />
        <StatCard label="Jami material turlari" value={String(INVENTORY.length)} icon={<PackageSearch size={16} />} />
        <StatCard label="Faol yetkazib beruvchilar" value="14" icon={<ListChecks size={16} />} tone="cyan" />
        <StatCard label="Ushbu oy xaridlar" value={formatUsd(48600)} icon={<DollarSign size={16} />} tone="emerald" />
      </div>

      <Card>
        <CardHeader title="Kam qolgan materiallar bo'yicha ogohlantirish" icon={<AlertTriangle size={17} />} />
        <div className="space-y-2">
          {lowStock.map((item) => (
            <div key={item.id} className="flex items-center justify-between rounded-xl border border-amber-500/15 bg-amber-500/[0.04] px-4 py-3 text-sm">
              <div>
                <p className="font-medium text-ink-100">{item.name}</p>
                <p className="text-xs text-ink-500">{item.category}</p>
              </div>
              <div className="flex items-center gap-4">
                <span className="text-ink-300 text-xs kpi-value">
                  {item.stock.toLocaleString()} / {item.minStock.toLocaleString()} {item.unit}
                </span>
                <Badge tone="amber">Buyurtma kerak</Badge>
              </div>
            </div>
          ))}
          {lowStock.length === 0 && <p className="text-sm text-ink-500 text-center py-6">Barcha materiallar yetarli darajada</p>}
        </div>
      </Card>
    </div>
  );
}
