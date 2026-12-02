// SPDX-License-Identifier: GPL-3.0-or-later
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import { VitePWA } from 'vite-plugin-pwa';

export default defineConfig({
  plugins: [
    react(),
    VitePWA({
      registerType: 'autoUpdate',
      includeAssets: ['fonts/*.ttf', 'icon.svg'],
      manifest: {
        name: 'LifeVault — Personal Document Vault',
        short_name: 'LifeVault',
        description: 'Privacy-first, local-first bilingual personal document vault.',
        theme_color: '#0D7A67',
        background_color: '#0B1016',
        display: 'standalone',
        icons: [
          {
            src: 'icon.svg',
            sizes: 'any',
            type: 'image/svg+xml',
            purpose: 'any maskable',
          },
        ],
      },
      workbox: {
        globPatterns: ['**/*.{js,css,html,svg,ttf,wasm}'],
      },
    }),
  ],
});
