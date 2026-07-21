import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// FiveM NUI dosyaları nui:// şemasından relatif yollarla servis ediliyor,
// bu yüzden base: './' zorunlu (mutlak '/' yollar NUI'de çalışmaz).
export default defineConfig({
  plugins: [react()],
  base: './',
  build: {
    outDir: 'dist',
    emptyOutDir: true,
    assetsDir: 'assets',
  },
})
