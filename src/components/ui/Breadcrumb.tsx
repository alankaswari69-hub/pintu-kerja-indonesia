import { type ReactNode } from 'react'

export interface BreadcrumbProps {
  items: Array<{ label: ReactNode; href?: string }>
}

function Breadcrumb({ items }: BreadcrumbProps) {
  return (
    <nav aria-label="Breadcrumb" className="flex items-center gap-2 text-sm text-slate-600 dark:text-slate-400">
      {items.map((item, index) => (
        <div key={index} className="flex items-center gap-2">
          {index > 0 ? <span aria-hidden="true">/</span> : null}
          {item.href ? (
            <a href={item.href} className="hover:text-sky-600">
              {item.label}
            </a>
          ) : (
            <span className="font-medium text-slate-900 dark:text-slate-100">{item.label}</span>
          )}
        </div>
      ))}
    </nav>
  )
}

export default Breadcrumb
