<template>
  <div class="space-y-6">
    <!-- Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
      <div>
        <h1 class="text-2xl font-bold text-slate-100">{{ t('patients') }}</h1>
        <p class="text-sm text-slate-400">
          {{ currentLang === 'ar' ? 'البحث عن المرضى المسجلين وإدارة بياناتهم الديموغرافية' : 'Search registered patients and manage their demographic files.' }}
        </p>
      </div>
      <div>
        <UButton
          to="/patients/register"
          color="teal"
          icon="i-heroicons-plus"
          size="md"
          class="font-semibold text-sm hover:shadow-lg hover:shadow-teal-500/10"
        >
          {{ t('add_patient') }}
        </UButton>
      </div>
    </div>

    <!-- Filter Bar -->
    <div class="p-4 rounded-xl bg-slate-900 border border-slate-800 flex flex-col md:flex-row items-center gap-4">
      <div class="w-full md:flex-grow">
        <UInput
          v-model="searchQuery"
          type="text"
          :placeholder="currentLang === 'ar' ? 'ابحث بالاسم، الرقم الطبي، الهاتف...' : 'Search by name, MRN, phone...'"
          icon="i-heroicons-magnifying-glass"
          @input="handleFilterChange"
          class="w-full"
        />
      </div>
      
      <div class="flex gap-4 w-full md:w-auto shrink-0">
        <!-- Gender Filter -->
        <USelect
          v-model="selectedGender"
          :items="genderOptions"
          @change="handleFilterChange"
          class="w-full md:w-40"
        />

        <!-- Blood Type Filter -->
        <USelect
          v-model="selectedBloodType"
          :items="bloodTypeOptions"
          @change="handleFilterChange"
          class="w-full md:w-40"
        />

        <!-- Reset Button -->
        <UButton
          color="gray"
          variant="soft"
          icon="i-heroicons-arrow-path"
          @click="resetFilters"
        />
      </div>
    </div>

    <!-- Patient Table -->
    <div class="bg-slate-900 border border-slate-800 rounded-xl overflow-hidden shadow-xl">
      <div v-if="store.loading" class="p-8 space-y-4">
        <USkeleton class="h-8 w-full bg-slate-800" />
        <USkeleton class="h-8 w-full bg-slate-800" />
        <USkeleton class="h-8 w-full bg-slate-800" />
      </div>

      <div v-else-if="store.patients.length === 0" class="text-center py-16">
        <UIcon name="i-heroicons-users" class="w-16 h-16 text-slate-700 mb-2" />
        <p class="text-slate-400 text-sm font-medium">
          {{ currentLang === 'ar' ? 'لم يتم العثور على أي مرضى مطبقين للمواصفات' : 'No patients found matching your search criteria.' }}
        </p>
      </div>

      <div v-else class="overflow-x-auto">
        <table class="w-full text-left" :class="currentLang === 'ar' ? 'text-right' : 'text-left'">
          <thead>
            <tr class="border-b border-slate-800 text-xs font-semibold text-slate-400 bg-slate-900/50">
              <th class="p-4">{{ t('patient_id') }}</th>
              <th class="p-4">{{ t('full_name') }}</th>
              <th class="p-4">{{ t('gender') }}</th>
              <th class="p-4">{{ t('dob') }}</th>
              <th class="p-4">{{ t('phone') }}</th>
              <th class="p-4">{{ t('blood_type') }}</th>
              <th class="p-4 text-center">{{ currentLang === 'ar' ? 'خيارات' : 'Actions' }}</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-slate-800/60 text-sm text-slate-300">
            <tr v-for="patient in store.patients" :key="patient.id" class="hover:bg-slate-850/40 transition-colors">
              <td class="p-4">
                <NuxtLink :to="`/patients/${patient.id}`" class="text-teal-400 hover:text-teal-300 font-semibold cursor-pointer">
                  {{ patient.patient_id }}
                </NuxtLink>
              </td>
              <td class="p-4 font-semibold text-slate-100">{{ patient.full_name }}</td>
              <td class="p-4">
                <span class="capitalize">{{ formatGender(patient.gender) }}</span>
              </td>
              <td class="p-4">{{ formatDate(patient.date_of_birth) }}</td>
              <td class="p-4">{{ patient.phone || '-' }}</td>
              <td class="p-4">
                <span v-if="patient.blood_type" class="px-2 py-0.5 rounded bg-slate-800 text-slate-300 border border-slate-700/50 text-xs font-bold">
                  {{ patient.blood_type }}
                </span>
                <span v-else>-</span>
              </td>
              <td class="p-4 flex justify-center items-center gap-2">
                <UButton
                  color="teal"
                  variant="ghost"
                  icon="i-heroicons-pencil-square"
                  size="sm"
                  :to="`/patients/edit/${patient.id}`"
                />
                <UButton
                  color="red"
                  variant="ghost"
                  icon="i-heroicons-trash"
                  size="sm"
                  @click="confirmDelete(patient)"
                />
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <!-- Pagination Footer -->
      <div v-if="totalPages > 1" class="p-4 border-t border-slate-800 flex justify-between items-center bg-slate-900/30">
        <span class="text-xs text-slate-400">
          {{ currentLang === 'ar' ? `صفحة ${store.page} من ${totalPages}` : `Page ${store.page} of ${totalPages}` }}
        </span>
        <div class="flex gap-2">
          <UButton
            color="gray"
            variant="soft"
            size="sm"
            :disabled="store.page === 1"
            @click="store.setPage(store.page - 1)"
          >
            {{ currentLang === 'ar' ? 'السابق' : 'Previous' }}
          </UButton>
          <UButton
            color="gray"
            variant="soft"
            size="sm"
            :disabled="store.page === totalPages"
            @click="store.setPage(store.page + 1)"
          >
            {{ currentLang === 'ar' ? 'التالي' : 'Next' }}
          </UButton>
        </div>
      </div>
    </div>

    <!-- Confirm Delete Modal -->
    <UModal v-model:open="deleteModalOpen">
      <template #content>
        <div class="p-6 bg-slate-900 border border-slate-800 rounded-xl space-y-6">
          <div>
            <h3 class="text-lg font-bold text-slate-100">
              {{ currentLang === 'ar' ? 'تأكيد حذف ملف المريض؟' : 'Confirm Patient Deletion?' }}
            </h3>
            <p class="text-sm text-slate-400 mt-2">
              {{ currentLang === 'ar' ? `هل أنت متأكد من رغبتك في حذف ملف المريض ${selectedPatient?.full_name}؟ لا يمكن التراجع عن هذا الإجراء.` : `Are you sure you want to delete the file of ${selectedPatient?.full_name}? This will soft delete their record.` }}
            </p>
          </div>
          <div class="flex justify-end gap-3">
            <UButton color="gray" variant="ghost" @click="deleteModalOpen = false">
              {{ t('cancel') }}
            </UButton>
            <UButton color="red" @click="handleDelete" :loading="deleteLoading">
              {{ t('delete') }}
            </UButton>
          </div>
        </div>
      </template>
    </UModal>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { usePatientsStore } from '~/stores/patients';
