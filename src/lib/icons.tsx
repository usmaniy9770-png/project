import {
  FileSignature, Ruler, ClipboardCheck, FlaskConical, CalendarClock, Shapes, Waves, Printer,
  Box, Flame, Droplets, Snowflake, Hammer, Sparkles, Thermometer, Cog, ShieldCheck, PackageCheck,
  Warehouse, Truck, Crown, Factory, TestTube, ShoppingCart, Handshake, type LucideProps,
} from 'lucide-react';
import type { ComponentType } from 'react';

const ICONS: Record<string, ComponentType<LucideProps>> = {
  FileSignature, Ruler, ClipboardCheck, FlaskConical, CalendarClock, Shapes, Waves, Printer,
  Box, Flame, Droplets, Snowflake, Hammer, Sparkles, Thermometer, Cog, ShieldCheck, PackageCheck,
  Warehouse, Truck, Crown, Factory, TestTube, ShoppingCart, Handshake,
};

export function DynamicIcon({ name, ...props }: { name: string } & LucideProps) {
  const Icon = ICONS[name] ?? Box;
  return <Icon {...props} />;
}
