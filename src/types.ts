export type RoleKey =
  | 'admin'
  | 'director'
  | 'production_head'
  | 'planning'
  | 'technologist'
  | 'designer'
  | 'simulation'
  | 'pattern_shop'
  | 'sand_printing'
  | 'molding'
  | 'melting'
  | 'casting'
  | 'cleaning'
  | 'heat_treatment'
  | 'cnc'
  | 'milling'
  | 'quality'
  | 'laboratory'
  | 'cmm'
  | 'warehouse'
  | 'procurement'
  | 'sales';

export interface User {
  login: string;
  password: string;
  role: RoleKey;
  fullName: string;
  title: string;
  avatarInitials: string;
}

export type StageKey =
  | 'customer_order'
  | 'technical_drawing'
  | 'engineering_review'
  | 'recipe'
  | 'production_plan'
  | 'pattern_making'
  | 'simulation'
  | 'sand_printing'
  | 'molding'
  | 'melting'
  | 'casting'
  | 'cooling'
  | 'shakeout'
  | 'cleaning'
  | 'heat_treatment'
  | 'cnc'
  | 'measurement'
  | 'quality_control'
  | 'finished_goods'
  | 'warehouse_receipt'
  | 'shipped';

export interface WorkflowStage {
  key: StageKey;
  label: string;
  shortLabel: string;
  responsibleRole: RoleKey;
  icon: string;
}

export type OrderPriority = 'past' | 'normal' | 'high' | 'urgent';
export type OrderStatus = 'on_track' | 'delayed' | 'completed' | 'blocked';

export interface MaterialUsage {
  name: string;
  qty: number;
  unit: string;
}

export interface StageLogEntry {
  stageKey: StageKey;
  operator: string;
  startedAt: string;
  finishedAt: string;
  durationMin: number;
  materialsUsed: MaterialUsage[];
  cost: number;
  notes?: string;
}

export interface ProductionOrder {
  id: string;
  orderNumber: string;
  customer: string;
  partCode: string;
  partName: string;
  quantity: number;
  priority: OrderPriority;
  createdAt: string;
  deadline: string;
  currentStageIndex: number;
  status: OrderStatus;
  recipeId: string;
  totalCost: number;
  history: StageLogEntry[];
}

export interface Recipe {
  id: string;
  partCode: string;
  partName: string;
  sand: { type: string; qtyKg: number };
  resin: { type: string; qtyKg: number };
  catalyst: { type: string; qtyKg: number };
  acid: { type: string; qtyL: number };
  paint: { type: string; qtyL: number };
  glue: { type: string; qtyKg: number };
  metal: { alloy: string; qtyKg: number };
  core: { type: string; qty: number };
  estTimeHours: number;
  estCostUsd: number;
  operatorsRequired: number;
  scrapRateTarget: number;
}

export type EquipmentStatus = 'running' | 'idle' | 'maintenance' | 'stopped';

export interface Equipment {
  id: string;
  name: string;
  type: string;
  department: RoleKey;
  status: EquipmentStatus;
  utilization: number;
  currentOrderNumber?: string;
  tempC?: number;
}

export interface InventoryItem {
  id: string;
  name: string;
  category: string;
  unit: string;
  stock: number;
  minStock: number;
  qrCode: string;
  barcode: string;
  lastMovement: string;
  lastMovementType: 'in' | 'out';
}

export interface AiRecommendation {
  id: string;
  type: 'cost' | 'delay' | 'scrap' | 'material';
  title: string;
  detail: string;
  impact: string;
  confidence: number;
}
