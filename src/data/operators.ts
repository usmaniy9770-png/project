import type { RoleKey } from '../types';

export const OPERATOR_POOL: Partial<Record<RoleKey, string[]>> = {
  sales: ['Madina Qosimova', 'Jamshid Neʻmatov'],
  designer: ['Dilnoza Rashidova', 'Shoxrux Berdiyev'],
  technologist: ['Jasur Toshev', 'Nilufar Xakimova'],
  planning: ['Malika Karimova', 'Umid Gʻaniyev'],
  pattern_shop: ['Rustam Ergashev', 'Alisher Yunusov'],
  simulation: ['Otabek Qodirov', 'Xurshid Alimov'],
  sand_printing: ['Aziz Murodov', 'Botir Nazarov'],
  molding: ['Sherzod Islomov', 'Farhod Qurbonov', 'Akmal Tursunov'],
  melting: ['Bekzod Rahimov', 'Gʻayrat Sodiqov'],
  casting: ['Ulug’bek Sattorov', 'Jahongir Mirzayev'],
  cleaning: ['Sanjar Yoldoshev', 'Bobur Xolikov'],
  heat_treatment: ['Davron Nurmatov', 'Elyor Shukurov'],
  cnc: ['Ilhom Saidov', 'Sardor Moʻminov'],
  milling: ['Nodir Xolmatov', 'Ravshan Ibragimov'],
  quality: ['Zarina Yusupova', 'Kamila Nosirova'],
  laboratory: ['Kamola Tosheva', 'Diyora Rasulova'],
  cmm: ['Sherali Umarov', 'Fazliddin Egamov'],
  warehouse: ['Gulnora Azimova', 'Shahzod Yoqubov'],
  procurement: ['Anvar Berdiyev', 'Laylo Sharipova'],
};

export function pickOperator(role: RoleKey, seed: number): string {
  const pool = OPERATOR_POOL[role] ?? ['Operator'];
  return pool[seed % pool.length];
}
