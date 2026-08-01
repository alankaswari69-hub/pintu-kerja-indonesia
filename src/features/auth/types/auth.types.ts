import type { Session, User } from '@supabase/supabase-js'

export type AuthRole = 'guest' | 'applicant' | 'company' | 'admin'

export interface LoginFormValues {
  email: string
  password: string
}

export interface ApplicantRegisterFormValues {
  fullName: string
  email: string
  password: string
  confirmPassword: string
}

export interface CompanyRegisterFormValues {
  companyName: string
  email: string
  password: string
  confirmPassword: string
}

export interface ForgotPasswordFormValues {
  email: string
}

export interface ResetPasswordFormValues {
  password: string
  confirmPassword: string
}

export interface AuthContextValue {
  session: Session | null
  user: User | null
  role: AuthRole
  isAuthenticated: boolean
  isLoading: boolean
  signIn: (email: string, password: string) => Promise<AuthRole>
  signUpApplicant: (values: ApplicantRegisterFormValues) => Promise<AuthRole>
  signUpCompany: (values: CompanyRegisterFormValues) => Promise<AuthRole>
  signOut: () => Promise<void>
  forgotPassword: (email: string) => Promise<void>
  resetPassword: (password: string) => Promise<void>
  refreshSession: () => Promise<void>
  recoverSessionFromUrl: () => Promise<void>
}
