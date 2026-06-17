<template>
  <div class="space-y-6">
    <!-- Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
      <div>
        <h1 class="text-2xl font-bold" style="color: var(--text-primary);">{{ t('patients') }}</h1>
        <p class="text-sm" style="color: var(--text-muted);">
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
    <div class="p-4 rounded-xl flex flex-col md:flex-row items-center gap-4 card-bg" style="border: 1px solid var(--border-color);">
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
    <div class="rounded-xl overflow-hidden shadow-xl card-bg" style="border: 1px solid var(--border-color);">
      <div v-if="store.loading" class="p-8 space-y-4">
        <USkeleton class="h-8 w-full" style="background-color: var(--bg-surface-2);" />
        <USkeleton class="h-8 w-full" style="background-color: var(--bg-surface-2);" />
        <USkeleton class="h-8 w-full" style="background-color: var(--bg-surface-2);" />
      </div>

      <div v-else-if="store.patients.length === 0" class="text-center py-16">
        <UIcon name="i-heroicons-users" class="w-16 h-16 mb-2" style="color: var(--text-faint);" />
        <p class="text-sm font-medium" style="color: var(--text-muted);">
          {{ currentLang === 'ar' ? 'لم يتم العثور على أي مرضى مطبقين للمواصفات' : 'No patients found matching your search criteria.' }}
        </p>
      </div>

      <div v-else class="overflow-x-auto">
        <table class="w-full text-left theme-table" :class="currentLang === 'ar' ? 'text-right' : 'text-left'">
          <thead>
            <tr style="border-bottom: 1px solid var(--border-color); background-color: var(--bg-surface-2);">
              <th class="p-4 text-xs font-semibold" style="color: var(--text-muted);">{{ t('patient_id') }}</th>
              <th class="p-4 text-xs font-semibold" style="color: var(--text-muted);">{{ t('full_name') }}</th>
              <th class="p-4 text-xs font-semibold" style="color: var(--text-muted);">{{ t('gender') }}</th>
              <th class="p-4 text-xs font-semibold" style="color: var(--text-muted);">{{ t('dob') }}</th>
              <th class="p-4 text-xs font-semibold" style="color: var(--text-muted);">{{ t('phone') }}</th>
              <th class="p-4 text-xs font-semibold" style="color: var(--text-muted);">{{ t('blood_type') }}</th>
              <th class="p-4 text-center text-xs font-semibold" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'خيارات' : 'Actions' }}</th>
            </tr>
          </thead>
          <tbody class="text-sm" style="color: var(--text-secondary);">
            <tr v-for="patient in store.patients" :key="patient.id" class="transition-colors hover-surface" style="border-bottom: 1px solid var(--border-subtle);">
              <td class="p-4">
                <NuxtLink :to="`/patients/${patient.id}`" class="font-semibold cursor-pointer text-brand hover:opacity-80">
                  {{ patient.patient_id }}
                </NuxtLink>
              </td>
              <td class="p-4 font-semibold" style="color: var(--text-primary);">{{ patient.full_name }}</td>
              <td class="p-4">
                <span class="capitalize">{{ formatGender(patient.gender) }}</span>
              </td>
              <td class="p-4">{{ formatDate(patient.date_of_birth) }}</td>
              <td class="p-4">{{ patient.phone || '-' }}</td>
              <td class="p-4">
                <span v-if="patient.blood_type" class="px-2 py-0.5 rounded text-xs font-bold" style="background-color: var(--bg-surface-3); color: var(--text-secondary); border: 1px solid var(--border-color);">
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
      <div v-if="totalPages > 1" class="p-4 flex justify-between items-center" style="border-top: 1px solid var(--border-color); background-color: var(--bg-surface);">
        <span class="text-xs" style="color: var(--text-muted);">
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

    <!-- Confirm Delete Dialog -->
    <ConfirmDialog
      v-model:open="deleteModalOpen"
      type="danger"
      :title="currentLang === 'ar' ? 'تأكيد حذف ملف المريض' : 'Confirm Patient Deletion'"
      :description="deleteConfirmMessage"
      :confirm-label="currentLang === 'ar' ? 'حذف' : 'Delete'"
      :cancel-label="t('cancel')"
      confirm-color="red"
      :loading="deleteLoading"
      @confirm="handleDelete"
    />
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

const deleteConfirmMessage = computed(() => {
  if (!selectedPatient.value) return '';
  const name = selectedPatient.value.full_name;
  return currentLang.value === 'ar'
    ? `هل أنت متأكد من رغبتك في حذف ملف المريض ${name}؟ لا يمكن التراجع عن هذا الإجراء.`
    : `Are you sure you want to delete ${name}'s patient file? This action cannot be undone.`;
});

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
</style>
