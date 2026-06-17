<template>
  <div class="space-y-6">
    <!-- Breadcrumbs / Actions -->
    <div class="flex items-center justify-between gap-4">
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
      
      <div class="flex gap-2">
        <UButton
          v-if="auth.isDoctor"
          color="teal"
          icon="i-heroicons-plus"
          @click="openVisitModal"
        >
          {{ t('add_visit') }}
        </UButton>
      </div>
    </div>

    <!-- Loading State -->
    <div v-if="loading" class="p-8 space-y-4 rounded-2xl theme-card">
      <USkeleton class="h-10 w-1/3" style="background-color: var(--bg-surface-2);" />
      <USkeleton class="h-24 w-full" style="background-color: var(--bg-surface-2);" />
    </div>

    <div v-else class="space-y-6">
      <!-- Patient Demographic Card -->
      <div class="p-6 rounded-2xl relative overflow-hidden shadow-xl theme-card" style="background: linear-gradient(135deg, var(--bg-surface) 0%, var(--bg-surface-2) 100%);">
        <div class="absolute top-0 right-0 w-48 h-48 rounded-full blur-3xl pointer-events-none bg-brand-soft"></div>

        <div class="flex flex-col md:flex-row justify-between gap-6">
          <div class="space-y-3">
            <div class="flex items-center gap-3">
              <h1 class="text-2xl font-bold" style="color: var(--text-primary);">{{ patient.full_name }}</h1>
              <span class="px-2 py-0.5 rounded text-xs font-bold badge-brand">
                {{ patient.patient_id }}
              </span>
            </div>

            <div class="grid grid-cols-2 md:grid-cols-4 gap-x-8 gap-y-2 text-sm" style="color: var(--text-muted);">
              <div>
                <span class="font-medium" style="color: var(--text-faint);">{{ t('gender') }}:</span>
                <span class="ml-1 capitalize" style="color: var(--text-secondary);">{{ formatGender(patient.gender) }}</span>
              </div>
              <div>
                <span class="font-medium" style="color: var(--text-faint);">{{ currentLang === 'ar' ? 'العمر' : 'Age' }}:</span>
                <span class="ml-1" style="color: var(--text-secondary);">{{ calculateAge(patient.date_of_birth) }}</span>
              </div>
              <div>
                <span class="font-medium" style="color: var(--text-faint);">{{ t('phone') }}:</span>
                <span class="ml-1" style="color: var(--text-secondary);">{{ patient.phone || '-' }}</span>
              </div>
              <div>
                <span class="font-medium" style="color: var(--text-faint);">{{ t('blood_type') }}:</span>
                <span class="ml-1 font-bold" style="color: var(--text-secondary);">{{ patient.blood_type || '-' }}</span>
              </div>
            </div>

            <div class="text-sm" style="color: var(--text-muted);">
              <span class="font-medium" style="color: var(--text-faint);">{{ t('address') }}:</span>
              <span class="ml-1" style="color: var(--text-secondary);">{{ patient.address || '-' }}</span>
            </div>
          </div>
        </div>
      </div>

      <!-- Allergies & Chronic Diseases Warning Panels -->
      <div v-if="patient.allergies || patient.chronic_diseases" class="grid grid-cols-1 md:grid-cols-2 gap-4">
        <!-- Allergies Banner -->
        <div v-if="patient.allergies" class="p-4 rounded-xl text-sm flex gap-3 bg-danger-dim text-danger" style="border: 1px solid var(--color-danger-dim);">
          <UIcon name="i-heroicons-exclamation-triangle" class="w-5 h-5 shrink-0" />
          <div>
            <span class="font-bold block mb-0.5">{{ t('allergies') }}</span>
            <p class="text-xs leading-relaxed" style="opacity: 0.9;">{{ patient.allergies }}</p>
          </div>
        </div>

        <!-- Chronic Disease Banner -->
        <div v-if="patient.chronic_diseases" class="p-4 rounded-xl text-sm flex gap-3 bg-warning-dim text-warning" style="border: 1px solid var(--color-warning-dim);">
          <UIcon name="i-heroicons-shield-exclamation" class="w-5 h-5 shrink-0" />
          <div>
            <span class="font-bold block mb-0.5">{{ t('chronic_diseases') }}</span>
            <p class="text-xs leading-relaxed" style="opacity: 0.9;">{{ patient.chronic_diseases }}</p>
          </div>
        </div>
      </div>

      <!-- Tab Selection -->
      <div style="border-bottom: 1px solid var(--border-color);">
        <nav class="flex gap-6">
          <button
            v-for="tab in tabs"
            :key="tab.id"
            @click="activeTab = tab.id"
            class="pb-4 text-sm font-semibold transition-colors relative"
            :class="activeTab === tab.id ? 'text-brand' : ''"
            :style="activeTab !== tab.id ? { color: 'var(--text-muted)' } : {}"
            @mouseenter="activeTab !== tab.id && $event.target.style.setProperty('color', 'var(--text-secondary)')"
            @mouseleave="activeTab !== tab.id && $event.target.style.setProperty('color', 'var(--text-muted)')"
          >
            {{ tab.label }}
            <span
              v-if="activeTab === tab.id"
              class="absolute bottom-0 left-0 right-0 h-0.5 rounded-full"
              style="background-color: var(--brand-teal);"
            ></span>
          </button>
        </nav>
      </div>

      <!-- Tab Content: Timeline -->
      <div v-if="activeTab === 'timeline'" class="space-y-6">
        <h2 class="text-lg font-bold" style="color: var(--text-secondary);">{{ t('timeline') }}</h2>

        <div v-if="timeline.length === 0" class="text-center py-16 rounded-2xl theme-card">
          <UIcon name="i-heroicons-queue-list" class="w-12 h-12 mb-2" style="color: var(--text-faint);" />
          <p class="text-sm" style="color: var(--text-muted);">
            {{ currentLang === 'ar' ? 'السجل الطبي فارغ حالياً للمريض' : 'This patient\'s timeline is currently empty.' }}
          </p>
        </div>

        <div v-else class="relative ml-4 pl-6 space-y-8 rtl:ml-0 rtl:mr-4 rtl:pl-0 rtl:pr-6" style="border-left: 1px solid var(--border-color);">
          <div v-for="event in timeline" :key="event.id" class="relative">
            <!-- Event Icon Placement -->
            <span class="absolute -left-10 top-0 flex items-center justify-center w-8 h-8 rounded-full rtl:-left-0 rtl:-right-10" style="background-color: var(--bg-surface); border: 1px solid var(--border-color); color: var(--text-muted);">
              <UIcon :name="getEventIcon(event.event_type)" :class="getEventIconColor(event.event_type)" class="w-4 h-4" />
            </span>

            <!-- Event Card -->
            <div class="p-6 rounded-2xl transition-colors space-y-4 theme-card" style="border: 1px solid var(--border-color);" @mouseenter="$event.currentTarget.style.borderColor = 'var(--border-strong)'" @mouseleave="$event.currentTarget.style.borderColor = 'var(--border-color)'">
              <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-3" style="border-bottom: 1px solid var(--border-subtle);">
                <div>
                  <h4 class="text-base font-bold" style="color: var(--text-primary);">{{ event.title }}</h4>
                  <span class="text-xs block mt-0.5" style="color: var(--text-faint);">{{ event.subtitle }}</span>
                </div>
                <div class="flex items-center gap-3">
                  <span class="text-xs font-semibold" style="color: var(--text-muted);">{{ formatDateTime(event.date) }}</span>
                  <!-- Edit/Delete Actions for Doctors on Visits -->
                  <div v-if="event.event_type === 'visit' && auth.isDoctor" class="flex gap-1">
                    <UButton
                      color="gray"
                      variant="ghost"
                      icon="i-heroicons-trash"
                      size="xs"
                      @click="deleteVisit(event.id)"
                    />
                  </div>
                </div>
              </div>

              <!-- Details Area based on type -->
              <div v-if="event.event_type === 'visit'" class="space-y-3 text-sm leading-relaxed" style="color: var(--text-secondary);">
                <div v-if="event.details.symptoms">
                  <span class="text-xs font-semibold block mb-0.5" style="color: var(--text-faint);">{{ currentLang === 'ar' ? 'الأعراض والشكوى' : 'Symptoms' }}</span>
                  <p class="whitespace-pre-line">{{ event.details.symptoms }}</p>
                </div>
                <div v-if="event.details.treatment">
                  <span class="text-xs font-semibold block mb-0.5" style="color: var(--text-faint);">{{ currentLang === 'ar' ? 'العلاج الموصى به' : 'Treatment' }}</span>
                  <p class="whitespace-pre-line">{{ event.details.treatment }}</p>
                </div>
                <div v-if="event.details.prescription">
                  <span class="text-xs font-semibold block mb-0.5" style="color: var(--text-faint);">{{ currentLang === 'ar' ? 'الروشتة الدوائية' : 'Prescription' }}</span>
                  <p class="whitespace-pre-line font-mono text-brand">{{ event.details.prescription }}</p>
                </div>
                <div v-if="event.details.notes">
                  <span class="text-xs font-semibold block mb-0.5" style="color: var(--text-faint);">{{ t('notes') }}</span>
                  <p class="text-xs whitespace-pre-line" style="color: var(--text-muted);">{{ event.details.notes }}</p>
                </div>
              </div>

              <!-- Documents placeholder details -->
              <div v-else-if="event.event_type === 'document'" class="text-sm" style="color: var(--text-secondary);">
                <p>{{ event.details.notes || '-' }}</p>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Tab Content: Vitals -->
      <div v-else-if="activeTab === 'vitals'" class="space-y-6">
        <PatientsVitalsLogger :patient-id="patientId" />
      </div>

      <!-- Tab Content: Documents -->
      <div v-else-if="activeTab === 'documents'" class="space-y-6">
        <DocumentsDocumentDrive :patient-id="patientId" />
      </div>
    </div>

    <!-- New Consult Visit Modal -->
    <UModal v-model:open="visitModalOpen">
      <template #content>
        <div class="p-6 rounded-xl space-y-6 theme-modal">
          <div>
            <h3 class="text-lg font-bold" style="color: var(--text-primary);">{{ t('add_visit') }}</h3>
            <p class="text-xs mt-1" style="color: var(--text-muted);">
              {{ currentLang === 'ar' ? 'سجل الأعراض والتشخيص الطبي والعلاج والروشتة' : 'Record consultation details, diagnostics, treatment plan, and prescription.' }}
            </p>
          </div>

          <form @submit.prevent="handleVisitSubmit" class="space-y-4">
            <UFormField :label="currentLang === 'ar' ? 'الأعراض والشكوى' : 'Symptoms'" name="symptoms">
              <UTextarea v-model="visitForm.symptoms" placeholder="Cough, high fever..." />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'التشخيص الطبي' : 'Diagnosis'" name="diagnosis" required>
              <UTextarea v-model="visitForm.diagnosis" placeholder="Viral infection..." required />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'العلاج الموصى به' : 'Treatment Plan'" name="treatment">
              <UTextarea v-model="visitForm.treatment" placeholder="Rest for 3 days..." />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'الروشتة الطبية' : 'Prescription'" name="prescription">
              <UTextarea v-model="visitForm.prescription" placeholder="Paracetamol 500mg tid..." />
            </UFormField>

            <UFormField :label="t('notes')" name="notes">
              <UTextarea v-model="visitForm.notes" placeholder="General consult remarks..." />
            </UFormField>

            <div class="flex justify-end gap-3 pt-4" style="border-top: 1px solid var(--border-color);">
              <UButton color="gray" variant="ghost" @click="visitModalOpen = false">
                {{ t('cancel') }}
              </UButton>
              <UButton type="submit" color="teal" :loading="visitSubmitting">
                {{ t('save') }}
              </UButton>
            </div>
          </form>
        </div>
      </template>
    </UModal>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useRoute } from 'vue-router';
