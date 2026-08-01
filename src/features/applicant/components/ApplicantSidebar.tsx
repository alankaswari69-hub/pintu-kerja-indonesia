import {
  Briefcase,
  FileText,
  LayoutDashboard,
  Bell,
  MessageSquare,
  User,
  Settings,
} from "lucide-react";
import { NavLink } from "react-router-dom";

const menus = [
  {
    title: "Dashboard",
    icon: LayoutDashboard,
    path: "/applicant",
  },
  {
    title: "Lowongan",
    icon: Briefcase,
    path: "/applicant/jobs",
  },
  {
    title: "Lamaran Saya",
    icon: FileText,
    path: "/applicant/applications",
  },
  {
    title: "CV Saya",
    icon: FileText,
    path: "/applicant/resume",
  },
  {
    title: "Pesan",
    icon: MessageSquare,
    path: "/applicant/messages",
  },
  {
    title: "Notifikasi",
    icon: Bell,
    path: "/applicant/notifications",
  },
  {
    title: "Profil",
    icon: User,
    path: "/applicant/profile",
  },
  {
    title: "Pengaturan",
    icon: Settings,
    path: "/applicant/settings",
  },
];

export default function ApplicantSidebar() {
  return (
    <aside className="flex h-screen w-64 flex-col border-r border-slate-200 bg-white">
      <div className="border-b border-slate-200 p-6">
        <h2 className="text-xl font-bold text-blue-600">
          Pintu Kerja Indonesia
        </h2>
        <p className="mt-1 text-sm text-slate-500">
          Applicant Panel
        </p>
      </div>

      <nav className="flex-1 p-4">
        <ul className="space-y-2">
          {menus.map((menu) => {
            const Icon = menu.icon;

            return (
              <li key={menu.path}>
                <NavLink
                  to={menu.path}
                  end={menu.path === "/applicant"}
                  className={({ isActive }) =>
                    `flex items-center gap-3 rounded-xl px-4 py-3 transition ${
                      isActive
                        ? "bg-blue-600 text-white"
                        : "text-slate-700 hover:bg-slate-100"
                    }`
                  }
                >
                  <Icon size={20} />
                  <span>{menu.title}</span>
                </NavLink>
              </li>
            );
          })}
        </ul>
      </nav>
    </aside>
  );
}