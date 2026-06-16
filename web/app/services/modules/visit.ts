import { useApiFetch } from '~/services/api';

export const visitService = {
  create(patientId: string, data: any) {
    return useApiFetch(`/patients/${patientId}/visits`, {
      method: 'POST',
      body: data,
    });
  },

  list(patientId: string) {
    return useApiFetch(`/patients/${patientId}/visits`, {
      method: 'GET',
    });
  },

  update(patientId: string, visitId: string, data: any) {
    return useApiFetch(`/patients/${patientId}/visits/${visitId}`, {
      method: 'PUT',
      body: data,
    });
  },

  delete(patientId: string, visitId: string) {
    return useApiFetch(`/patients/${patientId}/visits/${visitId}`, {
      method: 'DELETE',
    });
  },

  getTimeline(patientId: string) {
    return useApiFetch(`/patients/${patientId}/timeline`, {
      method: 'GET',
    });
  },
};
