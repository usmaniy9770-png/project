import type { RoleKey } from '../types';

export interface RoleDefinition {
  key: RoleKey;
  login: string;
  password: string;
  fullName: string;
  title: string;
  route: string;
  icon: string;
  group: 'Boshqaruv' | 'Muhandislik' | "Ishlab chiqarish" | 'Sifat nazorati' | 'Logistika';
}

export const ROLE_DEFINITIONS: RoleDefinition[] = [
  { key: 'admin', login: 'admin', password: 'admin2026', fullName: 'Sardor Aliyev', title: 'Administrator', route: '/admin', icon: 'ShieldCheck', group: 'Boshqaruv' },
  { key: 'director', login: 'direktor', password: 'direktor2026', fullName: 'Bahodir Yusupov', title: 'Bosh direktor', route: '/direktor', icon: 'Crown', group: 'Boshqaruv' },
  { key: 'production_head', login: 'ishlabchiqarish', password: 'ishlab2026', fullName: 'Farrux Nazarov', title: "Ishlab chiqarish boshlig'i", route: '/ishlab-chiqarish-boshligi', icon: 'Factory', group: 'Boshqaruv' },
  { key: 'planning', login: 'planlash', password: 'plan2026', fullName: 'Malika Karimova', title: "Planlash bo'limi", route: '/planlash', icon: 'CalendarClock', group: 'Boshqaruv' },
  { key: 'technologist', login: 'texnolog', password: 'texno2026', fullName: 'Jasur Toshev', title: 'Texnolog', route: '/texnolog', icon: 'FlaskConical', group: 'Muhandislik' },
  { key: 'designer', login: 'konstruktor', password: 'konstr2026', fullName: 'Dilnoza Rashidova', title: 'Konstruktor', route: '/konstruktor', icon: 'Ruler', group: 'Muhandislik' },
  { key: 'simulation', login: 'simulyatsiya', password: 'simul2026', fullName: 'Otabek Qodirov', title: 'Simulyatsiya muhandisi', route: '/simulyatsiya', icon: 'Waves', group: 'Muhandislik' },
  { key: 'pattern_shop', login: 'modelsex', password: 'model2026', fullName: 'Rustam Ergashev', title: 'Model sexi', route: '/model-sexi', icon: 'Shapes', group: "Ishlab chiqarish" },
  { key: 'sand_printing', login: 'sandprint', password: 'sand2026', fullName: 'Aziz Murodov', title: '3D Sand Printing', route: '/3d-sand-printing', icon: 'Printer', group: "Ishlab chiqarish" },
  { key: 'molding', login: 'qoliplash', password: 'qolip2026', fullName: 'Sherzod Islomov', title: "Qoliplash bo'limi", route: '/qoliplash', icon: 'Box', group: "Ishlab chiqarish" },
  { key: 'melting', login: 'eritish', password: 'eritish2026', fullName: 'Bekzod Rahimov', title: 'Eritish sexi', route: '/eritish', icon: 'Flame', group: "Ishlab chiqarish" },
  { key: 'casting', login: 'quyish', password: 'quyish2026', fullName: 'Ulug‘bek Sattorov', title: 'Quyish operatori', route: '/quyish', icon: 'Droplets', group: "Ishlab chiqarish" },
  { key: 'cleaning', login: 'tozalash', password: 'tozal2026', fullName: 'Sanjar Yoldoshev', title: 'Tozalash sexi', route: '/tozalash', icon: 'Sparkles', group: "Ishlab chiqarish" },
  { key: 'heat_treatment', login: 'termik', password: 'termik2026', fullName: 'Davron Nurmatov', title: 'Issiqlik ishlovi bo‘limi', route: '/issiqlik-ishlovi', icon: 'Thermometer', group: "Ishlab chiqarish" },
  { key: 'cnc', login: 'cnc', password: 'cnc2026', fullName: 'Ilhom Saidov', title: "CNC bo'limi", route: '/cnc', icon: 'Cog', group: "Ishlab chiqarish" },
  { key: 'milling', login: 'frezalash', password: 'freza2026', fullName: 'Nodir Xolmatov', title: "Frezalash bo'limi", route: '/frezalash', icon: 'Cog', group: "Ishlab chiqarish" },
  { key: 'quality', login: 'sifat', password: 'sifat2026', fullName: 'Zarina Yusupova', title: 'Sifat nazorati', route: '/sifat-nazorati', icon: 'ShieldCheck', group: 'Sifat nazorati' },
  { key: 'laboratory', login: 'laboratoriya', password: 'lab2026', fullName: 'Kamola Tosheva', title: 'Laboratoriya', route: '/laboratoriya', icon: 'TestTube', group: 'Sifat nazorati' },
  { key: 'cmm', login: 'olchash', password: 'cmm2026', fullName: 'Sherali Umarov', title: "O'lchash (CMM)", route: '/olchash', icon: 'Ruler', group: 'Sifat nazorati' },
  { key: 'warehouse', login: 'ombor', password: 'ombor2026', fullName: 'Gulnora Azimova', title: 'Ombor', route: '/ombor', icon: 'Warehouse', group: 'Logistika' },
  { key: 'procurement', login: 'xarid', password: 'xarid2026', fullName: 'Anvar Berdiyev', title: "Xarid bo'limi", route: '/xarid', icon: 'ShoppingCart', group: 'Logistika' },
  { key: 'sales', login: 'sotuv', password: 'sotuv2026', fullName: 'Madina Qosimova', title: "Sotuv bo'limi", route: '/sotuv', icon: 'Handshake', group: 'Logistika' },
];

export const ROLE_MAP: Record<RoleKey, RoleDefinition> = ROLE_DEFINITIONS.reduce(
  (acc, r) => ({ ...acc, [r.key]: r }),
  {} as Record<RoleKey, RoleDefinition>,
);
