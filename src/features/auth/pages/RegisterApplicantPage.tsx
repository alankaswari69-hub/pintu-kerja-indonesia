import { useNavigate } from 'react-router-dom'
import { toast } from 'react-hot-toast'
import { AuthLayout } from '../components/AuthLayout'
import { ApplicantRegisterForm } from '../components/ApplicantRegisterForm'
import { useAuth } from '../hooks/useAuth'
import type { ApplicantRegisterFormValues } from '../types/auth.types'

export function RegisterApplicantPage() {
  const navigate = useNavigate()
  const { signUpApplicant, isLoading } = useAuth()

  const handleSubmit = async (values: ApplicantRegisterFormValues) => {
    try {
      await signUpApplicant(values)
      toast.success('Applicant account created. Please verify your email address.')
      navigate('/verify-email')
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to create the account right now.'
      toast.error(message)
    }
  }

  return (
    <AuthLayout title="Create your applicant account" subtitle="Start your job search journey with a secure profile.">
      <div className="space-y-4">
        <div className="space-y-1">
          <p className="text-sm font-semibold text-sky-400">Applicant registration</p>
          <p className="text-sm text-slate-400">Create your account and begin exploring opportunities.</p>
        </div>
        <ApplicantRegisterForm onSubmit={handleSubmit} isSubmitting={isLoading} />
      </div>
    </AuthLayout>
  )
}
