import { createContext, useContext, useEffect, useState, ReactNode } from 'react'
import { supabase } from '../lib/supabase'
import { useAuth } from './AuthContext'
import type { Wallet, Transaction } from '../types'

interface WalletContextType {
  wallet: Wallet | null
  transactions: Transaction[]
  loading: boolean
  refreshWallet: () => Promise<void>
  refreshTransactions: () => Promise<void>
}

const WalletContext = createContext<WalletContextType | undefined>(undefined)

export function WalletProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth()
  const [wallet, setWallet] = useState<Wallet | null>(null)
  const [transactions, setTransactions] = useState<Transaction[]>([])
  const [loading, setLoading] = useState(true)

  const loadWallet = async () => {
    if (!user) {
      setWallet(null)
      setLoading(false)
      return
    }

    try {
      const { data, error } = await supabase
        .from('wallets')
        .select('*')
        .eq('user_id', user.id)
        .single()

      if (error) throw error
      setWallet(data)
    } catch (error) {
      console.error('Error loading wallet:', error)
      setWallet(null)
    } finally {
      setLoading(false)
    }
  }

  const loadTransactions = async () => {
    if (!user) {
      setTransactions([])
      return
    }

    try {
      const { data, error } = await supabase
        .from('transactions')
        .select('*')
        .eq('user_id', user.id)
        .order('created_at', { ascending: false })
        .limit(50)

      if (error) throw error
      setTransactions(data || [])
    } catch (error) {
      console.error('Error loading transactions:', error)
      setTransactions([])
    }
  }

  useEffect(() => {
    if (user) {
      loadWallet()
      loadTransactions()
    } else {
      setWallet(null)
      setTransactions([])
      setLoading(false)
    }
  }, [user])

  const refreshWallet = async () => {
    await loadWallet()
  }

  const refreshTransactions = async () => {
    await loadTransactions()
  }

  return (
    <WalletContext.Provider
      value={{
        wallet,
        transactions,
        loading,
        refreshWallet,
        refreshTransactions,
      }}
    >
      {children}
    </WalletContext.Provider>
  )
}

export function useWallet() {
  const context = useContext(WalletContext)
  if (context === undefined) {
    throw new Error('useWallet must be used within a WalletProvider')
  }
  return context
}

