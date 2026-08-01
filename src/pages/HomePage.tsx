function HomePage() {
  return (
    <main className="flex min-h-screen items-center justify-center px-6 py-16">
      <section className="w-full max-w-4xl rounded-3xl border border-slate-200 bg-white p-8 shadow-sm sm:p-12">
        <p className="mb-4 text-sm font-semibold uppercase tracking-[0.3em] text-sky-600">
          Pintu Kerja Indonesia
        </p>
        <h1 className="text-4xl font-semibold tracking-tight text-slate-900 sm:text-5xl">
          Build opportunities with a scalable digital foundation.
        </h1>
        <p className="mt-6 max-w-2xl text-lg leading-8 text-slate-600">
          This project now uses Tailwind CSS through the official Vite plugin and a clean
          React Router structure for future feature growth.
        </p>
      </section>
    </main>
  )
}

export default HomePage
