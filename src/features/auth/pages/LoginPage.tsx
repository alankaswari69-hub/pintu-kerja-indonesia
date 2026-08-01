import { useNavigate } from 'react-router-dom'
import { toast } from 'react-hot-toast'
import { AuthLayout } from '../components/AuthLayout'
import { LoginForm } from '../components/LoginForm'
import { useAuth } from '../hooks/useAuth'
import type { LoginFormValues } from '../types/auth.types'

export function LoginPage() {
  const navigate = useNavigate()
  const { signIn, isLoading } = useAuth()

  const handleSubmit = async (values: LoginFormValues) => {
    try {
      const role = await signIn(values.email, values.password)
      toast.success('Signed in successfully.')

      if (role === 'applicant') {
        navigate('/applicant/dashboard')
        return
      }

      if (role === 'company') {
        navigate('/company/dashboard')
        return
      }

      if (role === 'admin') {
        navigate('/admin/dashboard')
        return
      }

      navigate('/account')
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to sign in right now.'
      toast.error(message)
    }
  }

  return (
    <AuthLayout title="Welcome back" subtitle="Sign in to continue to your secure workspace.">
      <div className="space-y-4">
        <div className="space-y-1">
          <p className="text-sm font-semibold text-sky-400">Sign in</p>
          <p className="text-sm text-slate-400">Use your Supabase-authenticated account to continue.</p>
        </div>
        <LoginForm onSubmit={handleSubmit} isSubmitting={isLoading} />
      </div>
    </AuthLayout>
  )
}
