import clsx from 'clsx';
import type { ButtonHTMLAttributes } from 'react';

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'ghost' | 'danger';
  size?: 'sm' | 'md';
}

export function Button({ variant = 'primary', size = 'md', className, ...rest }: ButtonProps) {
  const base = 'inline-flex items-center justify-center gap-2 rounded-xl font-medium transition-all duration-200 disabled:opacity-40 disabled:cursor-not-allowed active:scale-[0.98]';
  const sizes = { sm: 'px-3 py-1.5 text-xs', md: 'px-4 py-2.5 text-sm' };
  const variants = {
    primary: 'bg-accent-600 hover:bg-accent-500 text-white shadow-[0_4px_20px_-4px_rgba(47,126,240,0.6)]',
    secondary: 'bg-ink-700/60 hover:bg-ink-600/60 text-ink-100 border border-ink-600/60',
    ghost: 'hover:bg-ink-700/40 text-ink-200',
    danger: 'bg-rose-600/90 hover:bg-rose-500 text-white',
  };
  return <button className={clsx(base, sizes[size], variants[variant], className)} {...rest} />;
}
