import { forwardRef, type InputHTMLAttributes, type ReactNode } from 'react'

export interface RadioProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> {
  label?: ReactNode
  description?: ReactNode
}

const Radio = forwardRef<HTMLInputElement, RadioProps>(function Radio(
  { label, description, className = '', id, ...props },
  ref,
) {
  const radioId = id ?? `radio-${Math.random().toString(36).slice(2, 9)}`

  return (
    <label htmlFor={radioId} className="flex items-start gap-3 rounded-lg p-2">
      <input
        ref={ref}
        id={radioId}
        type="radio"
        className={`mt-0.5 h-4 w-4 border-slate-300 text-sky-600 focus:ring-sky-500 ${className}`.trim()}
        {...props}
      />
      <span className="min-w-0">
        {label ? <span className="block text-sm font-medium text-slate-700 dark:text-slate-200">{label}</span> : null}
        {description ? <span className="mt-1 block text-sm text-slate-500 dark:text-slate-400">{description}</span> : null}
      </span>
    </label>
  )
})

export default Radio
