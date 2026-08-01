export default function ProfileProgress() {
  return (
    <div className="rounded-2xl bg-white p-6 shadow">
      <h2 className="mb-4 text-lg font-semibold">
        Kelengkapan Profil
      </h2>

      <div className="h-3 rounded-full bg-slate-200">
        <div className="h-3 w-4/5 rounded-full bg-blue-600"></div>
      </div>

      <p className="mt-3 text-sm text-slate-600">
        80% selesai
      </p>
    </div>
  );
}