import { type ReactNode } from 'react'

export interface BadgeProps {
  children: ReactNode
  tone?: 'primary' | 'secondary' | 'success' | 'warning' | 'danger'
  rounded?: boolean
}

const toneClasses: Record<NonNullable<BadgeProps['tone']>, string> = {
  primary: 'bg-sky-100 text-sky-700 dark:bg-sky-950 dark:text-sky-300',
  secondary: 'bg-slate-100 text-slate-700 dark:bg-slate-800 dark:text-slate-200',
  success: 'bg-green-100 text-green-700 dark:bg-green-950 dark:text-green-300',
  warning: 'bg-amber-100 text-amber-700 dark:bg-amber-950 dark:text-amber-300',
  danger: 'bg-red-100 text-red-700 dark:bg-red-950 dark:text-red-300',
}

function Badge({ children, tone = 'primary', rounded = false }: BadgeProps) {
  return (
    <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold ${rounded ? 'rounded-full' : 'rounded-md'} ${toneClasses[tone]}`.trim()}>
      {children}
    </span>
  )
}

export default Badge
