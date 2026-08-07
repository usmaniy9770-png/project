import { useState, useRef, useEffect } from 'react';
import { Bot, Send, Sparkles, TrendingDown, AlertTriangle, DollarSign, FileBarChart, User } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card, CardHeader } from '../components/ui/Card';
import { Badge } from '../components/ui/Badge';
import { Button } from '../components/ui/Button';
import { AI_RECOMMENDATIONS } from '../data/aiRecommendations';
import { useAuthStore } from '../store/authStore';
import clsx from 'clsx';

interface ChatMessage {
  id: number;
  role: 'user' | 'ai';
  text: string;
}

const TONE_BY_TYPE: Record<string, 'rose' | 'amber' | 'accent' | 'cyan'> = {
  delay: 'amber',
  material: 'accent',
  scrap: 'rose',
  cost: 'cyan',
};

const ICON_BY_TYPE: Record<string, React.ReactNode> = {
  delay: <AlertTriangle size={15} />,
  material: <Sparkles size={15} />,
  scrap: <TrendingDown size={15} />,
  cost: <DollarSign size={15} />,
};

const CANNED_RESPONSES: { match: RegExp; reply: string }[] = [
  { match: /brak|nuqson|sifat/i, reply: 'Oxirgi 30 kunlik ma\'lumotlarga ko\'ra o\'rtacha brak darajasi 3.1%. Eng ko\'p nuqson REC-9012 (Turbina g\'ildiragi) partiyalarida qayd etilgan — asosiy sabab qoliplash haroratining beqarorligi. Qoliplash bo\'limiga harorat nazoratini kuchaytirish tavsiya etiladi.' },
  { match: /kechik|muddat|delay/i, reply: 'Hozirda 4 ta buyurtma kechikish xavfi ostida: ORD-2026-0733, 0725, 0715, 0710, 0705. Asosiy to\'siq — Termik ishlov va CNC bo\'limlaridagi navbat zichligi. Ustuvorlikni ORD-2026-0733 (shoshilinch) ga berish tavsiya etiladi.' },
  { match: /xarajat|narx|cost|tejash/i, reply: 'Eritish sexida energiya sarfini optimallashtirish orqali oylik ~$3,800 tejash mumkin. Bundan tashqari, qoliplash retseptidagi smola sarfini 4% ga qisqartirish sifatga ta\'sir qilmagan holda amalga oshirilishi mumkin.' },
  { match: /material|qum|smola|ombor/i, reply: 'Fenol smolasi va Amin katalizatori zaxiralari minimal chegaraga yaqinlashmoqda (4-5 kunlik zaxira). Xarid bo\'limiga avtomatik so\'rov yuborish tavsiya etiladi.' },
  { match: /hisobot|report/i, reply: 'Hisobot tayyorlandi: ushbu haftada 18 ta buyurtma qayta ishlangan, 3 tasi yakunlangan, o\'rtacha ishlab chiqarish tsikli 6.4 kun, umumiy xarajat $18,420. To\'liq hisobotni "Hisobot yaratish" tugmasi orqali yuklab olishingiz mumkin.' },
];

const DEFAULT_REPLY = "Tushunarli. Ishlab chiqarish ma'lumotlarini tahlil qilyapman — hozircha demo rejimida asosiy ko'rsatkichlar, kechikish xavfi, xarajat va sifat bo'yicha savollarga javob bera olaman.";

