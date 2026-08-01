import type { ReactNode } from "react";
import ApplicantHeader from "../components/ApplicantHeader";
import ApplicantSidebar from "../components/ApplicantSidebar";

type ApplicantLayoutProps = {
  children: ReactNode;
};

export default function ApplicantLayout({
  children,
}: ApplicantLayoutProps) {
  return (
    <div className="flex min-h-screen bg-slate-100">
      {/* Sidebar */}
      <ApplicantSidebar />

      {/* Main Area */}
      <div className="flex flex-1 flex-col">
        <ApplicantHeader />

        <main className="flex-1 overflow-auto p-6">
          {children}
        </main>
      </div>
    </div>
  );
}