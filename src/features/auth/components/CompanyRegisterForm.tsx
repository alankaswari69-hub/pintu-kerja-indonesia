import { zodResolver } from '@hookform/resolvers/zod'
import { useForm } from 'react-hook-form'
import { Link } from 'react-router-dom'
import { companyRegisterSchema } from '../validation/auth.schema'
import type { CompanyRegisterFormValues } from '../types/auth.types'

interface CompanyRegisterFormProps {
  onSubmit: (values: CompanyRegisterFormValues) => Promise<void>
  isSubmitting?: boolean
}

export function CompanyRegisterForm({ onSubmit, isSubmitting = false }: CompanyRegisterFormProps) {
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<CompanyRegisterFormValues>({
    resolver: zodResolver(companyRegisterSchema),
    defaultValues: {
      companyName: '',
      email: '',
      password: '',
      confirmPassword: '',
    },
  })

  return (
    <form className="space-y-5" onSubmit={handleSubmit(onSubmit)}>
      <div className="space-y-2">
        <label className="text-sm font-medium text-slate-200" htmlFor="companyName">
          Company name
        </label>
        <input
          id="companyName"
          type="text"
          autoComplete="organization"
          className="w-full rounded-2xl border border-slate-700 bg-slate-950/70 px-4 py-3 text-sm text-slate-100 outline-none transition focus:border-sky-500"
          {...register('companyName')}
        />
        {errors.companyName ? <p className="text-sm text-rose-400">{errors.companyName.message}</p> : null}
      </div>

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
        disabled={isSubmitting}
        className="w-full rounded-2xl bg-sky-600 px-4 py-3 text-sm font-semibold text-white transition hover:bg-sky-500 disabled:cursor-not-allowed disabled:opacity-60"
      >
        {isSubmitting ? 'Creating account…' : 'Create company account'}
      </button>

      <p className="text-center text-sm text-slate-400">
        Already have an account?{' '}
        <Link className="font-medium text-sky-400 transition hover:text-sky-300" to="/login">
          Sign in
        </Link>
      </p>
    </form>
  )
}
