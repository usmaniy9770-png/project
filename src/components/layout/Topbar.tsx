import { useEffect, useState } from 'react';
import { Bell, LogOut, Search } from 'lucide-react';
import { useAuthStore } from '../../store/authStore';
import { useFactoryStore, selectDelayedOrders } from '../../store/factoryStore';
import { useNavigate } from 'react-router-dom';

export function Topbar() {
  const { currentUser, logout } = useAuthStore();
  const orders = useFactoryStore((s) => s.orders);
  const navigate = useNavigate();
  const [now, setNow] = useState(new Date());

  useEffect(() => {
    const t = setInterval(() => setNow(new Date()), 1000);
    return () => clearInterval(t);
  }, []);

  if (!currentUser) return null;
  const delayedCount = selectDelayedOrders(orders).length;

  return (
    <header className="h-16 shrink-0 border-b border-white/[0.06] bg-ink-900/50 backdrop-blur-xl flex items-center justify-between px-6 gap-4">
      <div className="flex items-center gap-3 min-w-0">
        <div className="hidden md:flex items-center gap-2 rounded-xl bg-ink-800/60 border border-ink-700/60 px-3 py-2 text-ink-400 w-72">
          <Search size={15} />
          <input
            placeholder="Buyurtma, detal yoki operatorni qidirish..."
            className="bg-transparent outline-none text-sm text-ink-200 placeholder:text-ink-500 w-full"
          />
        </div>
      </div>

      <div className="flex items-center gap-4 shrink-0">
        <div className="hidden md:block text-right leading-tight">
          <p className="text-sm font-semibold text-ink-100 kpi-value">
            {now.toLocaleTimeString('uz-UZ', { hour: '2-digit', minute: '2-digit', second: '2-digit' })}
          </p>
          <p className="text-[11px] text-ink-500">{now.toLocaleDateString('uz-UZ', { weekday: 'long', day: '2-digit', month: 'long' })}</p>
        </div>

        <button className="relative flex h-9 w-9 items-center justify-center rounded-xl bg-ink-800/60 border border-ink-700/60 text-ink-300 hover:text-ink-100 transition-colors">
          <Bell size={16} />
          {delayedCount > 0 && (
            <span className="absolute -top-1 -right-1 flex h-4 w-4 items-center justify-center rounded-full bg-rose-500 text-[10px] font-bold text-white">
              {delayedCount}
            </span>
          )}
        </button>

        <div className="flex items-center gap-3 pl-3 border-l border-white/[0.06]">
          <div className="hidden sm:block text-right leading-tight">
            <p className="text-sm font-semibold text-ink-100">{currentUser.fullName}</p>
            <p className="text-[11px] text-ink-500">{currentUser.title}</p>
          </div>
          <div className="flex h-9 w-9 items-center justify-center rounded-full bg-gradient-to-br from-accent-500 to-accent-700 text-xs font-bold text-white">
            {currentUser.fullName
              .split(' ')
              .map((p) => p[0])
              .join('')
              .slice(0, 2)}
          </div>
          <button
            onClick={() => {
              logout();
              navigate('/login');
            }}
            title="Chiqish"
            className="flex h-9 w-9 items-center justify-center rounded-xl bg-ink-800/60 border border-ink-700/60 text-ink-300 hover:text-rose-400 hover:border-rose-500/30 transition-colors"
          >
            <LogOut size={16} />
          </button>
        </div>
      </div>
    </header>
  );
}
