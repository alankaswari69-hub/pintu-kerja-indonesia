import { toast } from 'react-hot-toast'
import { AuthLayout } from '../components/AuthLayout'
import { useAuth } from '../hooks/useAuth'
import type { ForgotPasswordFormValues } from '../types/auth.types'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { forgotPasswordSchema } from '../validation/auth.schema'

export function ForgotPasswordPage() {
  const { forgotPassword, isLoading } = useAuth()

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<ForgotPasswordFormValues>({
    resolver: zodResolver(forgotPasswordSchema),
    defaultValues: { email: '' },
  })

  const handleSubmitForm = async (values: ForgotPasswordFormValues) => {
    try {
      await forgotPassword(values.email)
      toast.success('Password reset instructions have been sent to your email.')
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to send reset instructions.'
      toast.error(message)
    }
  }

  return (
    <AuthLayout title="Reset your password" subtitle="Enter the email associated with your account.">
      <form className="space-y-5" onSubmit={handleSubmit(handleSubmitForm)}>
        <div className="space-y-2">
          <label className="text-sm font-medium text-slate-200" htmlFor="email">
            Email
          </label>
          <input
            id="email"
            type="email"
            autoComplete="email"
            className="w-full rounded-2xl border border-slate-700 bg-slate-950/70 px-4 py-3 text-sm text-slate-100 outline-none transition focus:border-sky-500"
            {...register('email')}
          />
          {errors.email ? <p className="text-sm text-rose-400">{errors.email.message}</p> : null}
        </div>

        <button
          type="submit"
          disabled={isLoading}
          className="w-full rounded-2xl bg-sky-600 px-4 py-3 text-sm font-semibold text-white transition hover:bg-sky-500 disabled:cursor-not-allowed disabled:opacity-60"
        >
          {isLoading ? 'Sending…' : 'Send reset email'}
        </button>
      </form>
    </AuthLayout>
  )
}
