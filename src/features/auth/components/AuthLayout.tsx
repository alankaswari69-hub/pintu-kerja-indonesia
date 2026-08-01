import { Navigate } from 'react-router-dom'
import { useAuth } from '../hooks/useAuth'
import type { AuthRole } from '../types/auth.types'

interface AuthLayoutProps {
  title: string
  subtitle?: string
  children: React.ReactNode
}

export function AuthLayout({ title, subtitle, children }: AuthLayoutProps) {
  return (
    <div className="min-h-screen bg-slate-950 px-4 py-12 text-slate-100 sm:px-6 lg:px-8">
      <div className="mx-auto flex max-w-6xl flex-col gap-8 lg:flex-row lg:items-center">
        <div className="max-w-xl flex-1 space-y-4">
          <p className="text-sm font-semibold uppercase tracking-[0.3em] text-sky-400">Pintu Kerja Indonesia</p>
          <h1 className="text-4xl font-semibold tracking-tight sm:text-5xl">{title}</h1>
          {subtitle ? <p className="text-lg text-slate-300">{subtitle}</p> : null}
        </div>

        <div className="w-full max-w-md rounded-3xl border border-slate-800 bg-slate-900/80 p-8 shadow-2xl shadow-black/20 backdrop-blur">
          {children}
        </div>
      </div>
    </div>
  )
}

export function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, isLoading } = useAuth()

  if (isLoading) {
    return <div className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">Loading your session…</div>
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />
  }

  return <>{children}</>
}

export function RoleProtectedRoute({ children, allowedRoles }: { children: React.ReactNode; allowedRoles: AuthRole[] }) {
  const { role, isAuthenticated, isLoading } = useAuth()

  if (isLoading) {
    return <div className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">Loading your session…</div>
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />
  }

  if (!allowedRoles.includes(role)) {
    return <Navigate to="/unauthorized" replace />
  }

  return <>{children}</>
}
