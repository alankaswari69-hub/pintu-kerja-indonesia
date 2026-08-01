import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom'
import RootLayout from '../layouts/RootLayout'
import HomePage from '../pages/HomePage'
import {
  AccountPage,
  ForgotPasswordPage,
  LoginPage,
  ProtectedRoute,
  RegisterApplicantPage,
  RegisterCompanyPage,
  ResetPasswordPage,
  UnauthorizedPage,
  VerifyEmailPage,
  RoleProtectedRoute,
} from '../features/auth'

function AppRouter() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<RootLayout />}>
          <Route path="/" element={<HomePage />} />
          <Route path="/login" element={<LoginPage />} />
          <Route path="/register/applicant" element={<RegisterApplicantPage />} />
          <Route path="/register/company" element={<RegisterCompanyPage />} />
          <Route path="/forgot-password" element={<ForgotPasswordPage />} />
          <Route path="/reset-password" element={<ResetPasswordPage />} />
          <Route path="/verify-email" element={<VerifyEmailPage />} />
          <Route path="/unauthorized" element={<UnauthorizedPage />} />
          <Route
            path="/account"
            element={
              <ProtectedRoute>
                <AccountPage />
              </ProtectedRoute>
            }
          />
          <Route
            path="/applicant/dashboard"
            element={
              <RoleProtectedRoute allowedRoles={['applicant']}>
                <div className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">
                  <div className="mx-auto max-w-3xl rounded-3xl border border-slate-800 bg-slate-900/80 p-8">
                    <p className="text-sm font-semibold uppercase tracking-[0.3em] text-sky-400">Applicant dashboard</p>
                    <h1 className="mt-4 text-3xl font-semibold">Welcome to your applicant workspace.</h1>
                  </div>
                </div>
              </RoleProtectedRoute>
            }
          />
          <Route
            path="/company/dashboard"
            element={
              <RoleProtectedRoute allowedRoles={['company']}>
                <div className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">
                  <div className="mx-auto max-w-3xl rounded-3xl border border-slate-800 bg-slate-900/80 p-8">
                    <p className="text-sm font-semibold uppercase tracking-[0.3em] text-sky-400">Company dashboard</p>
                    <h1 className="mt-4 text-3xl font-semibold">Welcome to your company workspace.</h1>
                  </div>
                </div>
              </RoleProtectedRoute>
            }
          />
          <Route
            path="/admin/dashboard"
            element={
              <RoleProtectedRoute allowedRoles={['admin']}>
                <div className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">
                  <div className="mx-auto max-w-3xl rounded-3xl border border-slate-800 bg-slate-900/80 p-8">
                    <p className="text-sm font-semibold uppercase tracking-[0.3em] text-sky-400">Admin dashboard</p>
                    <h1 className="mt-4 text-3xl font-semibold">Welcome to the admin workspace.</h1>
                  </div>
                </div>
              </RoleProtectedRoute>
            }
          />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Route>
      </Routes>
    </BrowserRouter>
  )
}

export default AppRouter
