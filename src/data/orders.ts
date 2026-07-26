import type { OrderPriority, OrderStatus, ProductionOrder, StageLogEntry } from '../types';
import { WORKFLOW_STAGES } from './workflowStages';
import { getRecipe } from './recipes';
import { pickOperator } from './operators';

function mulberry32(seed: number) {
  let a = seed;
  return function () {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function hashString(s: string): number {
  let h = 0;
  for (let i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) | 0;
  return Math.abs(h);
}

interface SeedOrderInput {
  orderNumber: string;
  customer: string;
  recipeId: string;
  quantity: number;
  priority: OrderPriority;
  createdAt: string;
  deadline: string;
  currentStageIndex: number;
  status: OrderStatus;
}

function buildHistory(input: SeedOrderInput): StageLogEntry[] {
  const recipe = getRecipe(input.recipeId);
  if (!recipe) return [];
  const rng = mulberry32(hashString(input.orderNumber));
  const history: StageLogEntry[] = [];
  const start = new Date(input.createdAt).getTime();
  let cursor = start;

  for (let i = 0; i < input.currentStageIndex; i++) {
    const stage = WORKFLOW_STAGES[i];
    const durationMin = Math.round(45 + rng() * 220);
    const startedAt = new Date(cursor);
    const finishedAt = new Date(cursor + durationMin * 60000);
    cursor = finishedAt.getTime() + Math.round(rng() * 90) * 60000;

    const materialsUsed = [];
    let cost = Math.round(recipe.estCostUsd * (0.02 + rng() * 0.06));

    if (stage.key === 'molding') {
      materialsUsed.push(
        { name: recipe.sand.type, qty: Math.round(recipe.sand.qtyKg * input.quantity * (0.9 + rng() * 0.2)), unit: 'kg' },
        { name: recipe.resin.type, qty: Math.round(recipe.resin.qtyKg * input.quantity * (0.9 + rng() * 0.2) * 10) / 10, unit: 'kg' },
        { name: recipe.catalyst.type, qty: Math.round(recipe.catalyst.qtyKg * input.quantity * (0.9 + rng() * 0.2) * 10) / 10, unit: 'kg' },
      );
      cost = Math.round(recipe.estCostUsd * 0.22);
    }
    if (stage.key === 'melting') {
      materialsUsed.push({ name: recipe.metal.alloy, qty: Math.round(recipe.metal.qtyKg * input.quantity * (0.95 + rng() * 0.1)), unit: 'kg' });
      cost = Math.round(recipe.estCostUsd * 0.38);
    }
    if (stage.key === 'casting') {
      materialsUsed.push({ name: recipe.paint.type, qty: Math.round(recipe.paint.qtyL * input.quantity * 10) / 10, unit: 'L' });
      cost = Math.round(recipe.estCostUsd * 0.08);
    }
    if (stage.key === 'cleaning') cost = Math.round(recipe.estCostUsd * 0.05);
    if (stage.key === 'cnc' || stage.key === 'heat_treatment') cost = Math.round(recipe.estCostUsd * 0.12);

    history.push({
      stageKey: stage.key,
      operator: pickOperator(stage.responsibleRole, Math.floor(rng() * 10)),
      startedAt: startedAt.toISOString(),
      finishedAt: finishedAt.toISOString(),
      durationMin,
      materialsUsed,
      cost,
    });
  }

  return history;
}

function buildOrder(input: SeedOrderInput): ProductionOrder {
  const history = buildHistory(input);
  const totalCost = history.reduce((sum, h) => sum + h.cost, 0);
  return {
    id: input.orderNumber,
    orderNumber: input.orderNumber,
    customer: input.customer,
    partCode: getRecipe(input.recipeId)?.partCode ?? '',
    partName: getRecipe(input.recipeId)?.partName ?? '',
    quantity: input.quantity,
    priority: input.priority,
    createdAt: input.createdAt,
    deadline: input.deadline,
    currentStageIndex: input.currentStageIndex,
    status: input.status,
    recipeId: input.recipeId,
    totalCost,
    history,
  };
}

const SEED_INPUTS: SeedOrderInput[] = [
  { orderNumber: 'ORD-2026-0736', customer: 'AGMK Konstruksiya', recipeId: 'REC-5540', quantity: 12, priority: 'high', createdAt: '2026-07-24T08:00:00Z', deadline: '2026-08-02T00:00:00Z', currentStageIndex: 7, status: 'on_track' },
  { orderNumber: 'ORD-2026-0733', customer: 'Uzmetkombinat', recipeId: 'REC-4102', quantity: 24, priority: 'urgent', createdAt: '2026-07-22T06:30:00Z', deadline: '2026-07-29T00:00:00Z', currentStageIndex: 8, status: 'delayed' },
  { orderNumber: 'ORD-2026-0731', customer: 'NavoiyMashzavod', recipeId: 'REC-9012', quantity: 6, priority: 'high', createdAt: '2026-07-20T07:15:00Z', deadline: '2026-08-01T00:00:00Z', currentStageIndex: 9, status: 'on_track' },
  { orderNumber: 'ORD-2026-0728', customer: 'Almalyk GMK', recipeId: 'REC-2210', quantity: 40, priority: 'normal', createdAt: '2026-07-19T09:00:00Z', deadline: '2026-07-30T00:00:00Z', currentStageIndex: 9, status: 'on_track' },
  { orderNumber: 'ORD-2026-0725', customer: 'TashTemirYoʻl Servis', recipeId: 'REC-7701', quantity: 60, priority: 'normal', createdAt: '2026-07-18T08:30:00Z', deadline: '2026-07-28T00:00:00Z', currentStageIndex: 8, status: 'delayed' },
  { orderNumber: 'ORD-2026-0722', customer: 'Fargʻona Neftgaz', recipeId: 'REC-3305', quantity: 80, priority: 'normal', createdAt: '2026-07-17T08:00:00Z', deadline: '2026-07-27T00:00:00Z', currentStageIndex: 10, status: 'on_track' },
  { orderNumber: 'ORD-2026-0719', customer: 'Qizilqum Sement', recipeId: 'REC-4102', quantity: 18, priority: 'high', createdAt: '2026-07-15T07:00:00Z', deadline: '2026-07-27T00:00:00Z', currentStageIndex: 13, status: 'on_track' },
  { orderNumber: 'ORD-2026-0715', customer: 'Uzbekistan Temir Yoʻllari', recipeId: 'REC-2210', quantity: 30, priority: 'urgent', createdAt: '2026-07-12T06:00:00Z', deadline: '2026-07-26T00:00:00Z', currentStageIndex: 14, status: 'delayed' },
  { orderNumber: 'ORD-2026-0710', customer: 'AGMK Konstruksiya', recipeId: 'REC-5540', quantity: 10, priority: 'high', createdAt: '2026-07-10T06:30:00Z', deadline: '2026-07-25T00:00:00Z', currentStageIndex: 15, status: 'delayed' },
  { orderNumber: 'ORD-2026-0708', customer: 'NavoiyMashzavod', recipeId: 'REC-9012', quantity: 4, priority: 'high', createdAt: '2026-07-08T06:00:00Z', deadline: '2026-07-28T00:00:00Z', currentStageIndex: 15, status: 'on_track' },
  { orderNumber: 'ORD-2026-0705', customer: 'Almalyk GMK', recipeId: 'REC-2210', quantity: 50, priority: 'normal', createdAt: '2026-07-06T07:00:00Z', deadline: '2026-07-24T00:00:00Z', currentStageIndex: 16, status: 'delayed' },
  { orderNumber: 'ORD-2026-0702', customer: 'Uzmetkombinat', recipeId: 'REC-4102', quantity: 20, priority: 'normal', createdAt: '2026-07-03T06:00:00Z', deadline: '2026-07-23T00:00:00Z', currentStageIndex: 17, status: 'on_track' },
  { orderNumber: 'ORD-2026-0698', customer: 'Qizilqum Sement', recipeId: 'REC-3305', quantity: 70, priority: 'normal', createdAt: '2026-06-30T06:00:00Z', deadline: '2026-07-20T00:00:00Z', currentStageIndex: 18, status: 'on_track' },
  { orderNumber: 'ORD-2026-0690', customer: 'Fargʻona Neftgaz', recipeId: 'REC-7701', quantity: 100, priority: 'normal', createdAt: '2026-06-25T06:00:00Z', deadline: '2026-07-15T00:00:00Z', currentStageIndex: 21, status: 'completed' },
  { orderNumber: 'ORD-2026-0685', customer: 'TashTemirYoʻl Servis', recipeId: 'REC-2210', quantity: 45, priority: 'normal', createdAt: '2026-06-20T06:00:00Z', deadline: '2026-07-10T00:00:00Z', currentStageIndex: 21, status: 'completed' },
  { orderNumber: 'ORD-2026-0680', customer: 'AGMK Konstruksiya', recipeId: 'REC-5540', quantity: 8, priority: 'urgent', createdAt: '2026-06-18T06:00:00Z', deadline: '2026-07-08T00:00:00Z', currentStageIndex: 21, status: 'completed' },
];

export const ORDERS: ProductionOrder[] = SEED_INPUTS.map(buildOrder);

export const CUSTOMERS = Array.from(new Set(SEED_INPUTS.map((i) => i.customer)));

const allFinishTimes = ORDERS.flatMap((o) => o.history.map((h) => new Date(h.finishedAt).getTime()));
export const LATEST_ACTIVITY_AT = new Date(allFinishTimes.length ? Math.max(...allFinishTimes) : Date.now());
