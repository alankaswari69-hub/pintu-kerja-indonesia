import ApplicantLayout from "../layouts/ApplicantLayout";

import DashboardBanner from "../components/DashboardBanner";
import StatisticsGrid from "../components/StatisticsGrid";
import RecentJobsCard from "../components/RecentJobsCard";
import ProfileProgress from "../components/ProfileProgress";
import ActivityCard from "../components/ActivityCard";
import QuickActions from "../components/QuickActions";

export default function DashboardPage() {
  return (
    <ApplicantLayout>
      <DashboardBanner />

      <StatisticsGrid />

      <div className="grid gap-6 lg:grid-cols-3">
        <div className="lg:col-span-2">
          <RecentJobsCard />
        </div>

        <ProfileProgress />
      </div>

      <div className="grid gap-6 lg:grid-cols-2">
        <ActivityCard />

        <QuickActions />
      </div>
    </ApplicantLayout>
  );
}