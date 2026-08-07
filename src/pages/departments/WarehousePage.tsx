import { Warehouse, PackagePlus, PackageMinus, AlertTriangle, QrCode, Barcode } from 'lucide-react';
import { PageHeader } from '../../components/ui/PageHeader';
import { StatCard } from '../../components/ui/StatCard';
import { Card, CardHeader } from '../../components/ui/Card';
import { Badge } from '../../components/ui/Badge';
import { INVENTORY } from '../../data/inventory';

export function WarehousePage() {
  const lowStock = INVENTORY.filter((i) => i.stock <= i.minStock);
  const inbound = INVENTORY.filter((i) => i.lastMovementType === 'in').length;
  const outbound = INVENTORY.filter((i) => i.lastMovementType === 'out').length;

  return (
    <div>
      <PageHeader title="Ombor" subtitle="Material qoldig'i, kirim-chiqim va QR/shtrix-kod nazorati" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Material turlari" value={String(INVENTORY.length)} icon={<Warehouse size={16} />} />
        <StatCard label="Bugungi kirim" value={String(inbound)} icon={<PackagePlus size={16} />} tone="emerald" />
        <StatCard label="Bugungi chiqim" value={String(outbound)} icon={<PackageMinus size={16} />} tone="cyan" />
        <StatCard label="Kam qolgan materiallar" value={String(lowStock.length)} icon={<AlertTriangle size={16} />} tone="amber" />
      </div>

      <Card>
        <CardHeader title="Material qoldig'i" subtitle="QR va shtrix-kod orqali kuzatuv" icon={<Warehouse size={17} />} />
        <div className="overflow-x-auto -mx-5">
          <table className="w-full text-sm">
            <thead>
              <tr className="text-left text-[11px] uppercase tracking-wide text-ink-500 border-b border-white/[0.06]">
                <th className="font-medium px-5 py-3">Material</th>
                <th className="font-medium px-5 py-3">Kategoriya</th>
                <th className="font-medium px-5 py-3">Qoldiq</th>
                <th className="font-medium px-5 py-3">So'nggi harakat</th>
                <th className="font-medium px-5 py-3">QR</th>
                <th className="font-medium px-5 py-3">Shtrix-kod</th>
                <th className="font-medium px-5 py-3">Holat</th>
              </tr>
            </thead>
            <tbody>
              {INVENTORY.map((item) => {
                const low = item.stock <= item.minStock;
                return (
                  <tr key={item.id} className="border-b border-white/[0.04] hover:bg-white/[0.02]">
                    <td className="px-5 py-3.5 font-medium text-ink-100">{item.name}</td>
                    <td className="px-5 py-3.5 text-ink-400">{item.category}</td>
                    <td className="px-5 py-3.5 kpi-value text-ink-200">
                      {item.stock.toLocaleString()} / {item.minStock.toLocaleString()} {item.unit}
                    </td>
                    <td className="px-5 py-3.5 text-xs text-ink-400">
                      {item.lastMovement} · {item.lastMovementType === 'in' ? 'Kirim' : 'Chiqim'}
                    </td>
                    <td className="px-5 py-3.5">
                      <span className="inline-flex items-center gap-1 text-xs text-ink-400">
                        <QrCode size={13} /> {item.qrCode}
                      </span>
                    </td>
                    <td className="px-5 py-3.5">
                      <span className="inline-flex items-center gap-1 text-xs text-ink-400 kpi-value">
                        <Barcode size={13} /> {item.barcode}
                      </span>
                    </td>
                    <td className="px-5 py-3.5">
                      <Badge tone={low ? 'amber' : 'emerald'}>{low ? 'Kam qoldi' : 'Yetarli'}</Badge>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </Card>
    </div>
  );
}
