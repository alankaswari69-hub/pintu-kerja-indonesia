import { Bell } from 'lucide-react'
import { Avatar } from '../../../components/ui'

interface HeaderProps {
  title: string
  subtitle?: string
}

export function Header({ title, subtitle }: HeaderProps) {
  return (
    <header className="flex items-center justify-between rounded-3xl border border-slate-200 bg-white/90 px-5 py-4 shadow-sm">
      <div>
        <p className="text-sm font-semibold text-slate-900">{title}</p>
        {subtitle ? <p className="text-sm text-slate-500">{subtitle}</p> : null}
      </div>

      <div className="flex items-center gap-3">
        <button type="button" className="flex h-10 w-10 items-center justify-center rounded-full border border-slate-200 text-slate-600 transition hover:bg-slate-50">
          <Bell className="h-4 w-4" />
        </button>
        <div className="flex items-center gap-3 rounded-full border border-slate-200 px-2 py-2">
          <Avatar name="Ari Putra" size="sm" />
          <div className="hidden sm:block">
            <p className="text-sm font-semibold text-slate-900">Ari Putra</p>
            <p className="text-xs text-slate-500">Applicant</p>
          </div>
        </div>
      </div>
    </header>
  )
}
