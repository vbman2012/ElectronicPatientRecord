import { useApiFetch } from '~/services/api';

export const userService = {
  list(params?: { skip?: number; limit?: number }) {
    return useApiFetch('/users', {
      method: 'GET',
      params,
    });
  },

  create(data: any) {
    return useApiFetch('/users', {
      method: 'POST',
      body: data,
    });
  },

  get(userId: string) {
    return useApiFetch(`/users/${userId}`, {
      method: 'GET',
    });
  },

  update(userId: string, data: any) {
    return useApiFetch(`/users/${userId}`, {
      method: 'PUT',
      body: data,
    });
  },

  delete(userId: string) {
    return useApiFetch(`/users/${userId}`, {
      method: 'DELETE',
    });
  },
};
