import { Briefcase, MapPin } from "lucide-react";

const jobs = [
  {
    company: "PT Shopee Express",
    title: "Koordinator Lapangan",
    location: "Bekasi",
  },
  {
    company: "PT Tokopedia",
    title: "Admin Warehouse",
    location: "Jakarta",
  },
  {
    company: "PT Astra International",
    title: "Staff Operasional",
    location: "Karawang",
  },
];

export default function RecentJobsCard() {
  return (
    <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
      <h2 className="mb-5 text-lg font-bold text-slate-900">
        Lowongan Terbaru
      </h2>

      <div className="space-y-4">
        {jobs.map((job, index) => (
          <div
            key={index}
            className="flex items-start justify-between rounded-xl border border-slate-100 p-4 hover:bg-slate-50"
          >
            <div>
              <h3 className="font-semibold">{job.title}</h3>

              <p className="text-sm text-slate-500">
                {job.company}
              </p>

              <div className="mt-2 flex items-center gap-2 text-sm text-slate-500">
                <MapPin size={15} />
                {job.location}
              </div>
            </div>

            <div className="rounded-xl bg-blue-100 p-3 text-blue-600">
              <Briefcase size={20} />
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}