import type { WorkflowStage } from '../types';

export const WORKFLOW_STAGES: WorkflowStage[] = [
  { key: 'customer_order', label: "Mijoz buyurtmasi", shortLabel: 'Buyurtma', responsibleRole: 'sales', icon: 'FileSignature' },
  { key: 'technical_drawing', label: 'Texnik chizma', shortLabel: 'Chizma', responsibleRole: 'designer', icon: 'Ruler' },
  { key: 'engineering_review', label: 'Muhandis tekshiruvi', shortLabel: 'Tekshiruv', responsibleRole: 'technologist', icon: 'ClipboardCheck' },
  { key: 'recipe', label: 'Recipe yaratish', shortLabel: 'Recipe', responsibleRole: 'technologist', icon: 'FlaskConical' },
  { key: 'production_plan', label: 'Ishlab chiqarish rejasi', shortLabel: 'Reja', responsibleRole: 'planning', icon: 'CalendarClock' },
  { key: 'pattern_making', label: 'Model tayyorlash', shortLabel: 'Model', responsibleRole: 'pattern_shop', icon: 'Shapes' },
  { key: 'simulation', label: 'Simulyatsiya', shortLabel: 'Simulyatsiya', responsibleRole: 'simulation', icon: 'Waves' },
  { key: 'sand_printing', label: "3D Qum Bosma / Model ishlab chiqarish", shortLabel: '3D Bosma', responsibleRole: 'sand_printing', icon: 'Printer' },
  { key: 'molding', label: 'Qoliplash', shortLabel: 'Qoliplash', responsibleRole: 'molding', icon: 'Box' },
  { key: 'melting', label: 'Metall eritish', shortLabel: 'Eritish', responsibleRole: 'melting', icon: 'Flame' },
  { key: 'casting', label: 'Quyish', shortLabel: 'Quyish', responsibleRole: 'casting', icon: 'Droplets' },
  { key: 'cooling', label: 'Sovitish', shortLabel: 'Sovitish', responsibleRole: 'casting', icon: 'Snowflake' },
  { key: 'shakeout', label: "Qolipdan ajratish", shortLabel: 'Ajratish', responsibleRole: 'cleaning', icon: 'Hammer' },
  { key: 'cleaning', label: 'Tozalash', shortLabel: 'Tozalash', responsibleRole: 'cleaning', icon: 'Sparkles' },
  { key: 'heat_treatment', label: 'Issiqlik ishlovi', shortLabel: 'Termik', responsibleRole: 'heat_treatment', icon: 'Thermometer' },
  { key: 'cnc', label: 'CNC ishlov', shortLabel: 'CNC', responsibleRole: 'cnc', icon: 'Cog' },
  { key: 'measurement', label: "O'lchash (CMM)", shortLabel: "O'lchash", responsibleRole: 'cmm', icon: 'Ruler' },
  { key: 'quality_control', label: 'Sifat nazorati', shortLabel: 'QC', responsibleRole: 'quality', icon: 'ShieldCheck' },
  { key: 'finished_goods', label: 'Tayyor mahsulot', shortLabel: 'Tayyor', responsibleRole: 'quality', icon: 'PackageCheck' },
  { key: 'warehouse_receipt', label: 'Omborga qabul', shortLabel: 'Ombor', responsibleRole: 'warehouse', icon: 'Warehouse' },
  { key: 'shipped', label: 'Mijozga jo\'natish', shortLabel: "Jo'natish", responsibleRole: 'sales', icon: 'Truck' },
];

export function stageIndex(key: string): number {
  return WORKFLOW_STAGES.findIndex((s) => s.key === key);
}
