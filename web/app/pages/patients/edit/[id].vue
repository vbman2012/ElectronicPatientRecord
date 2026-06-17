<template>
  <div class="max-w-3xl mx-auto space-y-6">
    <!-- Back Button -->
    <div class="flex items-center gap-2">
      <UButton
        to="/patients"
        color="gray"
        variant="subtle"
        icon="i-heroicons-arrow-left"
        size="sm"
      >
        {{ currentLang === 'ar' ? 'العودة لقائمة المرضى' : 'Back to Patients' }}
      </UButton>
    </div>

    <!-- Header -->
    <div>
      <h1 class="text-2xl font-bold" style="color: var(--text-primary);">{{ currentLang === 'ar' ? 'تعديل بيانات المريض' : 'Edit Patient File' }}</h1>
      <p class="text-sm" style="color: var(--text-muted);">
        {{ currentLang === 'ar' ? `تحديث الملف الطبي والرقم الطبي للمريض: ${form.patient_id || ''}` : `Update demographics and clinical settings for: ${form.patient_id || ''}` }}
      </p>
    </div>

    <!-- Form Container -->
    <div v-if="loading" class="p-8 space-y-4 rounded-2xl theme-card">
      <USkeleton class="h-8 w-full" style="background-color: var(--bg-surface-2);" />
      <USkeleton class="h-8 w-full" style="background-color: var(--bg-surface-2);" />
      <USkeleton class="h-8 w-full" style="background-color: var(--bg-surface-2);" />
    </div>

    <form v-else @submit.prevent="handleSubmit" class="space-y-6 p-8 rounded-2xl shadow-xl theme-card">
      <!-- Section 1: Demographics -->
      <div class="space-y-4">
        <h3 class="text-base font-bold pb-2 text-brand" style="border-bottom: 1px solid var(--border-color);">
          {{ currentLang === 'ar' ? '1. البيانات الشخصية' : '1. Personal Demographics' }}
        </h3>
        
        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
          <UFormField :label="t('full_name')" name="full_name" required>
            <UInput v-model="form.full_name" type="text" placeholder="Jane Doe" required />
          </UFormField>

          <UFormField :label="t('gender')" name="gender" required>
            <USelect v-model="form.gender" :items="genderOptions" required />
          </UFormField>

          <UFormField :label="t('dob')" name="date_of_birth" required>
            <UInput v-model="form.date_of_birth" type="date" required />
          </UFormField>

          <UFormField :label="t('phone')" name="phone">
            <UInput v-model="form.phone" type="tel" placeholder="+1234567890" />
          </UFormField>
        </div>

        <UFormField :label="t('address')" name="address">
          <UInput v-model="form.address" type="text" placeholder="123 Street Name, City" />
        </UFormField>
      </div>

      <!-- Section 2: Clinical Details -->
      <div class="space-y-4 pt-4">
        <h3 class="text-base font-bold pb-2 text-brand" style="border-bottom: 1px solid var(--border-color);">
          {{ currentLang === 'ar' ? '2. الملف الطبي الأساسي' : '2. Baseline Clinical Profile' }}
        </h3>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
          <UFormField :label="t('blood_type')" name="blood_type">
            <USelect v-model="form.blood_type" :items="bloodTypeOptions" />
          </UFormField>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
          <UFormField :label="t('allergies')" name="allergies">
            <UTextarea v-model="form.allergies" :placeholder="currentLang === 'ar' ? 'أدخل تفاصيل الحساسية إن وجدت...' : 'Enter details of allergies...'" />
          </UFormField>

          <UFormField :label="t('chronic_diseases')" name="chronic_diseases">
            <UTextarea v-model="form.chronic_diseases" :placeholder="currentLang === 'ar' ? 'أدخل الأمراض المزمنة...' : 'Enter chronic conditions...'" />
          </UFormField>
        </div>

        <UFormField :label="t('notes')" name="notes">
          <UTextarea v-model="form.notes" :placeholder="currentLang === 'ar' ? 'ملاحظات عامة...' : 'General remarks...'" />
        </UFormField>
      </div>

      <!-- Submit & Action bar -->
      <div class="flex justify-end gap-4 pt-6" style="border-top: 1px solid var(--border-color);">
        <UButton
          to="/patients"
          color="gray"
          variant="ghost"
        >
          {{ t('cancel') }}
        </UButton>
        <UButton
          type="submit"
          color="teal"
          :loading="submitting"
          class="px-6"
        >
          {{ t('save') }}
        </UButton>
      </div>
    </form>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useRoute } from 'vue-router';
import { useI18n } from '~/composables/useI18n';
import { patientService } from '~/services/modules/patient';

const route = useRoute();
const { t, currentLang } = useI18n();
const toast = useToast();

const loading = ref(true);
const submitting = ref(false);
const patientId = route.params.id;

const form = ref({
  patient_id: '',
  full_name: '',
  gender: 'male',
  date_of_birth: '',
  phone: '',
  address: '',
  blood_type: 'none',
  allergies: '',
  chronic_diseases: '',
  notes: ''
});

const genderOptions = computed(() => [
  { value: 'male', label: currentLang.value === 'ar' ? 'ذكر' : 'Male' },
  { value: 'female', label: currentLang.value === 'ar' ? 'أنثى' : 'Female' },
  { value: 'other', label: currentLang.value === 'ar' ? 'أخرى' : 'Other' }
]);

const bloodTypeOptions = computed(() => [
  { value: 'none', label: currentLang.value === 'ar' ? 'غير محدد' : 'Not Specified' },
  { value: 'A+', label: 'A+' },
  { value: 'A-', label: 'A-' },
  { value: 'B+', label: 'B+' },
  { value: 'B-', label: 'B-' },
  { value: 'AB+', label: 'AB+' },
  { value: 'AB-', label: 'AB-' },
  { value: 'O+', label: 'O+' },
  { value: 'O-', label: 'O-' }
]);

onMounted(async () => {
  try {
    const data = await patientService.get(patientId);
    form.value = {
      patient_id: data.patient_id,
      full_name: data.full_name,
      gender: data.gender,
      date_of_birth: data.date_of_birth,
      phone: data.phone || '',
      address: data.address || '',
      blood_type: data.blood_type || 'none',
      allergies: data.allergies || '',
      chronic_diseases: data.chronic_diseases || '',
      notes: data.notes || ''
    };
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to load patient data',
      color: 'red'
    });
    navigateTo('/patients');
  } finally {
    loading.value = false;
  }
});

const handleSubmit = async () => {
  submitting.value = true;
  try {
    const payload = { ...form.value };
    delete payload.patient_id; // prevent editing patient ID directly
    if (!payload.blood_type || payload.blood_type === 'none') {
      payload.blood_type = null;
    }
    
    await patientService.update(patientId, payload);
    
    toast.add({
      title: currentLang.value === 'ar' ? 'تم تحديث بيانات المريض بنجاح' : 'Patient updated successfully',
      color: 'green'
    });
    
    navigateTo('/patients');
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to update patient',
      color: 'red'
    });
  } finally {
    submitting.value = false;
  }
};
</script>
