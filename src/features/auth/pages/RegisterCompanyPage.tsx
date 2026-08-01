import { useNavigate } from 'react-router-dom'
import { toast } from 'react-hot-toast'
import { AuthLayout } from '../components/AuthLayout'
import { CompanyRegisterForm } from '../components/CompanyRegisterForm'
import { useAuth } from '../hooks/useAuth'
import type { CompanyRegisterFormValues } from '../types/auth.types'

export function RegisterCompanyPage() {
  const navigate = useNavigate()
  const { signUpCompany, isLoading } = useAuth()

  const handleSubmit = async (values: CompanyRegisterFormValues) => {
    try {
      await signUpCompany(values)
      toast.success('Company account created. Please verify your email address.')
      navigate('/verify-email')
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to create the account right now.'
      toast.error(message)
    }
  }

  return (
    <AuthLayout title="Create your company account" subtitle="Set up your hiring presence with a secure workspace.">
      <div className="space-y-4">
        <div className="space-y-1">
          <p className="text-sm font-semibold text-sky-400">Company registration</p>
          <p className="text-sm text-slate-400">Create your company account and begin posting opportunities.</p>
        </div>
        <CompanyRegisterForm onSubmit={handleSubmit} isSubmitting={isLoading} />
      </div>
    </AuthLayout>
  )
}
