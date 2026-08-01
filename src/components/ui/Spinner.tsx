function Spinner({ className = '' }: { className?: string }) {
  return (
    <div
      aria-label="Loading"
      role="status"
      className={`inline-block h-5 w-5 animate-spin rounded-full border-2 border-slate-300 border-t-sky-600 ${className}`.trim()}
    />
  )
}

export default Spinner
