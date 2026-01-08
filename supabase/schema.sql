-- Infinity Wheel Challenge - Database Schema
-- This file contains all tables, RLS policies, functions, and triggers

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- TABLES
-- ============================================================================

-- 1. Profiles table (extends auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    username TEXT UNIQUE NOT NULL,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Wallets table
CREATE TABLE IF NOT EXISTS public.wallets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    balance DECIMAL(15, 2) DEFAULT 0.00 NOT NULL CHECK (balance >= 0),
    currency TEXT DEFAULT 'USD' NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id)
);

-- 3. Transactions table
CREATE TABLE IF NOT EXISTS public.transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('deposit', 'withdrawal', 'bet', 'win')),
    amount DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    description TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Games table
CREATE TABLE IF NOT EXISTS public.games (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    bet_amount DECIMAL(15, 2) NOT NULL CHECK (bet_amount > 0),
    final_amount DECIMAL(15, 2),
    highest_multiplier DECIMAL(10, 2) DEFAULT 0.00 NOT NULL,
    spins_count INTEGER DEFAULT 0 NOT NULL,
    cashed_out BOOLEAN DEFAULT FALSE NOT NULL,
    bust BOOLEAN DEFAULT FALSE NOT NULL,
    is_live_round BOOLEAN DEFAULT FALSE NOT NULL,
    live_round_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE,
    CHECK (NOT (cashed_out AND bust))
);

