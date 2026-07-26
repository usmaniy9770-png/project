import type { RoleKey, StageKey } from '../types';

export interface DepartmentConfig {
  role: RoleKey;
  title: string;
  subtitle: string;
  stageKeys: StageKey[];
  icon: string;
  accent: string;
}

export const DEPARTMENT_CONFIGS: Record<RoleKey, DepartmentConfig> = {
  admin: { role: 'admin', title: 'Administrator paneli', subtitle: 'Tizim va foydalanuvchilarni boshqarish', stageKeys: [], icon: 'ShieldCheck', accent: 'accent' },
  director: { role: 'director', title: 'Direktor paneli', subtitle: "Zavod bo'yicha umumiy nazorat", stageKeys: [], icon: 'Crown', accent: 'accent' },
  production_head: { role: 'production_head', title: "Ishlab chiqarish boshqaruvi", subtitle: "Barcha ishlab chiqarish bosqichlari", stageKeys: [], icon: 'Factory', accent: 'accent' },
  planning: { role: 'planning', title: 'Planlash bo‘limi', subtitle: 'Ishlab chiqarish rejalashtirish', stageKeys: ['production_plan'], icon: 'CalendarClock', accent: 'accent' },
  technologist: { role: 'technologist', title: 'Texnolog paneli', subtitle: 'Muhandislik tekshiruvi va retsept', stageKeys: ['engineering_review', 'recipe'], icon: 'FlaskConical', accent: 'accent' },
  designer: { role: 'designer', title: 'Konstruktor paneli', subtitle: 'Texnik chizmalar', stageKeys: ['technical_drawing'], icon: 'Ruler', accent: 'accent' },
  simulation: { role: 'simulation', title: 'Simulyatsiya muhandisi', subtitle: 'Quyish jarayoni simulyatsiyasi', stageKeys: ['simulation'], icon: 'Waves', accent: 'accent' },
  pattern_shop: { role: 'pattern_shop', title: 'Model sexi', subtitle: 'Model va qolip tayyorlash', stageKeys: ['pattern_making'], icon: 'Shapes', accent: 'accent' },
  sand_printing: { role: 'sand_printing', title: '3D Sand Printing', subtitle: '3D qum bosma texnologiyasi', stageKeys: ['sand_printing'], icon: 'Printer', accent: 'accent' },
  molding: { role: 'molding', title: 'Qoliplash bo‘limi', subtitle: 'Qolip tayyorlash operatsiyalari', stageKeys: ['molding'], icon: 'Box', accent: 'accent' },
  melting: { role: 'melting', title: 'Eritish sexi', subtitle: 'Metall eritish nazorati', stageKeys: ['melting'], icon: 'Flame', accent: 'rose' },
  casting: { role: 'casting', title: 'Quyish operatori', subtitle: 'Quyish va sovitish jarayoni', stageKeys: ['casting', 'cooling'], icon: 'Droplets', accent: 'accent' },
  cleaning: { role: 'cleaning', title: 'Tozalash sexi', subtitle: 'Qolipdan ajratish va tozalash', stageKeys: ['shakeout', 'cleaning'], icon: 'Sparkles', accent: 'accent' },
  heat_treatment: { role: 'heat_treatment', title: 'Issiqlik ishlovi bo‘limi', subtitle: 'Termik ishlov operatsiyalari', stageKeys: ['heat_treatment'], icon: 'Thermometer', accent: 'amber' },
  cnc: { role: 'cnc', title: 'CNC bo‘limi', subtitle: 'CNC ishlov operatsiyalari', stageKeys: ['cnc'], icon: 'Cog', accent: 'accent' },
  milling: { role: 'milling', title: 'Frezalash bo‘limi', subtitle: 'Frezalash operatsiyalari', stageKeys: ['cnc'], icon: 'Cog', accent: 'accent' },
  quality: { role: 'quality', title: 'Sifat nazorati', subtitle: 'Nazorat va hisobotlar', stageKeys: ['quality_control', 'finished_goods'], icon: 'ShieldCheck', accent: 'emerald' },
  laboratory: { role: 'laboratory', title: 'Laboratoriya', subtitle: 'Material va metall tahlili', stageKeys: ['quality_control'], icon: 'TestTube', accent: 'emerald' },
  cmm: { role: 'cmm', title: 'O‘lchash (CMM)', subtitle: 'Aniqlik o‘lchovlari', stageKeys: ['measurement'], icon: 'Ruler', accent: 'emerald' },
  warehouse: { role: 'warehouse', title: 'Ombor', subtitle: 'Material va tayyor mahsulot', stageKeys: ['warehouse_receipt'], icon: 'Warehouse', accent: 'accent' },
  procurement: { role: 'procurement', title: 'Xarid bo‘limi', subtitle: 'Material yetkazib berish', stageKeys: [], icon: 'ShoppingCart', accent: 'accent' },
  sales: { role: 'sales', title: 'Sotuv bo‘limi', subtitle: 'Mijoz buyurtmalari', stageKeys: ['customer_order', 'shipped'], icon: 'Handshake', accent: 'accent' },
};
