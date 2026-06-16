import { defineStore } from 'pinia';
import { patientService } from '~/services/modules/patient';

export const usePatientsStore = defineStore('patients', {
  state: () => ({
    patients: [] as any[],
    total: 0,
    search: '',
    gender: '',
    bloodType: '',
    page: 1,
    size: 10,
    loading: false,
  }),

  actions: {
    async fetchPatients() {
      this.loading = true;
      try {
        const data = await patientService.list({
          search: this.search || undefined,
          gender: this.gender || undefined,
          blood_type: this.bloodType || undefined,
          page: this.page,
          size: this.size,
        }) as any;

        this.patients = data.items;
        this.total = data.total;
      } catch (error) {
        console.error('Failed to fetch patients:', error);
      } finally {
        this.loading = false;
      }
    },

    setPage(page: number) {
      this.page = page;
      this.fetchPatients();
    },

    setFilters(filters: { search?: string; gender?: string; bloodType?: string }) {
      if (filters.search !== undefined) this.search = filters.search;
      if (filters.gender !== undefined) this.gender = filters.gender;
      if (filters.bloodType !== undefined) this.bloodType = filters.bloodType;
      this.page = 1; // Reset to page 1 on filter change
      this.fetchPatients();
    },

    resetFilters() {
      this.search = '';
      this.gender = '';
      this.bloodType = '';
      this.page = 1;
      this.fetchPatients();
    },
  },
});