-- 5. Game spins table
CREATE TABLE IF NOT EXISTS public.game_spins (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    game_id UUID NOT NULL REFERENCES public.games(id) ON DELETE CASCADE,
    spin_number INTEGER NOT NULL CHECK (spin_number > 0),
    multiplier DECIMAL(10, 2),
    is_bust BOOLEAN DEFAULT FALSE NOT NULL,
    result_amount DECIMAL(15, 2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(game_id, spin_number)
);

-- 6. Live rounds table
CREATE TABLE IF NOT EXISTS public.live_rounds (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    status TEXT NOT NULL DEFAULT 'starting' CHECK (status IN ('starting', 'spinning', 'result', 'ended')),
    current_spin_number INTEGER DEFAULT 0 NOT NULL CHECK (current_spin_number >= 0),
    current_multiplier DECIMAL(10, 2),
    current_result JSONB,
    scheduled_start TIMESTAMP WITH TIME ZONE NOT NULL,
    started_at TIMESTAMP WITH TIME ZONE,
    ended_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. Live round participants table
CREATE TABLE IF NOT EXISTS public.live_round_participants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    live_round_id UUID NOT NULL REFERENCES public.live_rounds(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    bet_amount DECIMAL(15, 2) NOT NULL CHECK (bet_amount > 0),
    current_amount DECIMAL(15, 2) NOT NULL CHECK (current_amount >= 0),
    cashed_out BOOLEAN DEFAULT FALSE NOT NULL,
    cashed_out_at TIMESTAMP WITH TIME ZONE,
    bust BOOLEAN DEFAULT FALSE NOT NULL,
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(live_round_id, user_id),
    CHECK (NOT (cashed_out AND bust))
);

-- 8. Leaderboard stats table
CREATE TABLE IF NOT EXISTS public.leaderboard_stats (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    highest_multiplier DECIMAL(10, 2) DEFAULT 0.00 NOT NULL,
    longest_streak INTEGER DEFAULT 0 NOT NULL CHECK (longest_streak >= 0),
    total_winnings DECIMAL(15, 2) DEFAULT 0.00 NOT NULL,
    total_games INTEGER DEFAULT 0 NOT NULL CHECK (total_games >= 0),
    total_spins INTEGER DEFAULT 0 NOT NULL CHECK (total_spins >= 0),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id)
);

-- 9. Chat messages table (optional, for live rounds)
CREATE TABLE IF NOT EXISTS public.chat_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    live_round_id UUID NOT NULL REFERENCES public.live_rounds(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    message TEXT NOT NULL CHECK (LENGTH(message) > 0 AND LENGTH(message) <= 500),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- INDEXES
-- ============================================================================

-- Profiles indexes
CREATE INDEX IF NOT EXISTS idx_profiles_username ON public.profiles(username);
CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);

-- Wallets indexes
CREATE INDEX IF NOT EXISTS idx_wallets_user_id ON public.wallets(user_id);

-- Transactions indexes
CREATE INDEX IF NOT EXISTS idx_transactions_user_id ON public.transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_transactions_created_at ON public.transactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON public.transactions(type);

-- Games indexes
CREATE INDEX IF NOT EXISTS idx_games_user_id ON public.games(user_id);
CREATE INDEX IF NOT EXISTS idx_games_created_at ON public.games(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_games_live_round_id ON public.games(live_round_id);
CREATE INDEX IF NOT EXISTS idx_games_is_live_round ON public.games(is_live_round);

-- Game spins indexes
CREATE INDEX IF NOT EXISTS idx_game_spins_game_id ON public.game_spins(game_id);
CREATE INDEX IF NOT EXISTS idx_game_spins_game_id_spin_number ON public.game_spins(game_id, spin_number);

-- Live rounds indexes
CREATE INDEX IF NOT EXISTS idx_live_rounds_status ON public.live_rounds(status);
CREATE INDEX IF NOT EXISTS idx_live_rounds_scheduled_start ON public.live_rounds(scheduled_start);
CREATE INDEX IF NOT EXISTS idx_live_rounds_created_at ON public.live_rounds(created_at DESC);

-- Live round participants indexes
CREATE INDEX IF NOT EXISTS idx_live_round_participants_live_round_id ON public.live_round_participants(live_round_id);
CREATE INDEX IF NOT EXISTS idx_live_round_participants_user_id ON public.live_round_participants(user_id);
CREATE INDEX IF NOT EXISTS idx_live_round_participants_live_round_user ON public.live_round_participants(live_round_id, user_id);

-- Leaderboard stats indexes
CREATE INDEX IF NOT EXISTS idx_leaderboard_stats_user_id ON public.leaderboard_stats(user_id);
CREATE INDEX IF NOT EXISTS idx_leaderboard_stats_highest_multiplier ON public.leaderboard_stats(highest_multiplier DESC);
CREATE INDEX IF NOT EXISTS idx_leaderboard_stats_total_winnings ON public.leaderboard_stats(total_winnings DESC);
CREATE INDEX IF NOT EXISTS idx_leaderboard_stats_longest_streak ON public.leaderboard_stats(longest_streak DESC);

-- Chat messages indexes
CREATE INDEX IF NOT EXISTS idx_chat_messages_live_round_id ON public.chat_messages(live_round_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_created_at ON public.chat_messages(created_at DESC);

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to process a bet (atomically deduct from wallet)
CREATE OR REPLACE FUNCTION public.process_bet(
    p_user_id UUID,
    p_amount DECIMAL(15, 2),
    p_description TEXT
)
RETURNS UUID AS $$
DECLARE
    v_transaction_id UUID;
    v_current_balance DECIMAL(15, 2);
BEGIN
    -- Check if wallet exists, create if not
    INSERT INTO public.wallets (user_id, balance)
    VALUES (p_user_id, 0.00)
    ON CONFLICT (user_id) DO NOTHING;

    -- Lock the wallet row and check balance
    SELECT balance INTO v_current_balance
    FROM public.wallets
    WHERE user_id = p_user_id
    FOR UPDATE;

    -- Check if user has sufficient balance
    IF v_current_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient balance. Current balance: %, Required: %', v_current_balance, p_amount;
    END IF;

    -- Deduct from wallet
    UPDATE public.wallets
    SET balance = balance - p_amount,
        updated_at = NOW()
    WHERE user_id = p_user_id;

    -- Create transaction record
    INSERT INTO public.transactions (user_id, type, amount, description)
    VALUES (p_user_id, 'bet', p_amount, p_description)
    RETURNING id INTO v_transaction_id;

    RETURN v_transaction_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to process a win (atomically add to wallet)
CREATE OR REPLACE FUNCTION public.process_win(
    p_user_id UUID,
    p_amount DECIMAL(15, 2),
    p_description TEXT
)
RETURNS UUID AS $$
DECLARE
    v_transaction_id UUID;
BEGIN
    -- Check if wallet exists, create if not
    INSERT INTO public.wallets (user_id, balance)
    VALUES (p_user_id, 0.00)
    ON CONFLICT (user_id) DO NOTHING;

    -- Add to wallet
    UPDATE public.wallets
    SET balance = balance + p_amount,
        updated_at = NOW()
    WHERE user_id = p_user_id;

    -- Create transaction record
    INSERT INTO public.transactions (user_id, type, amount, description)
    VALUES (p_user_id, 'win', p_amount, p_description)
    RETURNING id INTO v_transaction_id;

    RETURN v_transaction_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to update leaderboard stats when a game completes
CREATE OR REPLACE FUNCTION public.update_leaderboard_on_game_complete()
RETURNS TRIGGER AS $$
DECLARE
    v_highest_multiplier DECIMAL(10, 2);
    v_longest_streak INTEGER;
    v_total_winnings DECIMAL(15, 2);
    v_total_games INTEGER;
    v_total_spins INTEGER;
    v_current_streak INTEGER := 0;
    v_prev_multiplier DECIMAL(10, 2);
    v_spin_record RECORD;
BEGIN
    -- Only process completed games (cashed_out or bust)
    IF NOT (NEW.cashed_out OR NEW.bust) THEN
        RETURN NEW;
    END IF;

    -- Get current stats or initialize
    SELECT 
        COALESCE(highest_multiplier, 0),
        COALESCE(longest_streak, 0),
        COALESCE(total_winnings, 0),
        COALESCE(total_games, 0),
        COALESCE(total_spins, 0)
    INTO 
        v_highest_multiplier,
        v_longest_streak,
        v_total_winnings,
        v_total_games,
        v_total_spins
    FROM public.leaderboard_stats
    WHERE user_id = NEW.user_id;

    -- If no stats exist, initialize with zeros
    IF v_highest_multiplier IS NULL THEN
        v_highest_multiplier := 0;
        v_longest_streak := 0;
        v_total_winnings := 0;
        v_total_games := 0;
        v_total_spins := 0;
    END IF;

    -- Update highest multiplier
    IF NEW.highest_multiplier > v_highest_multiplier THEN
        v_highest_multiplier := NEW.highest_multiplier;
    END IF;

    -- Calculate longest streak from game spins
    FOR v_spin_record IN
        SELECT multiplier, is_bust
        FROM public.game_spins
        WHERE game_id = NEW.id
        ORDER BY spin_number ASC
    LOOP
        IF v_spin_record.is_bust THEN
            v_current_streak := 0;
        ELSIF v_spin_record.multiplier IS NOT NULL AND v_spin_record.multiplier > 0 THEN
            v_current_streak := v_current_streak + 1;
            IF v_current_streak > v_longest_streak THEN
                v_longest_streak := v_current_streak;
            END IF;
        END IF;
    END LOOP;

    -- Update totals
    v_total_games := v_total_games + 1;
    v_total_spins := v_total_spins + NEW.spins_count;
    
    -- Add winnings if cashed out
    IF NEW.cashed_out AND NEW.final_amount IS NOT NULL THEN
        v_total_winnings := v_total_winnings + (NEW.final_amount - NEW.bet_amount);
    END IF;

    -- Upsert leaderboard stats
    INSERT INTO public.leaderboard_stats (
        user_id,
        highest_multiplier,
        longest_streak,
        total_winnings,
        total_games,
        total_spins,
        updated_at
    )
    VALUES (
        NEW.user_id,
        v_highest_multiplier,
        v_longest_streak,
        v_total_winnings,
        v_total_games,
        v_total_spins,
        NOW()
    )
    ON CONFLICT (user_id) DO UPDATE SET
        highest_multiplier = EXCLUDED.highest_multiplier,
        longest_streak = EXCLUDED.longest_streak,
        total_winnings = EXCLUDED.total_winnings,
        total_games = EXCLUDED.total_games,
        total_spins = EXCLUDED.total_spins,
        updated_at = NOW();

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to automatically create wallet when profile is created
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, username)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'username', 'user_' || SUBSTRING(NEW.id::TEXT, 1, 8))
    )
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO public.wallets (user_id, balance)
    VALUES (NEW.id, 0.00)
    ON CONFLICT (user_id) DO NOTHING;

    INSERT INTO public.leaderboard_stats (user_id)
    VALUES (NEW.id)
    ON CONFLICT (user_id) DO NOTHING;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Trigger to update updated_at on profiles
