import { supabase } from '../lib/supabase'
import type { Profile, Wallet, Transaction, Game, GameSpin, LiveRound, LiveRoundParticipant, LeaderboardStats, ChatMessage } from '../types'

// Profile services
export const profileService = {
  async getProfile(userId: string): Promise<Profile | null> {
    const { data, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', userId)
      .single()

    if (error) throw error
    return data
  },

  async updateProfile(userId: string, updates: Partial<Profile>): Promise<Profile> {
    const { data, error } = await supabase
      .from('profiles')
      .update(updates)
      .eq('id', userId)
      .select()
      .single()

    if (error) throw error
    return data
  },

  async uploadAvatar(userId: string, file: File): Promise<string> {
    // Delete old avatar if exists
    const { data: profile } = await this.getProfile(userId)
    if (profile?.avatar_url) {
      const oldPath = profile.avatar_url.split('/').pop()
      if (oldPath) {
        await supabase.storage.from('avatars').remove([oldPath])
      }
    }

    // Upload new avatar
    const fileExt = file.name.split('.').pop()
    const fileName = `${userId}-${Date.now()}.${fileExt}`
    const filePath = fileName

    const { error: uploadError } = await supabase.storage
      .from('avatars')
      .upload(filePath, file, {
        cacheControl: '3600',
        upsert: false,
      })

    if (uploadError) throw uploadError

    // Get public URL
    const {
      data: { publicUrl },
    } = supabase.storage.from('avatars').getPublicUrl(filePath)

    // Update profile with new avatar URL
    await this.updateProfile(userId, { avatar_url: publicUrl })

    return publicUrl
  },

  async deleteAvatar(userId: string): Promise<void> {
    const { data: profile } = await this.getProfile(userId)
    if (profile?.avatar_url) {
      const oldPath = profile.avatar_url.split('/').pop()
      if (oldPath) {
        await supabase.storage.from('avatars').remove([oldPath])
      }
      await this.updateProfile(userId, { avatar_url: null })
    }
  },
}

// Wallet services
export const walletService = {
  async getWallet(userId: string): Promise<Wallet | null> {
    const { data, error } = await supabase
      .from('wallets')
      .select('*')
      .eq('user_id', userId)
      .single()

    if (error) throw error
    return data
  },

  async updateWallet(userId: string, balance: number): Promise<Wallet> {
    const { data, error } = await supabase
      .from('wallets')
      .update({ balance, updated_at: new Date().toISOString() })
      .eq('user_id', userId)
      .select()
      .single()

    if (error) throw error
    return data
  },
}

// Transaction services
export const transactionService = {
  async getTransactions(userId: string): Promise<Transaction[]> {
    const { data, error } = await supabase
      .from('transactions')
      .select('*')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })

    if (error) throw error
    return data || []
  },

  async createTransaction(transaction: Omit<Transaction, 'id' | 'created_at'>): Promise<Transaction> {
    const { data, error } = await supabase
      .from('transactions')
      .insert(transaction)
      .select()
      .single()

    if (error) throw error
    return data
  },
}

// Game services
export const gameService = {
  async createGame(game: Omit<Game, 'id' | 'created_at' | 'completed_at'>): Promise<Game> {
    const { data, error } = await supabase
      .from('games')
      .insert(game)
      .select()
      .single()

    if (error) throw error
    return data
  },

  async getGame(gameId: string): Promise<Game | null> {
    const { data, error } = await supabase
      .from('games')
      .select('*')
      .eq('id', gameId)
      .single()

    if (error) throw error
    return data
  },

  async getUserGames(userId: string): Promise<Game[]> {
    const { data, error } = await supabase
      .from('games')
      .select('*')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })

    if (error) throw error
    return data || []
  },

  async updateGame(gameId: string, updates: Partial<Game>): Promise<Game> {
    const { data, error } = await supabase
      .from('games')
      .update(updates)
      .eq('id', gameId)
      .select()
      .single()

    if (error) throw error
    return data
  },
}

// Game Spin services
export const gameSpinService = {
  async createSpin(spin: Omit<GameSpin, 'id' | 'created_at'>): Promise<GameSpin> {
    const { data, error } = await supabase
      .from('game_spins')
      .insert(spin)
      .select()
      .single()

    if (error) throw error
    return data
  },

  async getGameSpins(gameId: string): Promise<GameSpin[]> {
    const { data, error } = await supabase
      .from('game_spins')
      .select('*')
      .eq('game_id', gameId)
      .order('spin_number', { ascending: true })

    if (error) throw error
    return data || []
  },
}

// Live Round services
export const liveRoundService = {
  async getCurrentRound(): Promise<LiveRound | null> {
    const { data, error } = await supabase
      .from('live_rounds')
      .select('*')
      .in('status', ['starting', 'spinning', 'result'])
      .order('created_at', { ascending: false })
      .limit(1)
      .single()

    if (error && error.code !== 'PGRST116') throw error
    return data
  },

  async getRound(roundId: string): Promise<LiveRound | null> {
    const { data, error } = await supabase
      .from('live_rounds')
      .select('*')
      .eq('id', roundId)
      .single()

    if (error) throw error
    return data
  },

  async updateRound(roundId: string, updates: Partial<LiveRound>): Promise<LiveRound> {
    const { data, error } = await supabase
      .from('live_rounds')
      .update(updates)
      .eq('id', roundId)
      .select()
      .single()

    if (error) throw error
    return data
  },
}

// Live Round Participant services
export const liveRoundParticipantService = {
  async joinRound(participant: Omit<LiveRoundParticipant, 'id' | 'joined_at'>): Promise<LiveRoundParticipant> {
    const { data, error } = await supabase
      .from('live_round_participants')
      .insert({ ...participant, joined_at: new Date().toISOString() })
      .select()
      .single()

    if (error) throw error
    return data
  },

  async getRoundParticipants(roundId: string): Promise<LiveRoundParticipant[]> {
    const { data, error } = await supabase
      .from('live_round_participants')
      .select('*')
      .eq('live_round_id', roundId)
      .order('joined_at', { ascending: true })

    if (error) throw error
    return data || []
  },

  async updateParticipant(participantId: string, updates: Partial<LiveRoundParticipant>): Promise<LiveRoundParticipant> {
    const { data, error } = await supabase
      .from('live_round_participants')
      .update(updates)
      .eq('id', participantId)
      .select()
      .single()

    if (error) throw error
    return data
  },
}

// Leaderboard services
export const leaderboardService = {
  async getLeaderboard(limit = 100): Promise<LeaderboardStats[]> {
    const { data, error } = await supabase
      .from('leaderboard_stats')
      .select('*')
      .order('highest_multiplier', { ascending: false })
      .limit(limit)

    if (error) throw error
    return data || []
  },

  async getUserStats(userId: string): Promise<LeaderboardStats | null> {
    const { data, error } = await supabase
      .from('leaderboard_stats')
      .select('*')
      .eq('user_id', userId)
      .single()

    if (error) throw error
    return data
  },
}

// Chat services
export const chatService = {
  async getMessages(roundId: string, limit = 50): Promise<ChatMessage[]> {
    const { data, error } = await supabase
      .from('chat_messages')
      .select('*')
      .eq('live_round_id', roundId)
      .order('created_at', { ascending: false })
      .limit(limit)

    if (error) throw error
    return (data || []).reverse()
  },

  async sendMessage(message: Omit<ChatMessage, 'id' | 'created_at'>): Promise<ChatMessage> {
    const { data, error } = await supabase
      .from('chat_messages')
      .insert(message)
      .select()
      .single()

    if (error) throw error
    return data
  },
}

