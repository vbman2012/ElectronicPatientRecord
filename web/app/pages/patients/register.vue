<template>
  <div class="max-w-3xl mx-auto space-y-6">
    <!-- Breadcrumbs / Back button -->
    <div class="flex items-center gap-2">
      <UButton
        to="/patients"
        color="gray"
        variant="ghost"
        icon="i-heroicons-arrow-left"
        size="sm"
        class="rtl:rotate-180"
      >
        {{ currentLang === 'ar' ? 'العودة لقائمة المرضى' : 'Back to Patients' }}
      </UButton>
    </div>

    <!-- Title Header -->
    <div>
      <h1 class="text-2xl font-bold" style="color: var(--text-primary);">{{ t('add_patient') }}</h1>
      <p class="text-sm" style="color: var(--text-muted);">
        {{ currentLang === 'ar' ? 'أدخل البيانات الديموغرافية والطبية الأساسية للمريض' : 'Enter the demographic and base medical details to register a patient.' }}
      </p>
    </div>

    <!-- Registration Form -->
    <form @submit.prevent="handleSubmit" class="space-y-6 p-8 rounded-2xl shadow-xl theme-card">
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
            <UTextarea v-model="form.allergies" :placeholder="currentLang === 'ar' ? 'أدخل تفاصيل الحساسية الدوائية أو الغذائية إن وجدت...' : 'Enter details of allergies to medicines or food...'" />
          </UFormField>

          <UFormField :label="t('chronic_diseases')" name="chronic_diseases">
            <UTextarea v-model="form.chronic_diseases" :placeholder="currentLang === 'ar' ? 'أدخل الأمراض المزمنة (سكري، ضغط، ربو...)' : 'Enter chronic conditions (e.g. diabetes, hypertension)...'" />
          </UFormField>
        </div>

        <UFormField :label="t('notes')" name="notes">
          <UTextarea v-model="form.notes" :placeholder="currentLang === 'ar' ? 'أي ملاحظات عامة أخرى...' : 'Any other clinical/demographic details...'" />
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
          {{ t('register') }}
        </UButton>
      </div>
    </form>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue';
import { useI18n } from '~/composables/useI18n';
import { patientService } from '~/services/modules/patient';

const { t, currentLang } = useI18n();
const toast = useToast();

const submitting = ref(false);

const form = ref({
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

const handleSubmit = async () => {
  submitting.value = true;
  try {
    const payload = { ...form.value };
    if (!payload.blood_type || payload.blood_type === 'none') delete payload.blood_type; // clean empty values
    await patientService.create(payload);
    
    toast.add({
      title: currentLang.value === 'ar' ? 'تم تسجيل المريض بنجاح' : 'Patient registered successfully',
      color: 'green'
    });
    
    navigateTo('/patients');
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to register patient',
      color: 'red'
    });
  } finally {
    submitting.value = false;
  }
};
</script>
