import { forwardRef, type InputHTMLAttributes } from 'react'

export interface SwitchProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> {
  label?: string
}

const Switch = forwardRef<HTMLInputElement, SwitchProps>(function Switch(
  { label, className = '', id, ...props },
  ref,
) {
  const switchId = id ?? `switch-${Math.random().toString(36).slice(2, 9)}`

  return (
    <label htmlFor={switchId} className="flex items-center gap-3">
      <span className="relative inline-flex h-6 w-11 items-center rounded-full bg-slate-300 transition dark:bg-slate-700">
        <input
          ref={ref}
          id={switchId}
          type="checkbox"
          className="peer sr-only"
          {...props}
        />
        <span className="pointer-events-none absolute left-1 h-4 w-4 rounded-full bg-white shadow transition peer-checked:translate-x-5 dark:bg-slate-100" />
      </span>
      {label ? <span className="text-sm font-medium text-slate-700 dark:text-slate-200">{label}</span> : null}
      <span className={className} />
    </label>
  )
})

export default Switch
