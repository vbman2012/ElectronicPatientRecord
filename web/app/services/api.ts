// Base api service using Nuxt $fetch
export const useApiFetch = (url: string, options: any = {}) => {
  const config = useRuntimeConfig();
  
  // Use environment variable or default local FastAPI dev port (derived dynamically on client side for mobile LAN access)
  let baseURL = config.public.apiBaseUrl;

  // Retrieve token from localStorage (safe for SPA)
  const accessToken = typeof window !== 'undefined' ? localStorage.getItem('access_token') : null;

  const defaultHeaders: Record<string, string> = {
    Accept: 'application/json',
  };

  if (accessToken) {
    defaultHeaders['Authorization'] = `Bearer ${accessToken}`;
  }

  // Combine headers
  options.headers = {
    ...defaultHeaders,
    ...options.headers,
  };

  options.baseURL = baseURL;

  // Custom fetch instance
  return $fetch(url, options).catch((error) => {
    // Standardize error payload formatting for simple frontend reporting
    const detail = error.data?.detail || 'An unexpected error occurred';
    const errors = error.data?.errors || [];
    
    const customError = new Error(detail) as any;
    customError.status = error.status;
    customError.errors = errors;
    customError.data = error.data;
    throw customError;
  });
};
