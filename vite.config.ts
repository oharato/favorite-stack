import { defineConfig } from 'vite';

export default defineConfig({
  build: {
    target: 'es2024',
    outDir: 'dist',
    sourcemap: true,
  },
  server: {
    port: Number(process.env.PORT) || 3000,
  },
});
