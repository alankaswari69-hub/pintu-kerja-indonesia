import { Bell, CircleUser, Search } from "lucide-react";

export default function ApplicantHeader() {
  return (
    <header className="flex h-16 items-center justify-between border-b border-slate-200 bg-white px-6">
      <div className="flex items-center gap-6">
        <h1 className="text-xl font-bold text-blue-600">
          Pintu Kerja Indonesia
        </h1>

        <div className="hidden md:flex items-center gap-2 rounded-lg border border-slate-300 px-3 py-2">
          <Search size={18} className="text-slate-500" />
          <input
            type="text"
            placeholder="Cari lowongan..."
            className="w-64 border-none bg-transparent outline-none"
          />
        </div>
      </div>

      <div className="flex items-center gap-5">
        <button className="relative">
          <Bell size={22} />
          <span className="absolute -right-1 -top-1 h-2 w-2 rounded-full bg-red-500"></span>
        </button>

        <button>
          <CircleUser size={28} />
        </button>
      </div>
    </header>
  );
}