import { useI18n } from '~/composables/useI18n';
import { patientService } from '~/services/modules/patient';

const store = usePatientsStore();
const { t, currentLang } = useI18n();

const searchQuery = ref(store.search);
const selectedGender = ref(store.gender || 'all');
const selectedBloodType = ref(store.bloodType || 'all');

const deleteModalOpen = ref(false);
const selectedPatient = ref(null);
const deleteLoading = ref(false);

const toast = useToast();

const genderOptions = computed(() => [
  { value: 'all', label: currentLang.value === 'ar' ? 'كل الأجناس' : 'All Genders' },
  { value: 'male', label: currentLang.value === 'ar' ? 'ذكر' : 'Male' },
  { value: 'female', label: currentLang.value === 'ar' ? 'أنثى' : 'Female' },
  { value: 'other', label: currentLang.value === 'ar' ? 'أخرى' : 'Other' }
]);

const bloodTypeOptions = computed(() => [
  { value: 'all', label: currentLang.value === 'ar' ? 'كل الفصائل' : 'All Blood Types' },
  { value: 'A+', label: 'A+' },
  { value: 'A-', label: 'A-' },
  { value: 'B+', label: 'B+' },
  { value: 'B-', label: 'B-' },
  { value: 'AB+', label: 'AB+' },
  { value: 'AB-', label: 'AB-' },
  { value: 'O+', label: 'O+' },
  { value: 'O-', label: 'O-' }
]);

const totalPages = computed(() => Math.ceil(store.total / store.size));

onMounted(() => {
  store.fetchPatients();
});

const handleFilterChange = () => {
  store.setFilters({
    search: searchQuery.value,
    gender: selectedGender.value === 'all' ? '' : selectedGender.value,
    bloodType: selectedBloodType.value === 'all' ? '' : selectedBloodType.value
  });
};

const resetFilters = () => {
  searchQuery.value = '';
  selectedGender.value = 'all';
  selectedBloodType.value = 'all';
  store.resetFilters();
};

const confirmDelete = (patient) => {
  selectedPatient.value = patient;
  deleteModalOpen.value = true;
};

const handleDelete = async () => {
  if (!selectedPatient.value) return;
  deleteLoading.value = true;
  try {
    await patientService.delete(selectedPatient.value.id);
    toast.add({
      title: currentLang.value === 'ar' ? 'تم حذف المريض بنجاح' : 'Patient deleted successfully',
      color: 'green'
    });
    deleteModalOpen.value = false;
    store.fetchPatients();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to delete patient',
      color: 'red'
    });
  } finally {
    deleteLoading.value = false;
  }
};

const formatGender = (gender) => {
  if (gender === 'male') return currentLang.value === 'ar' ? 'ذكر' : 'Male';
  if (gender === 'female') return currentLang.value === 'ar' ? 'أنثى' : 'Female';
  return currentLang.value === 'ar' ? 'أخرى' : 'Other';
};

const formatDate = (dateStr) => {
  if (!dateStr) return '';
  return new Date(dateStr).toLocaleDateString(currentLang.value === 'ar' ? 'ar-EG' : 'en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric'
  });
};
</script>

<style scoped>
.bg-slate-850\/40 {
  background-color: rgba(30, 41, 59, 0.4);
}
</style>
