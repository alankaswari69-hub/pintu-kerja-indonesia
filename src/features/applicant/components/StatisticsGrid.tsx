import { Briefcase, Bookmark, MessageSquare, CalendarDays } from "lucide-react";
import StatsCard from "./StatsCard";

export default function StatisticsGrid() {
  return (
    <div className="grid gap-6 md:grid-cols-2 xl:grid-cols-4">
      <StatsCard
        title="Lamaran"
        value="12"
        icon={Briefcase}
      />

      <StatsCard
        title="Lowongan Disimpan"
        value="8"
        icon={Bookmark}
      />

      <StatsCard
        title="Interview"
        value="3"
        icon={CalendarDays}
      />

      <StatsCard
        title="Pesan"
        value="5"
        icon={MessageSquare}
      />
    </div>
  );
}