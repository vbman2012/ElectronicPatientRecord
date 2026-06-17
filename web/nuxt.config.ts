import tailwindcss from "@tailwindcss/vite";

// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: "2026-06-15",
  future: {
    compatibilityVersion: 4,
  },
  modules: ["@nuxt/ui", "@pinia/nuxt", "@nuxt/image", "@nuxt/icon"],

  // Icon module configuration - bundle icons to prevent hydration issues
  icon: {
    provider: "iconify",
    clientBundle: {
      scan: true, // Auto-scan for icons in source files
    },
  },

  fonts: {
    families: [
      { name: "Cairo", provider: "google" },
      { name: "Inter", provider: "google" },
    ],
  },

  css: ["~/assets/css/main.css"],

  devtools: { enabled: true },

  // Runtime config - dynamically defaults to relative '/api/v1' to solve CORS and mixed-content issues on ngrok
  runtimeConfig: {
    public: {
      apiBaseUrl: process.env.API_BASE_URL || "/api/v1",
    },
  },

  // Vite build, optimization, and bundling configurations
  vite: {
    plugins: [tailwindcss()],
    build: {
      chunkSizeWarningLimit: 1000,
      sourcemap: true, // Enable sourcemaps for better development debugging
    },
    optimizeDeps: {
      include: ["vue", "vue-router", "pinia", "@nuxt/ui"],
    },
  },

  // Nitro server, proxies, and cache headers configurations
  nitro: {
    compressPublicAssets: true, // Compress assets for faster LCP and network performance
    minify: true,
    devProxy: {
      "/api/v1": {
        target: "http://localhost:8000/api/v1",
        changeOrigin: true,
      },
    },
  },

  // Caching and route rules for production-ready performance
  routeRules: {
    // Add aggressive caching for static assets
    "/_nuxt/**": {
      headers: { "Cache-Control": "public, max-age=31536000, immutable" },
    },
    "/images/**": {
      headers: {
        "Cache-Control": "public, max-age=86400, stale-while-revalidate=600",
      },
    },
  },

  // Build hooks and custom build-time logging
  hooks: {
    "build:done"() {
      console.log(
        "✨ Build completed successfully! Static files and Nitro bundle are optimized.",
      );
    },
  },
});
