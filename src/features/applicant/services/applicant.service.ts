export async function getApplicantDashboard() {
  return {
    stats: {
      applications: 12,
      savedJobs: 8,
      interviews: 3,
      messages: 5,
    },

    recentJobs: [
      {
        id: 1,
        title: "Frontend Developer",
        company: "PT Shopee Indonesia",
        location: "Jakarta",
      },
      {
        id: 2,
        title: "Backend Developer",
        company: "Tokopedia",
        location: "Bandung",
      },
      {
        id: 3,
        title: "UI UX Designer",
        company: "Traveloka",
        location: "Yogyakarta",
      },
    ],

    profileProgress: 85,
  };
}