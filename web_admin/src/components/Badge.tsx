import React from 'react';

export type BadgeTone =
  | 'teal'
  | 'green'
  | 'blue'
  | 'red'
  | 'amber'
  | 'purple'
  | 'slate';

const TONE_MAP: Record<BadgeTone, string> = {
  teal: 'bg-[#ccfbf1] text-[#0f766e]',
  green: 'bg-[#dcfce7] text-[#16a34a]',
  blue: 'bg-[#dbeafe] text-[#2563eb]',
  red: 'bg-[#fee2e2] text-[#dc2626]',
  amber: 'bg-[#fef3c7] text-[#d97706]',
  purple: 'bg-[#ede9fe] text-[#7c3aed]',
  slate: 'bg-[#f1f5f9] text-[#475569]',
};

interface BadgeProps {
  tone?: BadgeTone;
  children: React.ReactNode;
  className?: string;
}

export const Badge: React.FC<BadgeProps> = React.memo(
  ({ tone = 'slate', children, className = '' }) => {
    return (
      <span
        className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold whitespace-nowrap ${TONE_MAP[tone]} ${className}`}
      >
        {children}
      </span>
    );
  },
);

Badge.displayName = 'Badge';
