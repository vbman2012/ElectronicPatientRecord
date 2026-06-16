import { useApiFetch } from '~/services/api';

export const trackerService = {
  logSugar(patientId: string, data: any) {
    return useApiFetch(`/patients/${patientId}/sugar`, {
      method: 'POST',
      body: data,
    });
  },

  listSugar(patientId: string) {
    return useApiFetch(`/patients/${patientId}/sugar`, {
      method: 'GET',
    });
  },

  deleteSugar(patientId: string, readingId: string) {
    return useApiFetch(`/patients/${patientId}/sugar/${readingId}`, {
      method: 'DELETE',
    });
  },

  logBp(patientId: string, data: any) {
    return useApiFetch(`/patients/${patientId}/bp`, {
      method: 'POST',
      body: data,
    });
  },

  listBp(patientId: string) {
    return useApiFetch(`/patients/${patientId}/bp`, {
      method: 'GET',
    });
  },

  deleteBp(patientId: string, readingId: string) {
    return useApiFetch(`/patients/${patientId}/bp/${readingId}`, {
      method: 'DELETE',
    });
  },
};
