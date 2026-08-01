import { type ReactNode } from 'react'

export interface ModalProps {
  open: boolean
  title?: ReactNode
  children: ReactNode
  footer?: ReactNode
  onClose?: () => void
}

function Modal({ open, title, children, footer }: ModalProps) {
  if (!open) {
    return null
  }

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/70 px-4 py-6" role="presentation">
      <div className="w-full max-w-lg rounded-2xl border border-slate-200 bg-white p-6 shadow-xl dark:border-slate-700 dark:bg-slate-900" role="dialog" aria-modal="true" aria-label={typeof title === 'string' ? title : 'Dialog'}>
        {title ? <div className="mb-4 text-lg font-semibold text-slate-900 dark:text-slate-100">{title}</div> : null}
        <div className="text-sm text-slate-600 dark:text-slate-400">{children}</div>
        {footer ? <div className="mt-6 flex justify-end gap-3">{footer}</div> : null}
      </div>
    </div>
  )
}

export default Modal