DROP TRIGGER IF EXISTS set_updated_at_profiles ON public.profiles;
CREATE TRIGGER set_updated_at_profiles
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- Trigger to update updated_at on wallets
DROP TRIGGER IF EXISTS set_updated_at_wallets ON public.wallets;
CREATE TRIGGER set_updated_at_wallets
    BEFORE UPDATE ON public.wallets
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- Trigger to update leaderboard when game completes
DROP TRIGGER IF EXISTS update_leaderboard_trigger ON public.games;
CREATE TRIGGER update_leaderboard_trigger
    AFTER UPDATE ON public.games
    FOR EACH ROW
    WHEN (OLD.cashed_out IS DISTINCT FROM NEW.cashed_out OR OLD.bust IS DISTINCT FROM NEW.bust)
    EXECUTE FUNCTION public.update_leaderboard_on_game_complete();

-- Trigger to create profile and wallet when user signs up
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.games ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.game_spins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_rounds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_round_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leaderboard_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;

-- Profiles policies
DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
CREATE POLICY "Users can view their own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can view other profiles" ON public.profiles;
CREATE POLICY "Users can view other profiles"
    ON public.profiles FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;
CREATE POLICY "Users can insert their own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- Wallets policies
DROP POLICY IF EXISTS "Users can view their own wallet" ON public.wallets;
CREATE POLICY "Users can view their own wallet"
    ON public.wallets FOR SELECT
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own wallet" ON public.wallets;
CREATE POLICY "Users can update their own wallet"
    ON public.wallets FOR UPDATE
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own wallet" ON public.wallets;
CREATE POLICY "Users can insert their own wallet"
    ON public.wallets FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Transactions policies
