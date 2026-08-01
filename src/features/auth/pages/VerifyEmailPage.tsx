import { AuthLayout } from '../components/AuthLayout'

export function VerifyEmailPage() {
  return (
    <AuthLayout title="Verify your email" subtitle="Check your inbox and confirm your address to finish setup.">
      <div className="space-y-3 rounded-2xl border border-slate-800 bg-slate-950/70 p-5 text-sm text-slate-300">
        <p>We sent a confirmation link to your email.</p>
        <p>Once you verify it, you can sign in and continue using Pintu Kerja Indonesia.</p>
      </div>
    </AuthLayout>
  )
}
