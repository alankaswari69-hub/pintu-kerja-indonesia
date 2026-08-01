import { useNavigate } from 'react-router-dom'
import { toast } from 'react-hot-toast'
import { useAuth } from '../hooks/useAuth'

export function AccountPage() {
  const navigate = useNavigate()
  const { user, signOut, isLoading } = useAuth()

  const handleSignOut = async () => {
    try {
      await signOut()
      toast.success('Signed out.')
      navigate('/login')
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to sign out right now.'
      toast.error(message)
    }
  }

  return (
    <main className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">
      <div className="mx-auto max-w-3xl rounded-3xl border border-slate-800 bg-slate-900/80 p-8 shadow-2xl shadow-black/20">
        <p className="text-sm font-semibold uppercase tracking-[0.3em] text-sky-400">Authenticated access</p>
        <h1 className="mt-4 text-3xl font-semibold">Welcome back</h1>
        <p className="mt-4 text-slate-400">
          You are now signed in as {user?.email ?? 'an authenticated user'}.
        </p>
        <button
          type="button"
          disabled={isLoading}
          onClick={handleSignOut}
          className="mt-8 rounded-2xl bg-sky-600 px-4 py-3 text-sm font-semibold text-white transition hover:bg-sky-500 disabled:cursor-not-allowed disabled:opacity-60"
        >
          {isLoading ? 'Signing out…' : 'Sign out'}
        </button>
      </div>
    </main>
  )
}
