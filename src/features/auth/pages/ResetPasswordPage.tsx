import { toast } from 'react-hot-toast'
import { useNavigate } from 'react-router-dom'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { AuthLayout } from '../components/AuthLayout'
import { resetPasswordSchema } from '../validation/auth.schema'
import { useAuth } from '../hooks/useAuth'
import type { ResetPasswordFormValues } from '../types/auth.types'

export function ResetPasswordPage() {
  const navigate = useNavigate()
  const { resetPassword, isLoading } = useAuth()

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<ResetPasswordFormValues>({
    resolver: zodResolver(resetPasswordSchema),
    defaultValues: { password: '', confirmPassword: '' },
  })

  const handleSubmitForm = async (values: ResetPasswordFormValues) => {
    try {
      await resetPassword(values.password)
      toast.success('Password was updated successfully.')
      navigate('/login')
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to update the password.'
      toast.error(message)
    }
  }

  return (
    <AuthLayout title="Set a new password" subtitle="Choose a strong password for your account.">
      <form className="space-y-5" onSubmit={handleSubmit(handleSubmitForm)}>
        <div className="space-y-2">
          <label className="text-sm font-medium text-slate-200" htmlFor="password">
            New password
          </label>
          <input
            id="password"
            type="password"
            autoComplete="new-password"
            className="w-full rounded-2xl border border-slate-700 bg-slate-950/70 px-4 py-3 text-sm text-slate-100 outline-none transition focus:border-sky-500"
            {...register('password')}
          />
          {errors.password ? <p className="text-sm text-rose-400">{errors.password.message}</p> : null}
        </div>

        <div className="space-y-2">
          <label className="text-sm font-medium text-slate-200" htmlFor="confirmPassword">
            Confirm password
          </label>
          <input
            id="confirmPassword"
            type="password"
            autoComplete="new-password"
            className="w-full rounded-2xl border border-slate-700 bg-slate-950/70 px-4 py-3 text-sm text-slate-100 outline-none transition focus:border-sky-500"
            {...register('confirmPassword')}
          />
          {errors.confirmPassword ? <p className="text-sm text-rose-400">{errors.confirmPassword.message}</p> : null}
        </div>

        <button
          type="submit"
          disabled={isLoading}
          className="w-full rounded-2xl bg-sky-600 px-4 py-3 text-sm font-semibold text-white transition hover:bg-sky-500 disabled:cursor-not-allowed disabled:opacity-60"
        >
          {isLoading ? 'Updating…' : 'Update password'}
        </button>
      </form>
    </AuthLayout>
  )
}
