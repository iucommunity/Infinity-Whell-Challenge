import { createContext, useContext, useState, ReactNode } from 'react'
import type { Game, GameSpin } from '../types'

interface GameContextType {
  currentGame: Game | null
  currentSpins: GameSpin[]
  setCurrentGame: (game: Game | null) => void
  addSpin: (spin: GameSpin) => void
  resetGame: () => void
}

const GameContext = createContext<GameContextType | undefined>(undefined)

export function GameProvider({ children }: { children: ReactNode }) {
  const [currentGame, setCurrentGame] = useState<Game | null>(null)
  const [currentSpins, setCurrentSpins] = useState<GameSpin[]>([])

  const addSpin = (spin: GameSpin) => {
    setCurrentSpins((prev) => [...prev, spin])
  }

  const resetGame = () => {
    setCurrentGame(null)
    setCurrentSpins([])
  }

  return (
    <GameContext.Provider
      value={{
        currentGame,
        currentSpins,
        setCurrentGame,
        addSpin,
        resetGame,
      }}
    >
      {children}
    </GameContext.Provider>
  )
}

export function useGame() {
  const context = useContext(GameContext)
  if (context === undefined) {
    throw new Error('useGame must be used within a GameProvider')
  }
  return context
}

