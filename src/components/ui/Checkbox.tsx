import { forwardRef, type InputHTMLAttributes, type ReactNode } from 'react'

export interface CheckboxProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> {
  label?: ReactNode
  description?: ReactNode
}

const Checkbox = forwardRef<HTMLInputElement, CheckboxProps>(function Checkbox(
  { label, description, className = '', id, ...props },
  ref,
) {
  const checkboxId = id ?? `checkbox-${Math.random().toString(36).slice(2, 9)}`

  return (
    <label htmlFor={checkboxId} className="flex items-start gap-3 rounded-lg p-2">
      <input
        ref={ref}
        id={checkboxId}
        type="checkbox"
        className={`mt-0.5 h-4 w-4 rounded border-slate-300 text-sky-600 focus:ring-sky-500 ${className}`.trim()}
        {...props}
      />
      <span className="min-w-0">
        {label ? <span className="block text-sm font-medium text-slate-700 dark:text-slate-200">{label}</span> : null}
        {description ? <span className="mt-1 block text-sm text-slate-500 dark:text-slate-400">{description}</span> : null}
      </span>
    </label>
  )
})

export default Checkbox
