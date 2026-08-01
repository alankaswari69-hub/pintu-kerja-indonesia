import { type ReactNode } from 'react'

export interface DrawerProps {
  open: boolean
  side?: 'left' | 'right'
  children: ReactNode
  title?: ReactNode
}

function Drawer({ open, side = 'right', children, title }: DrawerProps) {
  if (!open) {
    return null
  }

  return (
    <div className="fixed inset-0 z-40 bg-slate-900/70" role="presentation">
      <div className={`fixed inset-y-0 ${side === 'left' ? 'left-0' : 'right-0'} w-full max-w-sm border-l border-slate-200 bg-white p-6 shadow-xl dark:border-slate-700 dark:bg-slate-900`} role="dialog" aria-modal="true" aria-label={typeof title === 'string' ? title : 'Drawer'}>
        {title ? <div className="mb-4 text-lg font-semibold text-slate-900 dark:text-slate-100">{title}</div> : null}
        <div className="text-sm text-slate-600 dark:text-slate-400">{children}</div>
      </div>
    </div>
  )
}

export default Drawer
