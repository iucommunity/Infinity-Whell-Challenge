import { Routes, Route } from 'react-router-dom'
import { Toaster } from 'react-hot-toast'
import { AuthProvider } from './store/AuthContext'
import { WalletProvider } from './store/WalletContext'
import { GameProvider } from './store/GameContext'

function App() {
  return (
    <AuthProvider>
      <WalletProvider>
        <GameProvider>
          <Routes>
            <Route path="/" element={<div>Home Page</div>} />
          </Routes>
          <Toaster position="top-right" />
        </GameProvider>
      </WalletProvider>
    </AuthProvider>
  )
}

export default App

