import { Link } from 'react-router-dom'

export function UnauthorizedPage() {
  return (
    <main className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">
      <div className="mx-auto max-w-2xl rounded-3xl border border-slate-800 bg-slate-900/80 p-8 shadow-2xl shadow-black/20">
        <p className="text-sm font-semibold uppercase tracking-[0.3em] text-amber-400">Access denied</p>
        <h1 className="mt-4 text-3xl font-semibold">You do not have permission to view this page.</h1>
        <p className="mt-4 text-slate-400">
          Your account role does not match the access requirements for this area.
        </p>
        <div className="mt-8 flex flex-wrap gap-3">
          <Link className="rounded-2xl bg-sky-600 px-4 py-3 text-sm font-semibold text-white transition hover:bg-sky-500" to="/login">
            Go to sign in
          </Link>
          <Link className="rounded-2xl border border-slate-700 px-4 py-3 text-sm font-semibold text-slate-200 transition hover:border-slate-500" to="/">
            Return home
          </Link>
        </div>
      </div>
    </main>
  )
}
