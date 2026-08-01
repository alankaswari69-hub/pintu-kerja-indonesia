import { type HTMLAttributes, type ReactNode } from 'react'

export interface CardProps extends Omit<HTMLAttributes<HTMLElement>, 'title'> {
  children: ReactNode
  title?: ReactNode
  description?: ReactNode
}

function Card({ children, title, description, className = '', ...props }: CardProps) {
  return (
    <section className={`rounded-2xl border border-slate-200 bg-white p-6 shadow-sm dark:border-slate-700 dark:bg-slate-900 ${className}`.trim()} {...props}>
      {title ? <div className="mb-4">{typeof title === 'string' ? <h3 className="text-lg font-semibold text-slate-900 dark:text-slate-100">{title}</h3> : title}</div> : null}
      {description ? <p className="mb-4 text-sm text-slate-600 dark:text-slate-400">{description}</p> : null}
      {children}
    </section>
  )
}

export default Card