import { useAuthStore } from '~/stores/auth';
import { useI18n } from '~/composables/useI18n';
import { patientService } from '~/services/modules/patient';
import { visitService } from '~/services/modules/visit';

const route = useRoute();
const auth = useAuthStore();
const { t, currentLang } = useI18n();
const toast = useToast();

const patientId = route.params.id;
const loading = ref(true);
const patient = ref(null);
const timeline = ref([]);
const activeTab = ref('timeline');

const visitModalOpen = ref(false);
const visitSubmitting = ref(false);
const visitForm = ref({
  symptoms: '',
  diagnosis: '',
  treatment: '',
  prescription: '',
  notes: ''
});

const tabs = computed(() => [
  { id: 'timeline', label: t('timeline') },
  { id: 'vitals', label: t('vitals') },
  { id: 'documents', label: t('documents') }
]);

const loadData = async () => {
  try {
    patient.value = await patientService.get(patientId);
    timeline.value = await visitService.getTimeline(patientId);
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to load patient records',
      color: 'red'
    });
    navigateTo('/patients');
  } finally {
    loading.value = false;
  }
};

onMounted(() => {
  loadData();
});

const calculateAge = (dob) => {
  if (!dob) return '';
  const birthDate = new Date(dob);
  const today = new Date();
  let age = today.getFullYear() - birthDate.getFullYear();
  const m = today.getMonth() - birthDate.getMonth();
  if (m < 0 || (m === 0 && today.getDate() < birthDate.getDate())) {
    age--;
  }
  return currentLang.value === 'ar' ? `${age} سنة` : `${age} years`;
};

