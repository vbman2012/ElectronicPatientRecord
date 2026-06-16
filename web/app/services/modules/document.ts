import { useApiFetch } from '~/services/api';

export const documentService = {
  upload(patientId: string, formData: FormData) {
    return useApiFetch(`/patients/${patientId}/documents`, {
      method: 'POST',
      body: formData,
      // $fetch automatically manages correct multipart/form-data boundaries when body is FormData
    });
  },

  list(patientId: string) {
    return useApiFetch(`/patients/${patientId}/documents`, {
      method: 'GET',
    });
  },

  delete(patientId: string, docId: string) {
    return useApiFetch(`/patients/${patientId}/documents/${docId}`, {
      method: 'DELETE',
    });
  },

  processScan(formData: FormData) {
    return useApiFetch('/patients/documents/process-scan', {
      method: 'POST',
      body: formData,
    });
  },

  getDownloadUrl(patientId: string, docId: string) {
    const config = useRuntimeConfig();
    const baseURL = config.public.apiBaseUrl;
    return `${baseURL}/patients/${patientId}/documents/${docId}/download`;
  },
};
