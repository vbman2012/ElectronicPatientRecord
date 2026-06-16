import tailwindcss from "@tailwindcss/vite";


// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: '2026-06-15',
  future: {
    compatibilityVersion: 4,
  },
  modules: [
    '@nuxt/ui',
    '@pinia/nuxt',
  ],
  
  // DevServer configurations (host, port, allowedHosts)
  devServer: {
    host: '0.0.0.0',
    port: 3000,
    allowedHosts: [
      'localhost',
      '127.0.0.1',
      '192.168.1.78',
      '192.168.1.10'
    ]
  },

  css: [
    '~/assets/css/main.css'
  ],
  
  devtools: { enabled: true },
  
  // Runtime config - dynamically defaults to relative '/api/v1' to solve CORS and mixed-content issues on ngrok
  runtimeConfig: {
    public: {
      apiBaseUrl: process.env.API_BASE_URL || '/api/v1',
    }
  },

  // Vite build, optimization, and bundling configurations
  vite: {
    plugins: [tailwindcss()],
    build: {
      chunkSizeWarningLimit: 1000,
      sourcemap: true, // Enable sourcemaps for better development debugging
      rollupOptions: {
        output: {
          manualChunks(id) {
            // Group heavy node modules into separate cacheable vendor chunks
            if (id.includes('node_modules')) {
              if (id.includes('@nuxt') || id.includes('vue') || id.includes('pinia')) {
                return 'vendor-core';
              }
              return 'vendor-libs';
            }
          }
        }
      }
    },
    optimizeDeps: {
      include: ['vue', 'vue-router', 'pinia', '@nuxt/ui']
    }
  },

  // Nitro server, proxies, and cache headers configurations
  nitro: {
    compressPublicAssets: true, // Compress assets for faster LCP and network performance
    minify: true,
    devProxy: {
      '/api/**': {
        target: 'http://localhost:8000',
      }
    }
  },

  // Caching and route rules for production-ready performance
  routeRules: {
    // Add aggressive caching for static assets
    '/_nuxt/**': { headers: { 'Cache-Control': 'public, max-age=31536000, immutable' } },
    '/images/**': { headers: { 'Cache-Control': 'public, max-age=86400, stale-while-revalidate=600' } }
  },

  // Build hooks and custom build-time logging
  hooks: {
    'build:done'() {
      console.log('✨ Build completed successfully! Static files and Nitro bundle are optimized.');
    }
  }
})
