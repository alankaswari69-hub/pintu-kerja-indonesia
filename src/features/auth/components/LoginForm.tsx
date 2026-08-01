import { zodResolver } from '@hookform/resolvers/zod'
import { useForm } from 'react-hook-form'
import { Link } from 'react-router-dom'
import { loginSchema } from '../validation/auth.schema'
import type { LoginFormValues } from '../types/auth.types'

interface LoginFormProps {
  onSubmit: (values: LoginFormValues) => Promise<void>
  isSubmitting?: boolean
}

export function LoginForm({ onSubmit, isSubmitting = false }: LoginFormProps) {
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      email: '',
      password: '',
    },
  })

  return (
    <form className="space-y-5" onSubmit={handleSubmit(onSubmit)}>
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

      <div className="space-y-2">
        <label className="text-sm font-medium text-slate-200" htmlFor="password">
          Password
        </label>
        <input
          id="password"
          type="password"
          autoComplete="current-password"
          className="w-full rounded-2xl border border-slate-700 bg-slate-950/70 px-4 py-3 text-sm text-slate-100 outline-none transition focus:border-sky-500"
          {...register('password')}
        />
        {errors.password ? <p className="text-sm text-rose-400">{errors.password.message}</p> : null}
      </div>

      <button
        type="submit"
        disabled={isSubmitting}
        className="w-full rounded-2xl bg-sky-600 px-4 py-3 text-sm font-semibold text-white transition hover:bg-sky-500 disabled:cursor-not-allowed disabled:opacity-60"
      >
        {isSubmitting ? 'Signing in…' : 'Sign in'}
      </button>

      <div className="flex items-center justify-between text-sm text-slate-400">
        <Link className="transition hover:text-slate-200" to="/forgot-password">
          Forgot password?
        </Link>
        <Link className="transition hover:text-slate-200" to="/register/applicant">
          Create account
        </Link>
      </div>
    </form>
  )
}
