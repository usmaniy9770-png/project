import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import type { Equipment, InventoryItem, ProductionOrder, StageLogEntry } from '../types';
import { ORDERS } from '../data/orders';
import { EQUIPMENT } from '../data/equipment';
import { INVENTORY } from '../data/inventory';
import { WORKFLOW_STAGES } from '../data/workflowStages';
import { getRecipe } from '../data/recipes';

interface FactoryState {
  orders: ProductionOrder[];
  equipment: Equipment[];
  inventory: InventoryItem[];
  lastTick: number;
  completeStage: (orderId: string, operator: string, notes?: string) => void;
  tickSimulation: () => void;
  resetDemo: () => void;
}

function buildStageCost(orderId: string, stageIndex: number): number {
  const order = ORDERS.find((o) => o.id === orderId);
  if (!order) return 0;
  const recipe = getRecipe(order.recipeId);
  if (!recipe) return 0;
  const key = WORKFLOW_STAGES[stageIndex].key;
  const shares: Record<string, number> = {
    molding: 0.22,
    melting: 0.38,
    casting: 0.08,
    cleaning: 0.05,
    cnc: 0.12,
    heat_treatment: 0.12,
  };
  return Math.round(recipe.estCostUsd * (shares[key] ?? 0.03));
}

export const useFactoryStore = create<FactoryState>()(
  persist(
    (set) => ({
      orders: ORDERS,
      equipment: EQUIPMENT,
      inventory: INVENTORY,
      lastTick: Date.now(),

      completeStage: (orderId, operator, notes) => {
        set((state) => {
          const orders = state.orders.map((order) => {
            if (order.id !== orderId) return order;
            const stage = WORKFLOW_STAGES[order.currentStageIndex];
            if (!stage) return order;
            const startedAt = order.history.at(-1)?.finishedAt ?? order.createdAt;
            const finishedAt = new Date().toISOString();
            const durationMin = Math.max(1, Math.round((new Date(finishedAt).getTime() - new Date(startedAt).getTime()) / 60000));
            const cost = buildStageCost(orderId, order.currentStageIndex);
            const entry: StageLogEntry = {
              stageKey: stage.key,
              operator,
              startedAt,
              finishedAt,
              durationMin,
              materialsUsed: [],
              cost,
              notes,
            };
            const nextIndex = Math.min(order.currentStageIndex + 1, WORKFLOW_STAGES.length);
            const isComplete = nextIndex >= WORKFLOW_STAGES.length;
            return {
              ...order,
              currentStageIndex: nextIndex,
              status: isComplete ? 'completed' : order.status === 'blocked' ? 'on_track' : order.status,
              totalCost: order.totalCost + cost,
              history: [...order.history, entry],
            } as ProductionOrder;
          });
          return { orders };
        });
      },

      tickSimulation: () => {
        set((state) => ({
          lastTick: Date.now(),
          equipment: state.equipment.map((eq) => {
            if (eq.status !== 'running') return eq;
            const delta = Math.round((Math.random() - 0.5) * 6);
            const utilization = Math.min(99, Math.max(35, eq.utilization + delta));
            const tempC = eq.tempC ? Math.round(eq.tempC + (Math.random() - 0.5) * 8) : undefined;
            return { ...eq, utilization, tempC };
          }),
        }));
      },

      resetDemo: () => set({ orders: ORDERS, equipment: EQUIPMENT, inventory: INVENTORY }),
    }),
    { name: 'foundry-factory-state', version: 3 },
  ),
);

export function selectOrdersAtStage(orders: ProductionOrder[], stageKey: string) {
  const idx = WORKFLOW_STAGES.findIndex((s) => s.key === stageKey);
  return orders.filter((o) => o.currentStageIndex === idx && o.status !== 'completed');
}

export function selectDelayedOrders(orders: ProductionOrder[]) {
  return orders.filter((o) => o.status === 'delayed' || o.status === 'blocked');
}

export function selectActiveOrders(orders: ProductionOrder[]) {
  return orders.filter((o) => o.status !== 'completed');
}
