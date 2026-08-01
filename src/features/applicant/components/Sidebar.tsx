import { Home, UserCircle2, FileText, Bookmark, Briefcase, Bell, Settings, LogOut, Sparkles } from 'lucide-react'
import { Button } from '../../../components/ui'

const menuItems = [
  { label: 'Dashboard', icon: Home, active: true },
  { label: 'My Profile', icon: UserCircle2 },
  { label: 'Resume', icon: FileText },
  { label: 'Saved Jobs', icon: Bookmark },
  { label: 'Applications', icon: Briefcase },
  { label: 'Notifications', icon: Bell },
  { label: 'Settings', icon: Settings },
]

interface SidebarProps {
  mobile?: boolean
}

export function Sidebar({ mobile = false }: SidebarProps) {
  return (
    <aside className={`flex h-full flex-col justify-between rounded-3xl border border-slate-200 bg-white/90 p-5 shadow-sm ${mobile ? 'w-full' : 'w-72'}`}>
      <div className="space-y-6">
        <div className="flex items-center gap-3">
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-sky-600 text-white">
            <Sparkles className="h-5 w-5" />
          </div>
          <div>
            <p className="text-sm font-semibold text-slate-900">Applicant Hub</p>
            <p className="text-xs text-slate-500">Career workspace</p>
          </div>
        </div>

        <nav className="space-y-1">
          {menuItems.map(({ label, icon: Icon, active }) => (
            <button
              key={label}
              type="button"
              className={`flex w-full items-center gap-3 rounded-2xl px-3 py-3 text-left text-sm font-medium transition ${active ? 'bg-sky-50 text-sky-700' : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900'}`}
            >
              <Icon className="h-4 w-4" />
              <span>{label}</span>
            </button>
          ))}
        </nav>
      </div>

      <Button variant="outline" leftIcon={<LogOut className="h-4 w-4" />} className="justify-start">
        Logout
      </Button>
    </aside>
  )
}
