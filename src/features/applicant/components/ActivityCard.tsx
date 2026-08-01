export default function ActivityCard() {
  return (
    <div className="rounded-2xl bg-white p-6 shadow">
      <h2 className="mb-4 text-lg font-semibold">
        Aktivitas Terbaru
      </h2>

      <ul className="space-y-3 text-sm text-slate-600">
        <li>✓ Melamar Frontend Developer</li>
        <li>✓ Upload CV terbaru</li>
        <li>✓ Profil diperbarui</li>
      </ul>
    </div>
  );
}