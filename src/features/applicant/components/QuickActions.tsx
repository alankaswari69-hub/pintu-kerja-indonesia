export default function QuickActions() {
  return (
    <div className="rounded-2xl bg-white p-6 shadow">
      <h2 className="mb-4 text-lg font-semibold">
        Aksi Cepat
      </h2>

      <div className="flex flex-col gap-3">
        <button className="rounded-lg bg-blue-600 px-4 py-2 text-white">
          Cari Lowongan
        </button>

        <button className="rounded-lg border px-4 py-2">
          Edit Profil
        </button>

        <button className="rounded-lg border px-4 py-2">
          Upload CV
        </button>
      </div>
    </div>
  );
}