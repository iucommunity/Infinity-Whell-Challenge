import { useState, useEffect } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { useAuth } from '../store/AuthContext'
import { supabase } from '../lib/supabase'
import toast from 'react-hot-toast'

export function VerifyEmailPage() {
  const [isVerified, setIsVerified] = useState(false)
  const navigate = useNavigate()
  const { user } = useAuth()

  useEffect(() => {
    // Check if user is already verified
    if (user?.email_confirmed_at) {
      setIsVerified(true)
      return
    }

    // Supabase automatically processes hash fragments from email verification links
    // Check if we have a session (which means verification was successful)
    const checkVerification = async () => {
      const {
        data: { session },
      } = await supabase.auth.getSession()
      
      if (session?.user?.email_confirmed_at) {
        setIsVerified(true)
        toast.success('Email verified successfully!')
        setTimeout(() => {
          navigate('/')
        }, 2000)
      }
    }

    // Also listen for auth state changes (in case verification happens)
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((event, session) => {
      if (event === 'SIGNED_IN' && session?.user?.email_confirmed_at) {
        setIsVerified(true)
        toast.success('Email verified successfully!')
        setTimeout(() => {
          navigate('/')
        }, 2000)
      }
    })

    checkVerification()

    return () => {
      subscription.unsubscribe()
    }
  }, [user, navigate])

  const resendVerificationEmail = async () => {
    if (!user?.email) {
      toast.error('No email found')
      return
    }

    try {
      const { error } = await supabase.auth.resend({
        type: 'signup',
        email: user.email,
      })

      if (error) {
        toast.error(error.message)
      } else {
        toast.success('Verification email sent! Check your inbox.')
      }
    } catch (error) {
      const err = error instanceof Error ? error : new Error('An unexpected error occurred')
      toast.error(err.message)
    }
  }

  if (isVerified) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-gray-900 via-gray-800 to-gray-900 px-4">
        <div className="max-w-md w-full space-y-8 bg-gray-800 p-8 rounded-2xl shadow-2xl border border-gray-700 text-center">
          <div className="space-y-4">
            <div className="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-green-500/20">
              <svg
                className="h-6 w-6 text-green-400"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M5 13l4 4L19 7"
                />
              </svg>
            </div>
            <h2 className="text-2xl font-extrabold text-white">Email Verified!</h2>
            <p className="text-gray-400">
              Your email has been successfully verified. You can now access all features.
            </p>
            <div className="pt-4">
              <Link
                to="/"
                className="inline-block px-4 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors"
              >
                Go to Home
              </Link>
            </div>
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-gray-900 via-gray-800 to-gray-900 px-4">
      <div className="max-w-md w-full space-y-8 bg-gray-800 p-8 rounded-2xl shadow-2xl border border-gray-700 text-center">
        <div className="space-y-4">
          <div className="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-indigo-500/20">
            <svg
              className="h-6 w-6 text-indigo-400"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"
              />
            </svg>
          </div>
          <h2 className="text-2xl font-extrabold text-white">Verify your email</h2>
          <p className="text-gray-400">
            We sent a verification link to your email address. Please check your inbox and click
            the link to verify your account.
          </p>
          {user?.email && (
            <p className="text-sm text-gray-500">
              Email: <strong className="text-white">{user.email}</strong>
            </p>
          )}
          <div className="pt-4 space-y-2">
            <button
              onClick={resendVerificationEmail}
              className="w-full px-4 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors"
            >
              Resend verification email
            </button>
            <Link
              to="/login"
              className="block text-sm font-medium text-indigo-400 hover:text-indigo-300 transition-colors"
            >
              Back to login
            </Link>
          </div>
        </div>
      </div>
    </div>
  )
}

