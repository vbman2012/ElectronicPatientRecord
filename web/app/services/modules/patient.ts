import { useApiFetch } from '~/services/api';

export const patientService = {
  list(params: {
    search?: string;
    gender?: string;
    blood_type?: string;
    page?: number;
    size?: number;
  }) {
    return useApiFetch('/patients', {
      method: 'GET',
      query: params,
    });
  },

  get(id: string) {
    return useApiFetch(`/patients/${id}`, {
      method: 'GET',
    });
  },

  create(data: any) {
    return useApiFetch('/patients', {
      method: 'POST',
      body: data,
    });
  },

  update(id: string, data: any) {
    return useApiFetch(`/patients/${id}`, {
      method: 'PUT',
      body: data,
    });
  },

  delete(id: string) {
    return useApiFetch(`/patients/${id}`, {
      method: 'DELETE',
    });
  },
};
