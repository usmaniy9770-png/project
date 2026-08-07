import type { Equipment } from '../types';

export const EQUIPMENT: Equipment[] = [
  { id: 'EQ-MLT-01', name: 'Induksion pech №1', type: 'Eritish pechi', department: 'melting', status: 'running', utilization: 92, currentOrderNumber: 'ORD-2026-0731', tempC: 1487 },
  { id: 'EQ-MLT-02', name: 'Induksion pech №2', type: 'Eritish pechi', department: 'melting', status: 'running', utilization: 78, currentOrderNumber: 'ORD-2026-0728', tempC: 1462 },
  { id: 'EQ-MLT-03', name: 'Induksion pech №3', type: 'Eritish pechi', department: 'melting', status: 'idle', utilization: 12, tempC: 320 },
  { id: 'EQ-MLD-01', name: 'Qoliplash liniyasi A', type: 'Avtomatik qoliplash liniyasi', department: 'molding', status: 'running', utilization: 88, currentOrderNumber: 'ORD-2026-0733' },
  { id: 'EQ-MLD-02', name: 'Qoliplash liniyasi B', type: 'Qo‘lda qoliplash stansiyasi', department: 'molding', status: 'running', utilization: 64, currentOrderNumber: 'ORD-2026-0725' },
  { id: 'EQ-CST-01', name: 'Quyish stansiyasi №1', type: 'Quyish stansiyasi', department: 'casting', status: 'running', utilization: 81, currentOrderNumber: 'ORD-2026-0731' },
  { id: 'EQ-CST-02', name: 'Quyish stansiyasi №2', type: 'Quyish stansiyasi', department: 'casting', status: 'stopped', utilization: 0 },
  { id: 'EQ-CLN-01', name: 'Drob-strulash kamerasi', type: 'Tozalash uskunasi', department: 'cleaning', status: 'running', utilization: 70, currentOrderNumber: 'ORD-2026-0719' },
  { id: 'EQ-HT-01', name: 'Termik pech №1', type: 'Issiqlik ishlovi pechi', department: 'heat_treatment', status: 'running', utilization: 95, currentOrderNumber: 'ORD-2026-0715', tempC: 860 },
  { id: 'EQ-HT-02', name: 'Termik pech №2', type: 'Issiqlik ishlovi pechi', department: 'heat_treatment', status: 'maintenance', utilization: 0 },
  { id: 'EQ-CNC-01', name: 'CNC markazi DMG-01', type: '5-o‘qli ishlov markazi', department: 'cnc', status: 'running', utilization: 89, currentOrderNumber: 'ORD-2026-0710' },
  { id: 'EQ-CNC-02', name: 'CNC markazi DMG-02', type: '5-o‘qli ishlov markazi', department: 'cnc', status: 'running', utilization: 74, currentOrderNumber: 'ORD-2026-0708' },
  { id: 'EQ-CNC-03', name: 'CNC markazi Haas-03', type: '3-o‘qli ishlov markazi', department: 'cnc', status: 'idle', utilization: 18 },
  { id: 'EQ-MLL-01', name: 'Frezalash markazi F-01', type: 'Frezalash mashinasi', department: 'milling', status: 'running', utilization: 66, currentOrderNumber: 'ORD-2026-0705' },
  { id: 'EQ-CMM-01', name: 'CMM o‘lchash mashinasi', type: 'Koordinat o‘lchash mashinasi', department: 'cmm', status: 'running', utilization: 55, currentOrderNumber: 'ORD-2026-0702' },
  { id: 'EQ-SP-01', name: '3D Qum printer S-Max', type: '3D qum bosma printeri', department: 'sand_printing', status: 'running', utilization: 83, currentOrderNumber: 'ORD-2026-0736' },
  { id: 'EQ-PS-01', name: 'CNC frezalash (model)', type: 'Model ishlov mashinasi', department: 'pattern_shop', status: 'idle', utilization: 21 },
];
