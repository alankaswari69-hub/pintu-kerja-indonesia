import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import type { Session, User } from '@supabase/supabase-js'
import { getSupabaseClient } from '../../../lib/supabase'
import type { AuthContextValue, ApplicantRegisterFormValues, CompanyRegisterFormValues, AuthRole } from '../types/auth.types'
import {
  getProfileRole,
  recoverSessionFromUrl as recoverSessionFromUrlService,
  refreshSupabaseSession,
  requestPasswordReset,
  signInWithPassword,
  signOutUser,
  signUpApplicant as signUpApplicantService,
  signUpCompany as signUpCompanyService,
  updatePassword,
} from '../services/auth.service'

const AuthContext = createContext<AuthContextValue | undefined>(undefined)

export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null)
  const [user, setUser] = useState<User | null>(null)
  const [role, setRole] = useState<AuthRole>('guest')
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    let mounted = true
    const supabase = getSupabaseClient()

    async function initializeSession() {
      try {
        const response = await supabase.auth.getSession()
        const initialSession = response.data.session

        if (!mounted) {
          return
        }

        setSession(initialSession)
        setUser(initialSession?.user ?? null)

        if (initialSession?.user?.id) {
          const nextRole = await getProfileRole(initialSession.user.id)
          setRole(nextRole)
        } else {
          setRole('guest')
        }
      } catch (error) {
        console.error('Failed to initialize auth session', error)
      } finally {
        if (mounted) {
          setIsLoading(false)
        }
      }
    }

    void initializeSession()

    const { data } = supabase.auth.onAuthStateChange((event, nextSession) => {
      setSession(nextSession)
      setUser(nextSession?.user ?? null)

      if (nextSession?.user?.id) {
        void getProfileRole(nextSession.user.id).then(setRole).catch(() => setRole('guest'))
      } else {
        setRole('guest')
      }

      if (event === 'TOKEN_REFRESHED' || event === 'SIGNED_IN' || event === 'SIGNED_OUT') {
        setIsLoading(false)
      }
    })

    return () => {
      mounted = false
      data.subscription.unsubscribe()
    }
  }, [])

  const value = useMemo<AuthContextValue>(
    () => ({
      session,
      user,
      role,
      isAuthenticated: Boolean(session?.user),
      isLoading,
      signIn: async (email, password) => {
        setIsLoading(true)
        try {
          const data = await signInWithPassword(email, password)
          setSession(data.session)
          setUser(data.user)
          setRole(data.role)
          return data.role
        } finally {
          setIsLoading(false)
        }
      },
      signUpApplicant: async (values: ApplicantRegisterFormValues) => {
        setIsLoading(true)
        try {
          const data = await signUpApplicantService(values.email, values.password, values.fullName)
          setSession(data.session)
          setUser(data.user)
          setRole(data.role)
          return data.role
        } finally {
          setIsLoading(false)
        }
      },
      signUpCompany: async (values: CompanyRegisterFormValues) => {
        setIsLoading(true)
        try {
          const data = await signUpCompanyService(values.email, values.password, values.companyName)
          setSession(data.session)
          setUser(data.user)
          setRole(data.role)
          return data.role
        } finally {
          setIsLoading(false)
        }
      },
      signOut: async () => {
        setIsLoading(true)
        try {
          await signOutUser()
          setSession(null)
          setUser(null)
          setRole('guest')
        } finally {
          setIsLoading(false)
        }
      },
      forgotPassword: async (email) => {
        await requestPasswordReset(email)
      },
      resetPassword: async (password) => {
        await updatePassword(password)
      },
      refreshSession: async () => {
        const data = await refreshSupabaseSession()
        setSession(data.session)
        setUser(data.user)
      },
      recoverSessionFromUrl: async () => {
        await recoverSessionFromUrlService()
        const supabase = getSupabaseClient()
        const response = await supabase.auth.getSession()
        const recoveredSession = response.data.session
        setSession(recoveredSession)
        setUser(recoveredSession?.user ?? null)

        if (recoveredSession?.user?.id) {
          const nextRole = await getProfileRole(recoveredSession.user.id)
          setRole(nextRole)
        } else {
          setRole('guest')
        }
      },
    }),
    [isLoading, role, session, user],
  )

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth() {
  const context = useContext(AuthContext)

  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider')
  }

  return context
}
