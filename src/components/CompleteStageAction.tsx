import { useState } from 'react';
import { CheckCircle2 } from 'lucide-react';
import { Modal } from './ui/Modal';
import { Button } from './ui/Button';
import { useFactoryStore } from '../store/factoryStore';
import { useAuthStore } from '../store/authStore';
import type { ProductionOrder } from '../types';

export function CompleteStageAction({ order, label = 'Yakunlash' }: { order: ProductionOrder; label?: string }) {
  const [open, setOpen] = useState(false);
  const [notes, setNotes] = useState('');
  const { currentUser } = useAuthStore();
  const completeStage = useFactoryStore((s) => s.completeStage);
  const [operator, setOperator] = useState(currentUser?.fullName ?? '');

  function confirm() {
    completeStage(order.id, operator || currentUser?.fullName || 'Operator', notes || undefined);
    setOpen(false);
    setNotes('');
  }

  return (
    <>
      <Button size="sm" onClick={() => setOpen(true)}>
        <CheckCircle2 size={14} /> {label}
      </Button>
      <Modal open={open} onClose={() => setOpen(false)} title="Operatsiyani yakunlash">
        <div className="space-y-4">
          <div className="text-sm text-ink-300">
            <span className="text-ink-500">Buyurtma:</span> <span className="font-semibold text-ink-100">{order.orderNumber}</span>
            <br />
            <span className="text-ink-500">Detal:</span> <span className="font-semibold text-ink-100">{order.partName}</span>
          </div>
          <div>
            <label className="block text-xs font-medium text-ink-300 mb-1.5">Operator</label>
            <input
              value={operator}
              onChange={(e) => setOperator(e.target.value)}
              className="w-full rounded-xl border border-ink-600/70 bg-ink-800/50 px-3.5 py-2.5 text-sm text-ink-50 outline-none focus:border-accent-500/60"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-ink-300 mb-1.5">Izoh (ixtiyoriy)</label>
            <textarea
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              rows={2}
              className="w-full rounded-xl border border-ink-600/70 bg-ink-800/50 px-3.5 py-2.5 text-sm text-ink-50 outline-none focus:border-accent-500/60 resize-none"
              placeholder="Masalan: rejadagidek yakunlandi"
            />
          </div>
          <div className="flex gap-2 pt-1">
            <Button variant="secondary" className="flex-1" onClick={() => setOpen(false)}>
              Bekor qilish
            </Button>
            <Button className="flex-1" onClick={confirm}>
              Tasdiqlash
            </Button>
          </div>
        </div>
      </Modal>
    </>
  );
}
