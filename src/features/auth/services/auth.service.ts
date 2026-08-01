import { getSupabaseClient } from '../../../lib/supabase'
import type { AuthRole } from '../types/auth.types'

function toFriendlyAuthError(error: unknown, fallbackMessage: string): Error {
  if (error instanceof Error) {
    const message = error.message.toLowerCase()

    if (message.includes('invalid login credentials') || message.includes('email or password')) {
      return new Error('The email or password you entered is incorrect.')
    }

    if (message.includes('user already registered') || message.includes('already exists')) {
      return new Error('An account with this email already exists.')
    }

    if (message.includes('password') && message.includes('weak')) {
      return new Error('Please choose a stronger password.')
    }

    if (message.includes('email') && message.includes('confirm')) {
      return new Error('Please confirm your email address before signing in.')
    }

    return new Error(error.message)
  }

  return new Error(fallbackMessage)
}

async function ensureProfile(userId: string, role: AuthRole, fullName?: string): Promise<void> {
  const supabase = getSupabaseClient()

  const { error } = await supabase.from('profiles').upsert(
    {
      id: userId,
      role,
      full_name: fullName ?? null,
    },
    { onConflict: 'id' },
  )

  if (error) {
    throw error
  }
}

async function ensureApplicantRecord(userId: string): Promise<void> {
  const supabase = getSupabaseClient()

  const { error } = await supabase.from('applicants').insert({ profile_id: userId })

  if (error) {
    throw error
  }
}

async function ensureCompanyRecord(userId: string): Promise<void> {
  const supabase = getSupabaseClient()

  const { error } = await supabase.from('companies').insert({ profile_id: userId, name: 'Pending company setup', slug: `company-${userId.slice(0, 8)}` })

  if (error) {
    throw error
  }
}

export async function getProfileRole(userId: string): Promise<AuthRole> {
  const supabase = getSupabaseClient()
  const { data, error } = await supabase.from('profiles').select('role').eq('id', userId).maybeSingle()

  if (error) {
    throw error
  }

  return (data?.role as AuthRole | null) ?? 'guest'
}

export async function signInWithPassword(email: string, password: string) {
  const supabase = getSupabaseClient()
  const { data, error } = await supabase.auth.signInWithPassword({ email, password })

  if (error) {
    throw toFriendlyAuthError(error, 'Unable to sign in right now. Please try again.')
  }

  const role = data.user?.id ? await getProfileRole(data.user.id) : 'guest'

  return { ...data, role }
}

export async function signUpApplicant(email: string, password: string, fullName: string) {
  const supabase = getSupabaseClient()
  const redirectUrl = `${window.location.origin}/verify-email`
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: {
      emailRedirectTo: redirectUrl,
      data: {
        role: 'applicant',
      },
    },
  })

  if (error) {
    throw toFriendlyAuthError(error, 'We could not create your applicant account.')
  }

  const userId = data.user?.id

  if (!userId) {
    throw new Error('We could not create your account. Please try again.')
  }

  try {
    await ensureProfile(userId, 'applicant', fullName)
    await ensureApplicantRecord(userId)
  } catch (error) {
    await supabase.from('profiles').delete().eq('id', userId)
    throw toFriendlyAuthError(error, 'We could not complete your applicant registration.')
  }

  return { ...data, role: 'applicant' as const }
}

export async function signUpCompany(email: string, password: string, companyName: string) {
  const supabase = getSupabaseClient()
  const redirectUrl = `${window.location.origin}/verify-email`
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: {
      emailRedirectTo: redirectUrl,
      data: {
        role: 'company',
      },
    },
  })

  if (error) {
    throw toFriendlyAuthError(error, 'We could not create your company account.')
  }

  const userId = data.user?.id

  if (!userId) {
    throw new Error('We could not create your account. Please try again.')
  }

  try {
    await ensureProfile(userId, 'company', companyName)
    await ensureCompanyRecord(userId)
  } catch (error) {
    await supabase.from('profiles').delete().eq('id', userId)
    throw toFriendlyAuthError(error, 'We could not complete your company registration.')
  }

  return { ...data, role: 'company' as const }
}

export async function signOutUser() {
  const supabase = getSupabaseClient()
  const { error } = await supabase.auth.signOut()

  if (error) {
    throw toFriendlyAuthError(error, 'We could not sign you out right now.')
  }
}

export async function requestPasswordReset(email: string) {
  const supabase = getSupabaseClient()
  const redirectUrl = `${window.location.origin}/reset-password`
  const { error } = await supabase.auth.resetPasswordForEmail(email, { redirectTo: redirectUrl })

  if (error) {
    throw toFriendlyAuthError(error, 'We could not send the reset email right now.')
  }
}

export async function updatePassword(password: string) {
  const supabase = getSupabaseClient()
  const { error } = await supabase.auth.updateUser({ password })

  if (error) {
    throw toFriendlyAuthError(error, 'We could not update your password right now.')
  }
}

export async function refreshSupabaseSession() {
  const supabase = getSupabaseClient()
  const { data, error } = await supabase.auth.refreshSession()

  if (error) {
    throw toFriendlyAuthError(error, 'We could not refresh your session.')
  }

  return data
}

export async function recoverSessionFromUrl() {
  if (typeof window === 'undefined') {
    return
  }

  const params = new URLSearchParams(window.location.search)
  const code = params.get('code')

  if (!code) {
    return
  }

  const supabase = getSupabaseClient()
  const { error } = await supabase.auth.exchangeCodeForSession(code)

  if (error) {
    throw toFriendlyAuthError(error, 'We could not restore your session.')
  }
}
