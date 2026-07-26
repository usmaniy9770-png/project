import type { InventoryItem } from '../types';

export const INVENTORY: InventoryItem[] = [
  { id: 'INV-001', name: 'Kvarts qumi (Silica) 0.2-0.4mm', category: 'Qum', unit: 'kg', stock: 18400, minStock: 8000, qrCode: 'QR-INV-001', barcode: '4780012340017', lastMovement: '2026-07-26 07:40', lastMovementType: 'in' },
  { id: 'INV-002', name: 'Zirkon qumi (aniqlik quyish)', category: 'Qum', unit: 'kg', stock: 2100, minStock: 2500, qrCode: 'QR-INV-002', barcode: '4780012340024', lastMovement: '2026-07-25 15:12', lastMovementType: 'out' },
  { id: 'INV-003', name: 'Furan smolasi', category: 'Smola', unit: 'kg', stock: 640, minStock: 500, qrCode: 'QR-INV-003', barcode: '4780012340031', lastMovement: '2026-07-26 09:05', lastMovementType: 'out' },
  { id: 'INV-004', name: 'Fenol smolasi', category: 'Smola', unit: 'kg', stock: 210, minStock: 300, qrCode: 'QR-INV-004', barcode: '4780012340048', lastMovement: '2026-07-24 11:22', lastMovementType: 'out' },
  { id: 'INV-005', name: 'Paratoluolsulfon kislota katalizatori', category: 'Katalizator', unit: 'kg', stock: 88, minStock: 100, qrCode: 'QR-INV-005', barcode: '4780012340055', lastMovement: '2026-07-26 08:15', lastMovementType: 'out' },
  { id: 'INV-006', name: 'Amin katalizatori', category: 'Katalizator', unit: 'kg', stock: 54, minStock: 60, qrCode: 'QR-INV-006', barcode: '4780012340062', lastMovement: '2026-07-23 13:44', lastMovementType: 'out' },
  { id: 'INV-007', name: 'Fosfor kislotasi (aktivator)', category: 'Kislota', unit: 'L', stock: 145, minStock: 100, qrCode: 'QR-INV-007', barcode: '4780012340079', lastMovement: '2026-07-25 10:02', lastMovementType: 'in' },
  { id: 'INV-008', name: 'Xlorid kislota (tozalash)', category: 'Kislota', unit: 'L', stock: 76, minStock: 80, qrCode: 'QR-INV-008', barcode: '4780012340086', lastMovement: '2026-07-22 09:30', lastMovementType: 'out' },
  { id: 'INV-009', name: 'Sirkoniy asosli qolip bo‘yog‘i', category: "Bo'yoq", unit: 'L', stock: 320, minStock: 200, qrCode: 'QR-INV-009', barcode: '4780012340093', lastMovement: '2026-07-26 06:50', lastMovementType: 'in' },
  { id: 'INV-010', name: 'Grafit asosli qolip bo‘yog‘i', category: "Bo'yoq", unit: 'L', stock: 118, minStock: 150, qrCode: 'QR-INV-010', barcode: '4780012340109', lastMovement: '2026-07-25 17:18', lastMovementType: 'out' },
  { id: 'INV-011', name: 'Yadro yelimi (core paste)', category: 'Yelim', unit: 'kg', stock: 42, minStock: 50, qrCode: 'QR-INV-011', barcode: '4780012340116', lastMovement: '2026-07-24 14:05', lastMovementType: 'out' },
  { id: 'INV-012', name: 'Chugun SCh20', category: 'Metall', unit: 'kg', stock: 24800, minStock: 10000, qrCode: 'QR-INV-012', barcode: '4780012340123', lastMovement: '2026-07-26 07:00', lastMovementType: 'in' },
  { id: 'INV-013', name: 'Po‘lat 45L', category: 'Metall', unit: 'kg', stock: 9600, minStock: 8000, qrCode: 'QR-INV-013', barcode: '4780012340130', lastMovement: '2026-07-25 19:40', lastMovementType: 'out' },
  { id: 'INV-014', name: 'Alyuminiy AK12', category: 'Metall', unit: 'kg', stock: 3200, minStock: 4000, qrCode: 'QR-INV-014', barcode: '4780012340147', lastMovement: '2026-07-23 08:55', lastMovementType: 'out' },
  { id: 'INV-015', name: 'Bronza BrO5', category: 'Metall', unit: 'kg', stock: 1450, minStock: 1500, qrCode: 'QR-INV-015', barcode: '4780012340154', lastMovement: '2026-07-21 12:12', lastMovementType: 'out' },
];
