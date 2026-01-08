// User and Profile types
export interface Profile {
  id: string
  email: string
  username: string
  avatar_url: string | null
  created_at: string
  updated_at: string
}

// Wallet types
export interface Wallet {
  id: string
  user_id: string
  balance: number
  currency: string
  created_at: string
  updated_at: string
}

export type TransactionType = 'deposit' | 'withdrawal' | 'bet' | 'win'

export interface Transaction {
  id: string
  user_id: string
  type: TransactionType
  amount: number
  description: string
  created_at: string
}

// Game types
export interface Game {
  id: string
  user_id: string
  bet_amount: number
  final_amount: number | null
  highest_multiplier: number
  spins_count: number
  cashed_out: boolean
  bust: boolean
  is_live_round: boolean
  live_round_id: string | null
  created_at: string
  completed_at: string | null
}

export interface GameSpin {
  id: string
  game_id: string
  spin_number: number
  multiplier: number | null
  is_bust: boolean
  result_amount: number
  created_at: string
}

// Live Round types
export type LiveRoundStatus = 'starting' | 'spinning' | 'result' | 'ended'

export interface LiveRound {
  id: string
  status: LiveRoundStatus
  current_spin_number: number
  current_multiplier: number | null
  current_result: Record<string, unknown> | null
  scheduled_start: string
  started_at: string | null
  ended_at: string | null
  created_at: string
}

export interface LiveRoundParticipant {
  id: string
  live_round_id: string
  user_id: string
  bet_amount: number
  current_amount: number
  cashed_out: boolean
  cashed_out_at: string | null
  bust: boolean
  joined_at: string
}

// Leaderboard types
export interface LeaderboardStats {
  id: string
  user_id: string
  highest_multiplier: number
  longest_streak: number
  total_winnings: number
  total_games: number
  total_spins: number
  updated_at: string
}

// Chat types
export interface ChatMessage {
  id: string
  live_round_id: string
  user_id: string
  message: string
  created_at: string
}

