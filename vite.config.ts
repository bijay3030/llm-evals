import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import RubyPlugin from 'vite-plugin-ruby'

export default defineConfig({
  plugins: [
    react(),
    RubyPlugin(),
  ],
  test: {
    globals: true,
    environment: 'jsdom',
    setupFiles: './frontend/test/setup.ts',
  },
})