export function AIAssistantPage() {
  const { currentUser } = useAuthStore();
  const [messages, setMessages] = useState<ChatMessage[]>([
    { id: 1, role: 'ai', text: `Assalomu alaykum, ${currentUser?.fullName?.split(' ')[0] ?? ''}! Men Foundry AI Yordamchiman. Ishlab chiqarish, xarajat, sifat yoki kechikishlar bo'yicha savol bering.` },
  ]);
  const [input, setInput] = useState('');
  const endRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  function send() {
    if (!input.trim()) return;
    const userMsg: ChatMessage = { id: Date.now(), role: 'user', text: input };
    const found = CANNED_RESPONSES.find((c) => c.match.test(input));
    const aiMsg: ChatMessage = { id: Date.now() + 1, role: 'ai', text: found?.reply ?? DEFAULT_REPLY };
    setMessages((m) => [...m, userMsg, aiMsg]);
    setInput('');
  }

  return (
    <div>
      <PageHeader title="AI Yordamchi" subtitle="Bashorat, tavsiya va tezkor tahlil" />

      <div className="grid grid-cols-1 xl:grid-cols-[1fr_380px] gap-6">
        <Card padded={false} className="flex flex-col h-[640px]">
          <div className="flex items-center gap-3 px-5 py-4 border-b border-white/[0.06]">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-br from-accent-500 to-cyan-500">
              <Bot size={18} className="text-white" />
            </div>
            <div>
              <p className="text-sm font-semibold text-ink-50">Foundry AI</p>
              <p className="text-xs text-emerald-400 flex items-center gap-1">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-400 animate-pulse-slow" /> Onlayn
              </p>
            </div>
          </div>

          <div className="flex-1 overflow-y-auto px-5 py-4 space-y-4">
            {messages.map((m) => (
              <div key={m.id} className={clsx('flex gap-3', m.role === 'user' && 'flex-row-reverse')}>
                <div
                  className={clsx(
                    'flex h-8 w-8 shrink-0 items-center justify-center rounded-lg',
                    m.role === 'ai' ? 'bg-accent-500/15 text-accent-300' : 'bg-ink-700 text-ink-300',
                  )}
                >
                  {m.role === 'ai' ? <Bot size={15} /> : <User size={15} />}
                </div>
                <div
                  className={clsx(
                    'max-w-[80%] rounded-2xl px-4 py-3 text-sm leading-relaxed',
                    m.role === 'ai' ? 'bg-white/[0.04] border border-white/[0.06] text-ink-200' : 'bg-accent-600 text-white',
                  )}
                >
                  {m.text}
                </div>
              </div>
            ))}
            <div ref={endRef} />
          </div>

          <div className="p-4 border-t border-white/[0.06] flex items-center gap-3">
            <input
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onKeyDown={(e) => e.key === 'Enter' && send()}
              placeholder="Savolingizni yozing... (masalan: qaysi buyurtmalar kechikmoqda?)"
              className="flex-1 rounded-xl border border-ink-600/70 bg-ink-800/50 px-4 py-3 text-sm text-ink-50 outline-none focus:border-accent-500/60 placeholder:text-ink-500"
            />
            <Button onClick={send}>
              <Send size={15} />
            </Button>
          </div>
        </Card>

        <div className="space-y-6">
          <Card>
            <CardHeader title="AI tavsiyalari" icon={<Sparkles size={17} />} />
            <div className="space-y-3">
              {AI_RECOMMENDATIONS.map((rec) => (
                <div key={rec.id} className="rounded-xl border border-white/[0.06] bg-white/[0.02] p-4">
                  <div className="flex items-start justify-between gap-2 mb-2">
                    <div className="flex items-center gap-2">
                      <Badge tone={TONE_BY_TYPE[rec.type]}>{ICON_BY_TYPE[rec.type]}</Badge>
                      <p className="text-sm font-semibold text-ink-100">{rec.title}</p>
                    </div>
                  </div>
                  <p className="text-xs text-ink-400 leading-relaxed mb-3">{rec.detail}</p>
                  <div className="flex items-center justify-between text-xs">
                    <span className="text-ink-300 font-medium">{rec.impact}</span>
                    <span className="text-ink-500">Ishonch: {rec.confidence}%</span>
                  </div>
                </div>
              ))}
            </div>
          </Card>

          <Card>
            <CardHeader title="Hisobot" icon={<FileBarChart size={17} />} />
            <p className="text-xs text-ink-400 mb-4">AI yordamida haftalik ishlab chiqarish va xarajat hisobotini avtomatik shakllantiring.</p>
            <Button variant="secondary" className="w-full">
              <FileBarChart size={15} /> Hisobot yaratish
            </Button>
          </Card>
        </div>
      </div>
    </div>
  );
}
