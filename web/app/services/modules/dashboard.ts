import { useApiFetch } from '~/services/api';

export const dashboardService = {
  getSummary() {
    return useApiFetch('/dashboard/summary', {
      method: 'GET',
    });
  },
};
