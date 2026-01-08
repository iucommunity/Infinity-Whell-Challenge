# Supabase Database Setup

This directory contains the database schema for the Infinity Wheel Challenge application.

## Setup Instructions

### 1. Create a Supabase Project

1. Go to [supabase.com](https://supabase.com) and create a new project
2. Wait for the project to be fully provisioned

### 2. Apply the Schema

1. Open your Supabase project dashboard
2. Navigate to **SQL Editor** in the left sidebar
3. Click **New Query**
4. Copy the entire contents of `schema.sql`
5. Paste it into the SQL Editor
6. Click **Run** (or press `Ctrl+Enter` / `Cmd+Enter`)

The schema will create:
- All required tables
- Indexes for performance
- Row Level Security (RLS) policies
- Database functions
- Triggers

### 3. Verify the Setup

After running the schema, verify that all tables were created:

1. Go to **Table Editor** in the Supabase dashboard
2. You should see the following tables:
   - `profiles`
   - `wallets`
   - `transactions`
   - `games`
   - `game_spins`
   - `live_rounds`
   - `live_round_participants`
   - `leaderboard_stats`
   - `chat_messages`

### 4. Configure Authentication

1. Go to **Authentication** > **Providers** in the Supabase dashboard
2. Enable **Email** provider (enabled by default)
3. Optionally configure other providers (Google, GitHub, etc.)

### 5. Set Up Storage (for Avatar Uploads)

1. Go to **Storage** in the Supabase dashboard
2. Click **New bucket**
3. Create a bucket named `avatars`
4. Set the bucket to **Public** (or configure policies as needed)
5. Set up Storage policies to allow authenticated users to upload/delete their own avatars:
   - Go to **Storage** > **Policies** > **avatars**
   - Add policy for uploads: "Users can upload their own avatars"
     - Policy name: `Users can upload avatars`
     - Allowed operation: `INSERT`
     - Policy definition: `bucket_id = 'avatars' AND auth.uid()::text = (string_to_array(name, '-'))[1]`
   - Add policy for deletions: "Users can delete their own avatars"
     - Policy name: `Users can delete avatars`
     - Allowed operation: `DELETE`
     - Policy definition: `bucket_id = 'avatars' AND auth.uid()::text = (string_to_array(name, '-'))[1]`
   - Add policy for reads: "Anyone can view avatars"
     - Policy name: `Public avatar access`
     - Allowed operation: `SELECT`
     - Policy definition: `bucket_id = 'avatars'`

   **Alternative simpler setup**: Make the bucket public and use these policies:
   - Upload: `bucket_id = 'avatars' AND auth.role() = 'authenticated'`
   - Delete: `bucket_id = 'avatars' AND auth.role() = 'authenticated'`
   - Select: `bucket_id = 'avatars'` (public read)

### 6. Enable Realtime (for Live Rounds)

1. Go to **Database** > **Replication** in the Supabase dashboard
2. Enable replication for the following tables:
   - `live_rounds`
   - `live_round_participants`
   - `chat_messages` (if using chat feature)

### 7. Set Up Environment Variables

Copy your Supabase credentials:

1. Go to **Project Settings** > **API**
2. Copy the **Project URL** and **anon/public key**
3. Add them to your `.env` file:

```env
VITE_SUPABASE_URL=your_project_url
VITE_SUPABASE_ANON_KEY=your_anon_key
```

## Database Functions

The schema includes the following functions:

- `process_bet(user_id, amount, description)` - Atomically deducts bet amount from wallet
- `process_win(user_id, amount, description)` - Atomically adds winnings to wallet
- `update_leaderboard_on_game_complete()` - Updates leaderboard stats when a game completes
- `handle_new_user()` - Creates profile, wallet, and leaderboard stats for new users
- `handle_updated_at()` - Updates the `updated_at` timestamp

## Security

All tables have Row Level Security (RLS) enabled with appropriate policies:

- Users can only read/update their own wallets and transactions
- Users can only read/update their own games
- Leaderboard stats are publicly readable
- Live rounds are publicly readable
- Users can only insert/update their own participation in live rounds

## Troubleshooting

### Error: "relation already exists"
If you see this error, the tables may already exist. You can either:
1. Drop existing tables and re-run the schema (⚠️ **WARNING**: This will delete all data)
2. Modify the schema to use `CREATE TABLE IF NOT EXISTS` (already included)

### Error: "permission denied"
Make sure you're running the SQL as a user with appropriate permissions. The schema should be run in the Supabase SQL Editor, which has the necessary permissions.

### Functions not working
Ensure that:
1. All functions were created successfully
2. Triggers are properly attached to tables
3. RLS policies allow the operations you're trying to perform

## Next Steps

After setting up the database schema:

1. Test user registration and login
2. Verify wallet creation on user signup
3. Test game creation and spin recording
4. Test live round functionality
5. Verify leaderboard updates

