import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Factory, Lock, User, ArrowRight, ChevronDown, Sparkles } from 'lucide-react';
import { useAuthStore } from '../store/authStore';
import { ROLE_DEFINITIONS } from '../config/roles';
import { DynamicIcon } from '../lib/icons';
import clsx from 'clsx';

const HIGHLIGHTS = [
  { label: 'Real vaqt ishlab chiqarish nazorati', icon: 'Cog' },
  { label: "21 bosqichli avtomatlashtirilgan workflow", icon: 'Waves' },
  { label: 'AI asosida bashorat va tavsiyalar', icon: 'Sparkles' },
];

export function LoginPage() {
  const [login, setLoginValue] = useState('');
  const [password, setPassword] = useState('');
  const [showQuick, setShowQuick] = useState(false);
  const { login: doLogin, loginError, currentUser } = useAuthStore();
  const navigate = useNavigate();

  function submit(e?: React.FormEvent) {
    e?.preventDefault();
    const ok = doLogin(login, password);
    if (ok) {
      const user = useAuthStore.getState().currentUser;
      navigate(user?.route ?? '/');
    }
  }

  function quickLogin(l: string, p: string) {
    setLoginValue(l);
    setPassword(p);
    const ok = doLogin(l, p);
    if (ok) navigate(useAuthStore.getState().currentUser?.route ?? '/');
  }

  useEffect(() => {
    if (currentUser) navigate(currentUser.route, { replace: true });
  }, [currentUser, navigate]);

  return (
    <div className="min-h-screen w-full flex">
      <div className="hidden lg:flex flex-col justify-between w-[46%] relative overflow-hidden p-14 border-r border-white/[0.06]">
        <div className="absolute inset-0 -z-10 bg-gradient-to-br from-accent-950 via-ink-950 to-ink-900" />
        <div className="absolute -top-40 -left-32 h-96 w-96 rounded-full bg-accent-600/20 blur-[120px] -z-10" />
        <div className="absolute bottom-0 right-0 h-80 w-80 rounded-full bg-cyan-500/10 blur-[120px] -z-10" />
        <div
          className="absolute inset-0 -z-10 opacity-[0.07]"
          style={{
            backgroundImage: 'linear-gradient(rgba(255,255,255,.6) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,.6) 1px, transparent 1px)',
            backgroundSize: '48px 48px',
          }}
        />

        <div className="flex items-center gap-3">
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-gradient-to-br from-accent-500 to-accent-700 accent-ring">
            <Factory size={22} className="text-white" />
          </div>
          <div>
            <p className="text-base font-bold text-white tracking-tight">FOUNDRY OS</p>
            <p className="text-[11px] text-accent-300/80 uppercase tracking-[0.2em]">Digital Manufacturing Platform</p>
          </div>
        </div>

        <div>
          <h1 className="text-4xl font-bold text-white leading-tight tracking-tight mb-4">
            Quyish zavodi <br /> raqamli boshqaruv tizimi
          </h1>
          <p className="text-ink-300 text-base leading-relaxed max-w-md">
            Buyurtmadan mijozga yetkazib berishgacha bo‘lgan barcha jarayonni yagona platformada real vaqt rejimida boshqaring.
          </p>

          <div className="mt-10 space-y-4">
            {HIGHLIGHTS.map((h) => (
              <div key={h.label} className="flex items-center gap-3 text-sm text-ink-200">
                <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-white/5 border border-white/10 text-accent-300">
                  <DynamicIcon name={h.icon} size={16} />
                </div>
                {h.label}
              </div>
            ))}
          </div>
        </div>

        <p className="text-xs text-ink-500">© 2026 Foundry Digital Manufacturing Platform — Ichki korporativ tizim</p>
      </div>

      <div className="flex-1 flex items-center justify-center p-6 relative">
        <div className="absolute inset-0 lg:hidden -z-10 bg-gradient-to-b from-accent-950/60 to-ink-950" />
        <div className="w-full max-w-md">
          <div className="lg:hidden flex items-center gap-3 mb-10 justify-center">
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-gradient-to-br from-accent-500 to-accent-700 accent-ring">
              <Factory size={22} className="text-white" />
            </div>
            <div>
              <p className="text-base font-bold text-white">FOUNDRY OS</p>
              <p className="text-[11px] text-accent-300/80 uppercase tracking-[0.2em]">Digital Manufacturing</p>
            </div>
          </div>

          <div className="glass-panel rounded-3xl p-8 sm:p-10">
            <h2 className="text-xl font-bold text-ink-50 mb-1">Tizimga kirish</h2>
            <p className="text-sm text-ink-400 mb-8">Bo‘limingizga tegishli login va parolni kiriting</p>

            <form onSubmit={submit} className="space-y-4">
              <div>
                <label className="block text-xs font-medium text-ink-300 mb-2">Login</label>
                <div className="flex items-center gap-3 rounded-xl border border-ink-600/70 bg-ink-800/50 px-4 py-3 focus-within:border-accent-500/60 focus-within:ring-2 focus-within:ring-accent-500/20 transition-all">
                  <User size={16} className="text-ink-400" />
                  <input
                    value={login}
                    onChange={(e) => setLoginValue(e.target.value)}
                    placeholder="masalan: direktor"
                    className="bg-transparent outline-none text-sm text-ink-50 placeholder:text-ink-500 w-full"
                    autoComplete="username"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-medium text-ink-300 mb-2">Parol</label>
                <div className="flex items-center gap-3 rounded-xl border border-ink-600/70 bg-ink-800/50 px-4 py-3 focus-within:border-accent-500/60 focus-within:ring-2 focus-within:ring-accent-500/20 transition-all">
                  <Lock size={16} className="text-ink-400" />
                  <input
                    type="password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••"
                    className="bg-transparent outline-none text-sm text-ink-50 placeholder:text-ink-500 w-full"
                    autoComplete="current-password"
                  />
                </div>
              </div>

              {loginError && (
                <p className="text-sm text-rose-400 bg-rose-500/10 border border-rose-500/20 rounded-xl px-4 py-2.5">{loginError}</p>
              )}

              <button
                type="submit"
                className="w-full flex items-center justify-center gap-2 rounded-xl bg-accent-600 hover:bg-accent-500 text-white font-semibold py-3.5 text-sm transition-all shadow-[0_8px_30px_-6px_rgba(47,126,240,0.6)] active:scale-[0.99]"
              >
                Kirish <ArrowRight size={16} />
              </button>
            </form>
          </div>

          <div className="mt-6">
            <button
              onClick={() => setShowQuick((s) => !s)}
              className="w-full flex items-center justify-center gap-2 text-xs text-ink-400 hover:text-ink-200 transition-colors"
            >
              <Sparkles size={13} className="text-accent-400" />
              Demo: barcha rollar bilan tezkor kirish
              <ChevronDown size={14} className={clsx('transition-transform', showQuick && 'rotate-180')} />
            </button>

            {showQuick && (
              <div className="mt-4 glass-panel rounded-2xl p-4 grid grid-cols-2 sm:grid-cols-3 gap-2 max-h-72 overflow-y-auto">
                {ROLE_DEFINITIONS.map((r) => (
                  <button
                    key={r.key}
                    onClick={() => quickLogin(r.login, r.password)}
                    className="flex items-center gap-2 rounded-xl border border-ink-600/50 bg-ink-800/40 hover:bg-accent-500/10 hover:border-accent-500/30 px-3 py-2.5 text-left transition-colors"
                  >
                    <DynamicIcon name={r.icon} size={14} className="text-accent-400 shrink-0" />
                    <span className="text-[11px] font-medium text-ink-200 truncate">{r.title}</span>
                  </button>
                ))}
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
