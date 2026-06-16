import { useAuthStore } from '~/stores/auth';

export default defineNuxtRouteMiddleware(async (to, from) => {
  // Only execute auth state restoration in browser context
  if (import.meta.server) return;

  const auth = useAuthStore();
  const accessToken = localStorage.getItem('access_token');

  // Attempt to restore user profile on reload
  if (accessToken && !auth.user) {
    try {
      await auth.fetchUser();
    } catch (error) {
      auth.logout();
      return navigateTo('/');
    }
  }

  const isLoginPath = to.path === '/';

  // Protect private routes
  if (!auth.isAuthenticated && !isLoginPath) {
    return navigateTo('/');
  }

  // Redirect logged-in users away from login screen
  if (auth.isAuthenticated && isLoginPath) {
    return navigateTo('/dashboard');
  }
});
