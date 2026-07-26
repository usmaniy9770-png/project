import type { ProductionOrder } from '../types';
import { Badge, statusLabel, statusTone } from './ui/Badge';
import { MiniStageProgress } from './WorkflowPipeline';
import { formatDate, formatUsd, daysUntil } from '../lib/format';
import { CompleteStageAction } from './CompleteStageAction';
import clsx from 'clsx';

const PRIORITY_LABEL: Record<string, string> = { urgent: 'Shoshilinch', high: 'Yuqori', normal: 'Oddiy', past: "O'tgan" };
const PRIORITY_TONE: Record<string, 'rose' | 'amber' | 'ink'> = { urgent: 'rose', high: 'amber', normal: 'ink', past: 'ink' };

export function OrdersTable({
  orders,
  showAction = false,
  actionLabel,
}: {
  orders: ProductionOrder[];
  showAction?: boolean;
  actionLabel?: string;
}) {
  if (orders.length === 0) {
    return <div className="text-sm text-ink-500 text-center py-10">Hozircha buyurtmalar yo'q</div>;
  }
  return (
    <div className="overflow-x-auto -mx-5">
      <table className="w-full text-sm">
        <thead>
          <tr className="text-left text-[11px] uppercase tracking-wide text-ink-500 border-b border-white/[0.06]">
            <th className="font-medium px-5 py-3">Buyurtma</th>
            <th className="font-medium px-5 py-3">Mijoz / Detal</th>
            <th className="font-medium px-5 py-3">Miqdor</th>
            <th className="font-medium px-5 py-3">Bosqich</th>
            <th className="font-medium px-5 py-3">Muddat</th>
            <th className="font-medium px-5 py-3">Holat</th>
            <th className="font-medium px-5 py-3">Xarajat</th>
            {showAction && <th className="font-medium px-5 py-3 text-right">Amal</th>}
          </tr>
        </thead>
        <tbody>
          {orders.map((o) => {
            const dLeft = daysUntil(o.deadline);
            return (
              <tr key={o.id} className="border-b border-white/[0.04] hover:bg-white/[0.02] transition-colors">
                <td className="px-5 py-3.5">
                  <p className="font-semibold text-ink-100">{o.orderNumber}</p>
                  <Badge tone={PRIORITY_TONE[o.priority]} className="mt-1">{PRIORITY_LABEL[o.priority]}</Badge>
                </td>
                <td className="px-5 py-3.5">
                  <p className="text-ink-200">{o.customer}</p>
                  <p className="text-xs text-ink-500">{o.partName} · {o.partCode}</p>
                </td>
                <td className="px-5 py-3.5 text-ink-200 kpi-value">{o.quantity} dona</td>
                <td className="px-5 py-3.5">
                  <MiniStageProgress currentStageIndex={o.currentStageIndex} status={o.status} />
                </td>
                <td className="px-5 py-3.5">
                  <p className="text-ink-200">{formatDate(o.deadline)}</p>
                  <p className={clsx('text-xs', dLeft < 0 ? 'text-rose-400' : dLeft <= 2 ? 'text-amber-400' : 'text-ink-500')}>
                    {dLeft >= 0 ? `${dLeft} kun qoldi` : `${Math.abs(dLeft)} kun kechikdi`}
                  </p>
                </td>
                <td className="px-5 py-3.5">
                  <Badge tone={statusTone(o.status)}>{statusLabel(o.status)}</Badge>
                </td>
                <td className="px-5 py-3.5 text-ink-200 kpi-value">{formatUsd(o.totalCost)}</td>
                {showAction && (
                  <td className="px-5 py-3.5 text-right">
                    {o.status !== 'completed' && <CompleteStageAction order={o} label={actionLabel} />}
                  </td>
                )}
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}
