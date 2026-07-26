import { NavLink } from 'react-router-dom';
import clsx from 'clsx';
import { LayoutDashboard, MonitorPlay, FlaskConical, Bot, Factory } from 'lucide-react';
import { useAuthStore } from '../../store/authStore';
import { ROLE_DEFINITIONS } from '../../config/roles';
import { DynamicIcon } from '../../lib/icons';

const SUPER_ROLES = ['director', 'admin', 'production_head'];

export function Sidebar() {
  const { currentUser } = useAuthStore();
  if (!currentUser) return null;
  const isSuper = SUPER_ROLES.includes(currentUser.key);

  const visibleRoles = isSuper ? ROLE_DEFINITIONS.filter((r) => r.key !== 'admin' || currentUser.key === 'admin') : ROLE_DEFINITIONS.filter((r) => r.key === currentUser.key);

  const groups = Array.from(new Set(visibleRoles.map((r) => r.group)));

  return (
    <aside className="hidden lg:flex w-64 shrink-0 flex-col border-r border-white/[0.06] bg-ink-900/60 backdrop-blur-xl">
      <div className="flex items-center gap-3 px-5 h-16 border-b border-white/[0.06]">
        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-br from-accent-500 to-accent-700 accent-ring">
          <Factory size={18} className="text-white" />
        </div>
        <div className="leading-tight">
          <p className="text-sm font-bold text-ink-50 tracking-tight">FOUNDRY OS</p>
          <p className="text-[10px] text-ink-400 uppercase tracking-widest">Digital Manufacturing</p>
        </div>
      </div>

      <nav className="flex-1 overflow-y-auto px-3 py-4 space-y-6">
        {isSuper && (
          <div>
            <p className="px-3 mb-2 text-[10px] font-semibold uppercase tracking-widest text-ink-500">Boshqaruv markazi</p>
            <NavItem to={currentUser.route} icon={<LayoutDashboard size={17} />} label="Bosh sahifa" />
            <NavItem to="/live-factory" icon={<MonitorPlay size={17} />} label="Live Factory" />
          </div>
        )}

        {groups.map((group) => (
          <div key={group}>
            <p className="px-3 mb-2 text-[10px] font-semibold uppercase tracking-widest text-ink-500">{group}</p>
            <div className="space-y-1">
              {visibleRoles
                .filter((r) => r.group === group)
                .filter((r) => !(isSuper && r.route === currentUser.route))
                .map((r) => (
                  <NavItem key={r.key} to={r.route} icon={<DynamicIcon name={r.icon} size={17} />} label={r.title} />
                ))}
            </div>
          </div>
        ))}

        <div>
          <p className="px-3 mb-2 text-[10px] font-semibold uppercase tracking-widest text-ink-500">Umumiy</p>
          <NavItem to="/retseptlar" icon={<FlaskConical size={17} />} label="Retseptlar" />
          <NavItem to="/ai-yordamchi" icon={<Bot size={17} />} label="AI Yordamchi" />
        </div>
      </nav>

      <div className="p-4 border-t border-white/[0.06]">
        <div className="rounded-xl border border-accent-500/20 bg-accent-500/5 p-3 text-xs text-ink-300">
          <p className="font-semibold text-accent-300 mb-1">Demo rejimi</p>
          <p>Barcha ma'lumotlar namoyish uchun yaratilgan.</p>
        </div>
      </div>
    </aside>
  );
}

function NavItem({ to, icon, label }: { to: string; icon: React.ReactNode; label: string }) {
  return (
    <NavLink
      to={to}
      className={({ isActive }) =>
        clsx(
          'flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-colors',
          isActive ? 'bg-accent-500/15 text-accent-300 border border-accent-500/25' : 'text-ink-300 hover:bg-white/[0.04] hover:text-ink-100 border border-transparent',
        )
      }
    >
      {icon}
      <span className="truncate">{label}</span>
    </NavLink>
  );
}
