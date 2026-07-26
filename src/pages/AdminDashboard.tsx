import { useState } from 'react';
import { ShieldCheck, Users, Activity, Database, Eye, EyeOff } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { StatCard } from '../components/ui/StatCard';
import { Card, CardHeader } from '../components/ui/Card';
import { Badge } from '../components/ui/Badge';
import { DynamicIcon } from '../lib/icons';
import { ROLE_DEFINITIONS } from '../config/roles';

export function AdminDashboard() {
  const [revealed, setRevealed] = useState<Record<string, boolean>>({});

  return (
    <div>
      <PageHeader title="Administrator paneli" subtitle="Foydalanuvchilar, rollar va tizim sozlamalari" />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard label="Jami foydalanuvchilar" value={String(ROLE_DEFINITIONS.length)} icon={<Users size={16} />} />
        <StatCard label="Faol sessiyalar" value="17" icon={<Activity size={16} />} tone="emerald" />
        <StatCard label="Tizim uptime" value="99.98%" icon={<ShieldCheck size={16} />} tone="cyan" />
        <StatCard label="Ma'lumotlar bazasi" value="Sog'lom" icon={<Database size={16} />} tone="emerald" />
      </div>

      <Card>
        <CardHeader title="Foydalanuvchilar va rollar" subtitle="Har bir bo'lim uchun alohida login/parol" icon={<Users size={17} />} />
        <div className="overflow-x-auto -mx-5">
          <table className="w-full text-sm">
            <thead>
              <tr className="text-left text-[11px] uppercase tracking-wide text-ink-500 border-b border-white/[0.06]">
                <th className="font-medium px-5 py-3">F.I.Sh.</th>
                <th className="font-medium px-5 py-3">Lavozim</th>
                <th className="font-medium px-5 py-3">Login</th>
                <th className="font-medium px-5 py-3">Parol</th>
                <th className="font-medium px-5 py-3">Guruh</th>
                <th className="font-medium px-5 py-3">Holat</th>
              </tr>
            </thead>
            <tbody>
              {ROLE_DEFINITIONS.map((r) => (
                <tr key={r.key} className="border-b border-white/[0.04] hover:bg-white/[0.02]">
                  <td className="px-5 py-3 flex items-center gap-2.5">
                    <span className="flex h-7 w-7 items-center justify-center rounded-lg bg-accent-500/10 text-accent-400 border border-accent-500/20">
                      <DynamicIcon name={r.icon} size={13} />
                    </span>
                    <span className="font-medium text-ink-100">{r.fullName}</span>
                  </td>
                  <td className="px-5 py-3 text-ink-400">{r.title}</td>
                  <td className="px-5 py-3 kpi-value text-ink-200">{r.login}</td>
                  <td className="px-5 py-3">
                    <button
                      onClick={() => setRevealed((s) => ({ ...s, [r.key]: !s[r.key] }))}
                      className="flex items-center gap-1.5 kpi-value text-ink-400 hover:text-ink-200"
                    >
                      {revealed[r.key] ? r.password : '••••••••'}
                      {revealed[r.key] ? <EyeOff size={13} /> : <Eye size={13} />}
                    </button>
                  </td>
                  <td className="px-5 py-3 text-ink-400">{r.group}</td>
                  <td className="px-5 py-3">
                    <Badge tone="emerald">Faol</Badge>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Card>
    </div>
  );
}
