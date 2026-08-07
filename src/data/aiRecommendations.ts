import type { AiRecommendation } from '../types';

export const AI_RECOMMENDATIONS: AiRecommendation[] = [
  {
    id: 'AI-1',
    type: 'delay',
    title: 'ORD-2026-0710 kechikish xavfi 82%',
    detail: "Termik ishlov navbati ortiqcha yuklangan. CNC bosqichiga o'tish 14 soatga kechikishi mumkin.",
    impact: "Muddat: 1 kun kechikish ehtimoli",
    confidence: 82,
  },
  {
    id: 'AI-2',
    type: 'material',
    title: "Fenol smolasi zaxirasi kritik darajaga yaqin",
    detail: "Joriy sarf sur'atida 4.2 kunlik zaxira qoldi. Xarid bo'limiga buyurtma berish tavsiya etiladi.",
    impact: 'Yetkazib berish: 6 kun',
    confidence: 94,
  },
  {
    id: 'AI-3',
    type: 'scrap',
    title: 'REC-9012 uchun brak foizi oshmoqda',
    detail: 'Oxirgi 5 partiyada brak 4.1% dan 5.6% ga oshdi. Qoliplash haroratini nazorat qilish tavsiya etiladi.',
    impact: 'Yo‘qotish: ~$1,240/oy',
    confidence: 76,
  },
  {
    id: 'AI-4',
    type: 'cost',
    title: 'Eritish sexida energiya sarfini 6% ga kamaytirish mumkin',
    detail: 'Pech №2 va №3 ni birlashtirib ishga tushirish batch hajmini optimallashtiradi.',
    impact: 'Tejash: ~$3,800/oy',
    confidence: 68,
  },
];
