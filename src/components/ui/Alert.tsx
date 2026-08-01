import { type ReactNode } from 'react'

export interface AlertProps {
  children: ReactNode
  tone?: 'info' | 'success' | 'warning' | 'danger'
}

const toneClasses: Record<NonNullable<AlertProps['tone']>, string> = {
  info: 'border-sky-200 bg-sky-50 text-sky-800 dark:border-sky-900 dark:bg-sky-950/50 dark:text-sky-300',
  success: 'border-green-200 bg-green-50 text-green-800 dark:border-green-900 dark:bg-green-950/50 dark:text-green-300',
  warning: 'border-amber-200 bg-amber-50 text-amber-800 dark:border-amber-900 dark:bg-amber-950/50 dark:text-amber-300',
  danger: 'border-red-200 bg-red-50 text-red-800 dark:border-red-900 dark:bg-red-950/50 dark:text-red-300',
}

function Alert({ children, tone = 'info' }: AlertProps) {
  return <div className={`rounded-xl border px-4 py-3 text-sm ${toneClasses[tone]}`.trim()}>{children}</div>
}

export default Alert