const formatGender = (gender) => {
  if (gender === 'male') return currentLang.value === 'ar' ? 'ذكر' : 'Male';
  if (gender === 'female') return currentLang.value === 'ar' ? 'أنثى' : 'Female';
  return currentLang.value === 'ar' ? 'أخرى' : 'Other';
};

const formatDateTime = (dateStr) => {
  if (!dateStr) return '';
  const utcStr = dateStr.endsWith('Z') || dateStr.includes('+') ? dateStr : dateStr + 'Z';
  return new Date(utcStr).toLocaleString(currentLang.value === 'ar' ? 'ar-EG' : 'en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
};

const getEventIcon = (type) => {
  if (type === 'visit') return 'i-heroicons-clipboard-document-text';
  if (type === 'document') return 'i-heroicons-document';
  if (type === 'sugar') return 'i-heroicons-fire';
  return 'i-heroicons-heart';
};

const getEventIconColor = (type) => {
  if (type === 'visit') return 'text-teal-400';
  if (type === 'document') return 'text-yellow-400';
  if (type === 'sugar') return 'text-red-400';
  return 'text-rose-400';
};

const openVisitModal = () => {
  visitForm.value = {
    symptoms: '',
    diagnosis: '',
    treatment: '',
    prescription: '',
    notes: ''
  };
  visitModalOpen.value = true;
};

const handleVisitSubmit = async () => {
  visitSubmitting.value = true;
  try {
    const payload = {
      ...visitForm.value,
      date: new Date().toISOString()
    };
    await visitService.create(patientId, payload);
    toast.add({
      title: currentLang.value === 'ar' ? 'تم تسجيل الزيارة بنجاح' : 'Visit recorded successfully',
      color: 'green'
    });
    visitModalOpen.value = false;
    loadData();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to record visit',
      color: 'red'
    });
  } finally {
    visitSubmitting.value = false;
  }
};

const deleteVisit = async (visitId) => {
  if (!confirm(currentLang.value === 'ar' ? 'هل أنت متأكد من رغبتك في حذف هذه الزيارة الطبية؟' : 'Are you sure you want to delete this clinical visit?')) return;
  try {
    await visitService.delete(patientId, visitId);
    toast.add({
      title: currentLang.value === 'ar' ? 'تم حذف الزيارة بنجاح' : 'Visit deleted successfully',
      color: 'green'
    });
    loadData();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to delete visit',
      color: 'red'
    });
  }
};
</script>
