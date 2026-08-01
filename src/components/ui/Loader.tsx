import Spinner from './Spinner'

function Loader({ label = 'Loading...' }: { label?: string }) {
  return (
    <div className="flex items-center justify-center gap-3 py-6 text-sm text-slate-600 dark:text-slate-400" role="status" aria-live="polite">
      <Spinner />
      <span>{label}</span>
    </div>
  )
}

export default Loader
