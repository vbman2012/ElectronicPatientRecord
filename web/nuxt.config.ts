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
  vite: {
    plugins: [tailwindcss()],
    
  },
  css: [
    '~/assets/css/main.css'
  ],
  devtools: { enabled: true },
  runtimeConfig: {
    public: {
      apiBaseUrl: 'http://api.localhost/api/v1',
    }
  },
  nitro:{
    devProxy: {
      '/api/**':{
        target: 'http://api.localhost/**',
        changeOrigin:true,
        prependPath:true,
        proxyTimeout:1000,
      }
    }
  },
})
