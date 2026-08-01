import { type ReactNode } from 'react'

export interface ToastProps {
  children: ReactNode
  tone?: 'info' | 'success' | 'warning' | 'danger'
}

const toneClasses: Record<NonNullable<ToastProps['tone']>, string> = {
  info: 'border-sky-200 bg-sky-600 text-white',
  success: 'border-green-200 bg-green-600 text-white',
  warning: 'border-amber-200 bg-amber-600 text-white',
  danger: 'border-red-200 bg-red-600 text-white',
}

function Toast({ children, tone = 'info' }: ToastProps) {
  return <div className={`rounded-lg border px-4 py-3 text-sm shadow-lg ${toneClasses[tone]}`.trim()}>{children}</div>
}

export default Toast
