import { useApiFetch } from '~/services/api';

export const auditService = {
  getLogs(params: { user_id?: string; action?: string; entity_type?: string; page?: number; size?: number }) {
    return useApiFetch('/audit-logs', {
      method: 'GET',
      params,
    });
  },
};
