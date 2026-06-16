import { defineStore } from 'pinia';
import type { User, TokenResponse } from '~/types';
import { useApiFetch } from '~/services/api';

export const useAuthStore = defineStore('auth', {
  state: () => ({
    user: null as User | null,
    loading: false,
  }),

  getters: {
    isAuthenticated: (state) => !!state.user,
    isAdmin: (state) => state.user?.role === 'super_admin',
    isDoctor: (state) => state.user?.role === 'doctor' || state.user?.role === 'super_admin',
    isNurse: (state) => state.user?.role === 'nurse' || state.user?.role === 'super_admin' || state.user?.role === 'doctor',
  },

  actions: {
    async login(email: string, password: string) {
      this.loading = true;
      try {
        const data = await useApiFetch('/auth/login', {
          method: 'POST',
          body: { email, password },
        }) as TokenResponse;

        // Save tokens
        localStorage.setItem('access_token', data.access_token);
        localStorage.setItem('refresh_token', data.refresh_token);

        // Fetch user info
        await this.fetchUser();
        
        // Redirect
        navigateTo('/dashboard');
      } catch (error) {
        this.logout();
        throw error;
      } finally {
        this.loading = false;
      }
    },

    async fetchUser() {
      try {
        const user = await useApiFetch('/auth/me') as User;
        this.user = user;
      } catch (error) {
        this.logout();
        throw error;
      }
    },

    async refreshSession() {
      const refresh_token = localStorage.getItem('refresh_token');
      if (!refresh_token) {
        this.logout();
        return;
      }

      try {
        const data = await useApiFetch('/auth/refresh', {
          method: 'POST',
          body: { refresh_token },
        }) as TokenResponse;

        localStorage.setItem('access_token', data.access_token);
        localStorage.setItem('refresh_token', data.refresh_token);
      } catch (error) {
        this.logout();
        throw error;
      }
    },

    logout() {
      this.user = null;
      if (typeof window !== 'undefined') {
        localStorage.removeItem('access_token');
        localStorage.removeItem('refresh_token');
      }
      navigateTo('/');
    },
  },
});
