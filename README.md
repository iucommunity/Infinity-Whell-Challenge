# Infinity Wheel Challenge

A multiplayer wheel-based gambling game built with React, TypeScript, and Supabase.

## Tech Stack

- **Frontend**: React 18 + TypeScript + Vite
- **Backend**: Supabase (PostgreSQL, Auth, Realtime, Storage)
- **Styling**: Tailwind CSS
- **State Management**: React Context API + React Query
- **Routing**: React Router v6

## Project Structure

```
src/
├── components/       # Reusable React components
│   ├── Wheel/       # Wheel-related components
│   ├── Game/        # Game UI components
│   ├── Auth/        # Authentication components
│   ├── Leaderboard/ # Leaderboard components
│   ├── LiveRound/   # Multiplayer components
│   └── Shared/       # Shared UI components
├── pages/           # Page components
├── hooks/           # Custom React hooks
├── services/        # Supabase client & service functions
├── store/           # Context providers (Auth, Wallet, Game)
├── types/           # TypeScript types/interfaces
├── utils/           # Helper functions, wheel logic
├── lib/             # Supabase client setup
└── styles/          # Global styles
```

## Setup Instructions

### Prerequisites

- Node.js 18+ and npm
- A Supabase project (create one at [supabase.com](https://supabase.com))

### Installation

1. Install dependencies:
```bash
npm install
```

2. Set up environment variables:
   - Copy `.env.example` to `.env`
   - Add your Supabase URL and anon key:
   ```
   VITE_SUPABASE_URL=your_supabase_url
   VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
   ```

3. Set up Supabase database:
   - Create all tables as specified in the plan
   - Configure Row Level Security (RLS) policies
   - Set up database triggers and functions

4. Run the development server:
```bash
npm run dev
```

5. Build for production:
```bash
npm run build
```

## Development

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run preview` - Preview production build
- `npm run lint` - Run ESLint

## Environment Variables

Required environment variables:
- `VITE_SUPABASE_URL` - Your Supabase project URL
- `VITE_SUPABASE_ANON_KEY` - Your Supabase anonymous key

## License

MIT