DROP POLICY IF EXISTS "Users can view their own transactions" ON public.transactions;
CREATE POLICY "Users can view their own transactions"
    ON public.transactions FOR SELECT
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own transactions" ON public.transactions;
CREATE POLICY "Users can insert their own transactions"
    ON public.transactions FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Games policies
DROP POLICY IF EXISTS "Users can view their own games" ON public.games;
CREATE POLICY "Users can view their own games"
    ON public.games FOR SELECT
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own games" ON public.games;
CREATE POLICY "Users can insert their own games"
    ON public.games FOR INSERT
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own games" ON public.games;
CREATE POLICY "Users can update their own games"
    ON public.games FOR UPDATE
    USING (auth.uid() = user_id);

-- Game spins policies
DROP POLICY IF EXISTS "Users can view spins for their games" ON public.game_spins;
CREATE POLICY "Users can view spins for their games"
    ON public.game_spins FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.games
            WHERE games.id = game_spins.game_id
            AND games.user_id = auth.uid()
        )
    );

DROP POLICY IF EXISTS "Users can insert spins for their games" ON public.game_spins;
CREATE POLICY "Users can insert spins for their games"
    ON public.game_spins FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.games
            WHERE games.id = game_spins.game_id
            AND games.user_id = auth.uid()
        )
    );

-- Live rounds policies
DROP POLICY IF EXISTS "Anyone can view live rounds" ON public.live_rounds;
CREATE POLICY "Anyone can view live rounds"
    ON public.live_rounds FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Service role can manage live rounds" ON public.live_rounds;
CREATE POLICY "Service role can manage live rounds"
    ON public.live_rounds FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role')
    WITH CHECK (auth.jwt() ->> 'role' = 'service_role');

-- Live round participants policies
DROP POLICY IF EXISTS "Anyone can view live round participants" ON public.live_round_participants;
CREATE POLICY "Anyone can view live round participants"
    ON public.live_round_participants FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Users can insert their own participation" ON public.live_round_participants;
CREATE POLICY "Users can insert their own participation"
    ON public.live_round_participants FOR INSERT
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own participation" ON public.live_round_participants;
CREATE POLICY "Users can update their own participation"
    ON public.live_round_participants FOR UPDATE
    USING (auth.uid() = user_id);

-- Leaderboard stats policies
DROP POLICY IF EXISTS "Anyone can view leaderboard stats" ON public.leaderboard_stats;
CREATE POLICY "Anyone can view leaderboard stats"
    ON public.leaderboard_stats FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Users can update their own stats" ON public.leaderboard_stats;
CREATE POLICY "Users can update their own stats"
    ON public.leaderboard_stats FOR UPDATE
    USING (auth.uid() = user_id);

-- Chat messages policies
DROP POLICY IF EXISTS "Anyone can view chat messages" ON public.chat_messages;
CREATE POLICY "Anyone can view chat messages"
    ON public.chat_messages FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Authenticated users can insert chat messages" ON public.chat_messages;
CREATE POLICY "Authenticated users can insert chat messages"
    ON public.chat_messages FOR INSERT
    WITH CHECK (auth.uid() = user_id AND auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Users can delete their own messages" ON public.chat_messages;
CREATE POLICY "Users can delete their own messages"
    ON public.chat_messages FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================================================
-- FOREIGN KEY CONSTRAINTS
-- ============================================================================

-- Add foreign key constraint for games.live_round_id if not exists
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'games_live_round_id_fkey'
    ) THEN
        ALTER TABLE public.games
        ADD CONSTRAINT games_live_round_id_fkey
        FOREIGN KEY (live_round_id) REFERENCES public.live_rounds(id) ON DELETE SET NULL;
    END IF;
END $$;

