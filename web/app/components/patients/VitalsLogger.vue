<template>
  <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
    <!-- Blood Sugar Section -->
    <div class="space-y-6">
      <div class="p-6 rounded-2xl space-y-4 shadow-lg theme-card">
        <div class="flex items-center justify-between pb-3" style="border-bottom: 1px solid var(--border-color);">
          <div class="flex items-center gap-2">
            <UIcon name="i-heroicons-fire" class="w-5 h-5 text-danger" />
            <h3 class="text-base font-bold" style="color: var(--text-primary);">
              {{ currentLang === 'ar' ? 'تسجيل قراءة السكر' : 'Log Blood Glucose' }}
            </h3>
          </div>
        </div>

        <form @submit.prevent="submitSugar" class="space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <UFormField :label="currentLang === 'ar' ? 'قيمة القراءة (mg/dL)' : 'Reading Value (mg/dL)'" name="sugar_value" required>
              <UInput v-model.number="sugarForm.reading_value" type="number" step="0.1" placeholder="120" class="w-full" required />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'نوع القياس' : 'Reading Type'" name="sugar_type" required>
              <USelect v-model="sugarForm.reading_type" :items="sugarTypeOptions" class="w-full" required />
            </UFormField>
          </div>

          <!-- Date and Time of actual read -->
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <UFormField :label="currentLang === 'ar' ? 'تاريخ القياس' : 'Reading Date'" name="reading_date" required>
              <UInput v-model="sugarForm.reading_date" type="date" class="w-full" required />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'وقت القياس' : 'Reading Time'" name="reading_time" required>
              <UInput v-model="sugarForm.reading_time" type="time" class="w-full" required />
            </UFormField>
          </div>

          <UFormField :label="t('notes')" name="notes">
            <UInput v-model="sugarForm.notes" placeholder="Notes..." class="w-full"/>
          </UFormField>

          <UButton type="submit" color="teal" block :loading="sugarSubmitting">
            {{ currentLang === 'ar' ? 'حفظ القراءة' : 'Log Sugar Value' }}
          </UButton>
        </form>
      </div>

      <!-- Glucose Logs List -->
      <div class="p-6 rounded-2xl space-y-4 theme-card">
        <h4 class="text-sm font-bold" style="color: var(--text-muted);">
          {{ currentLang === 'ar' ? 'سجل قراءات السكر السابقة' : 'Historical Sugar Logs' }}
        </h4>

        <div v-if="sugarLogs.length === 0" class="text-center py-12 rounded-xl" style="border: 1px dashed var(--border-color);">
          <p class="text-xs" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'لا توجد قراءات سكر مسجلة' : 'No sugar logs recorded.' }}</p>
        </div>

        <div v-else class="space-y-3 max-h-80 overflow-y-auto pr-1">
          <div
            v-for="log in sugarLogs"
            :key="log.id"
            class="p-4 rounded-xl flex items-center justify-between gap-4"
            style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);"
          >
            <div class="space-y-1">
              <div class="flex items-center gap-2">
                <span class="text-lg font-bold" style="color: var(--text-primary);">{{ log.reading_value }}</span>
                <span class="text-xs" style="color: var(--text-faint);">mg/dL</span>
                <span
                  class="px-2 py-0.5 rounded-full text-[10px] font-bold uppercase"
                  :style="getSugarStatusStyle(log.reading_value, log.reading_type)"
                >
                  {{ getSugarStatusLabel(log.reading_value, log.reading_type) }}
                </span>
              </div>
              <span class="text-xs block" style="color: var(--text-faint);">
                {{ formatSugarType(log.reading_type) }} | {{ formatDateTime(log.recorded_at) }}
              </span>
              <p v-if="log.notes" class="text-xs italic" style="color: var(--text-muted);">"{{ log.notes }}"</p>
            </div>
            <UButton
              color="red"
              variant="ghost"
              icon="i-heroicons-trash"
              size="xs"
              @click="deleteSugar(log.id)"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Blood Pressure Section -->
    <div class="space-y-6">
      <div class="p-6 rounded-2xl space-y-4 shadow-lg theme-card">
        <div class="flex items-center justify-between pb-3" style="border-bottom: 1px solid var(--border-color);">
          <div class="flex items-center gap-2">
            <UIcon name="i-heroicons-heart" class="w-5 h-5 text-danger" />
            <h3 class="text-base font-bold" style="color: var(--text-primary);">
              {{ currentLang === 'ar' ? 'تسجيل ضغط الدم والنبض' : 'Log Blood Pressure & Pulse' }}
            </h3>
          </div>
        </div>

        <form @submit.prevent="submitBp" class="space-y-4">
          <div class="grid grid-cols-3 gap-4">
            <UFormField :label="currentLang === 'ar' ? 'الانقباضي (Systolic)' : 'Systolic'" name="systolic" required>
              <UInput v-model.number="bpForm.systolic" type="number" placeholder="120" required />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'الانبساطي (Diastolic)' : 'Diastolic'" name="diastolic" required>
              <UInput v-model.number="bpForm.diastolic" type="number" placeholder="80" required />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'النبض (Pulse)' : 'Pulse'" name="pulse" required>
              <UInput v-model.number="bpForm.pulse" type="number" placeholder="72" required />
            </UFormField>
          </div>

          <!-- Date and Time of actual read -->
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <UFormField :label="currentLang === 'ar' ? 'تاريخ القياس' : 'Reading Date'" name="reading_date" required>
              <UInput v-model="bpForm.reading_date" type="date" class="w-full" required />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'وقت القياس' : 'Reading Time'" name="reading_time" required>
              <UInput v-model="bpForm.reading_time" type="time" class="w-full" required />
            </UFormField>
          </div>

          <UFormField :label="t('notes')" name="notes">
            <UInput v-model="bpForm.notes" placeholder="Notes..." class="w-full"/>
          </UFormField>

          <UButton type="submit" color="teal" block :loading="bpSubmitting">
            {{ currentLang === 'ar' ? 'حفظ القراءة' : 'Log BP & Pulse' }}
          </UButton>
        </form>
      </div>

      <!-- BP Logs List -->
      <div class="p-6 rounded-2xl space-y-4 theme-card">
        <h4 class="text-sm font-bold" style="color: var(--text-muted);">
          {{ currentLang === 'ar' ? 'سجل قراءات الضغط السابقة' : 'Historical BP Logs' }}
        </h4>

        <div v-if="bpLogs.length === 0" class="text-center py-12 rounded-xl" style="border: 1px dashed var(--border-color);">
          <p class="text-xs" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'لا توجد قراءات ضغط مسجلة' : 'No BP logs recorded.' }}</p>
        </div>

        <div v-else class="space-y-3 max-h-80 overflow-y-auto pr-1">
          <div
            v-for="log in bpLogs"
            :key="log.id"
            class="p-4 rounded-xl flex items-center justify-between gap-4"
            style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);"
          >
            <div class="space-y-1">
              <div class="flex items-center gap-2">
                <span class="text-lg font-bold" style="color: var(--text-primary);">{{ log.systolic }}/{{ log.diastolic }}</span>
                <span class="text-xs" style="color: var(--text-faint);">mmHg</span>
                <span class="text-xs flex items-center gap-1 ml-2" style="color: var(--text-muted);">
                  <UIcon name="i-heroicons-heart-solid" class="w-3.5 h-3.5 text-danger animate-pulse" />
                  {{ log.pulse }} bpm
                </span>
                <span
                  class="px-2 py-0.5 rounded-full text-[10px] font-bold uppercase"
                  :style="getBpStatusStyle(log.systolic, log.diastolic)"
                >
                  {{ getBpStatusLabel(log.systolic, log.diastolic) }}
                </span>
              </div>
              <span class="text-xs block" style="color: var(--text-faint);">
                {{ formatDateTime(log.recorded_at) }}
              </span>
              <p v-if="log.notes" class="text-xs italic" style="color: var(--text-muted);">"{{ log.notes }}"</p>
            </div>
            <UButton
              color="red"
              variant="ghost"
              icon="i-heroicons-trash"
              size="xs"
              @click="deleteBp(log.id)"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Confirm Delete Dialog -->
    <ConfirmDialog
      v-model:open="confirmOpen"
      :type="confirmType"
      :title="confirmTitle"
      :description="confirmDescription"
      :confirm-label="currentLang === 'ar' ? 'حذف' : 'Delete'"
      :cancel-label="currentLang === 'ar' ? 'إلغاء' : 'Cancel'"
      confirm-color="red"
      :loading="deleteLoading"
      @confirm="executeDelete"
    />
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useI18n } from '~/composables/useI18n';
import { trackerService } from '~/services/modules/tracker';

const props = defineProps({
  patientId: {
    type: String,
    required: true
  }
});

const { t, currentLang } = useI18n();
const toast = useToast();

const sugarLogs = ref([]);
const bpLogs = ref([]);

const sugarSubmitting = ref(false);
const bpSubmitting = ref(false);

const sugarForm = ref({
  reading_value: '',
  reading_type: 'fasting',
  notes: '',
  reading_date: '',
  reading_time: ''
});

const bpForm = ref({
  systolic: '',
  diastolic: '',
  pulse: '',
  notes: '',
  reading_date: '',
  reading_time: ''
});

const sugarTypeOptions = computed(() => [
  { value: 'fasting', label: currentLang.value === 'ar' ? 'صائم' : 'Fasting' },
  { value: 'postprandial', label: currentLang.value === 'ar' ? 'بعد الأكل' : 'Postprandial' },
  { value: 'bedtime', label: currentLang.value === 'ar' ? 'قبل النوم' : 'Bedtime' },
  { value: 'random', label: currentLang.value === 'ar' ? 'عشوائي' : 'Random' }
]);

const getCurrentDateTime = () => {
  const now = new Date();
  const year = now.getFullYear();
  const month = String(now.getMonth() + 1).padStart(2, '0');
  const day = String(now.getDate()).padStart(2, '0');
  const hours = String(now.getHours()).padStart(2, '0');
  const minutes = String(now.getMinutes()).padStart(2, '0');
  return {
    date: `${year}-${month}-${day}`,
    time: `${hours}:${minutes}`
  };
};

const loadVitals = async () => {
  try {
    sugarLogs.value = await trackerService.listSugar(props.patientId);
    bpLogs.value = await trackerService.listBp(props.patientId);
  } catch (error) {
    console.error('Failed to load vitals:', error);
  }
};

onMounted(() => {
  loadVitals();
  
  const current = getCurrentDateTime();
  sugarForm.value.reading_date = current.date;
  sugarForm.value.reading_time = current.time;
  
  bpForm.value.reading_date = current.date;
  bpForm.value.reading_time = current.time;
});

const formatSugarType = (type) => {
  const match = sugarTypeOptions.value.find(o => o.value === type);
  return match ? match.label : type;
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

// Vitals Diagnostic Logic
const getSugarStatusLabel = (val, type) => {
  if (type === 'fasting') {
    if (val < 100) return currentLang.value === 'ar' ? 'طبيعي' : 'Normal';
    if (val <= 125) return currentLang.value === 'ar' ? 'مقدمات سكري' : 'Prediabetes';
    return currentLang.value === 'ar' ? 'مرتفع' : 'Diabetic';
  } else {
    if (val < 140) return currentLang.value === 'ar' ? 'طبيعي' : 'Normal';
    if (val <= 199) return currentLang.value === 'ar' ? 'مقدمات سكري' : 'Prediabetes';
    return currentLang.value === 'ar' ? 'مرتفع' : 'Diabetic';
  }
};

const getSugarStatusStyle = (val, type) => {
  const label = getSugarStatusLabel(val, type);
  const baseStyle = { borderRadius: '9999px', padding: '2px 8px', fontSize: '10px', fontWeight: 'bold', textTransform: 'uppercase', border: '1px solid' };
  if (label === 'Normal' || label === 'طبيعي') return { ...baseStyle, backgroundColor: 'var(--color-success-dim)', color: 'var(--color-success)', borderColor: 'var(--color-success-dim)' };
  if (label === 'Prediabetes' || label === 'مقدمات سكري') return { ...baseStyle, backgroundColor: 'var(--color-warning-dim)', color: 'var(--color-warning)', borderColor: 'var(--color-warning-dim)' };
  return { ...baseStyle, backgroundColor: 'var(--color-danger-dim)', color: 'var(--color-danger)', borderColor: 'var(--color-danger-dim)' };
};

const getBpStatusLabel = (sys, dia) => {
  if (sys < 120 && dia < 80) return currentLang.value === 'ar' ? 'طبيعي' : 'Normal';
  if (sys <= 129 && dia < 80) return currentLang.value === 'ar' ? 'مرتفع قليلاً' : 'Elevated';
  if ((sys >= 130 && sys <= 139) || (dia >= 80 && dia <= 89)) return currentLang.value === 'ar' ? 'ضغط مرحلة 1' : 'Stage 1 HTN';
  return currentLang.value === 'ar' ? 'ضغط مرتفع جداً' : 'Stage 2 HTN';
};

const getBpStatusStyle = (sys, dia) => {
  const label = getBpStatusLabel(sys, dia);
  const baseStyle = { borderRadius: '9999px', padding: '2px 8px', fontSize: '10px', fontWeight: 'bold', textTransform: 'uppercase', border: '1px solid' };
  if (label === 'Normal' || label === 'طبيعي') return { ...baseStyle, backgroundColor: 'var(--color-success-dim)', color: 'var(--color-success)', borderColor: 'var(--color-success-dim)' };
  if (label === 'Elevated' || label === 'مرتفع قليلاً') return { ...baseStyle, backgroundColor: 'var(--color-warning-dim)', color: 'var(--color-warning)', borderColor: 'var(--color-warning-dim)' };
  return { ...baseStyle, backgroundColor: 'var(--color-danger-dim)', color: 'var(--color-danger)', borderColor: 'var(--color-danger-dim)' };
};

// Submit Actions
const submitSugar = async () => {
  sugarSubmitting.value = true;
  try {
    const dateTimeStr = `${sugarForm.value.reading_date}T${sugarForm.value.reading_time}:00`;
    const recordedAt = new Date(dateTimeStr).toISOString();

    const payload = {
      reading_value: sugarForm.value.reading_value,
      reading_type: sugarForm.value.reading_type,
      notes: sugarForm.value.notes,
      recorded_at: recordedAt
    };
    await trackerService.logSugar(props.patientId, payload);
    toast.add({
      title: currentLang.value === 'ar' ? 'تم تسجيل قراءة السكر' : 'Sugar reading logged successfully',
      color: 'green'
    });
    
    const current = getCurrentDateTime();
    sugarForm.value = {
      reading_value: '',
      reading_type: 'fasting',
      notes: '',
      reading_date: current.date,
      reading_time: current.time
    };
    loadVitals();
  } catch (error) {
    toast.add({ title: error.message || 'Failed to log sugar', color: 'red' });
  } finally {
    sugarSubmitting.value = false;
  }
};

const submitBp = async () => {
  bpSubmitting.value = true;
  try {
    const dateTimeStr = `${bpForm.value.reading_date}T${bpForm.value.reading_time}:00`;
    const recordedAt = new Date(dateTimeStr).toISOString();

    const payload = {
      systolic: bpForm.value.systolic,
      diastolic: bpForm.value.diastolic,
      pulse: bpForm.value.pulse,
      notes: bpForm.value.notes,
      recorded_at: recordedAt
    };
    await trackerService.logBp(props.patientId, payload);
    toast.add({
      title: currentLang.value === 'ar' ? 'تم تسجيل قراءة الضغط' : 'BP reading logged successfully',
      color: 'green'
    });
    
    const current = getCurrentDateTime();
    bpForm.value = {
      systolic: '',
      diastolic: '',
      pulse: '',
      notes: '',
      reading_date: current.date,
      reading_time: current.time
    };
    loadVitals();
  } catch (error) {
    toast.add({ title: error.message || 'Failed to log BP', color: 'red' });
  } finally {
    bpSubmitting.value = false;
  }
};

// Delete Actions
// Confirm dialog state
const confirmOpen = ref(false);
const confirmType = ref('danger');
const confirmTitle = ref('');
const confirmDescription = ref('');
const deleteLoading = ref(false);
const pendingDelete = ref({ type: null, id: null });

const showDeleteConfirm = (type, id) => {
  pendingDelete.value = { type, id };
  confirmType.value = 'danger';
  if (type === 'sugar') {
    confirmTitle.value = currentLang.value === 'ar' ? 'حذف قراءة السكر' : 'Delete Glucose Reading';
    confirmDescription.value = currentLang.value === 'ar'
      ? 'هل أنت متأكد من حذف هذه القراءة؟ لا يمكن التراجع عن هذا الإجراء.'
      : 'Are you sure you want to delete this glucose reading? This action cannot be undone.';
  } else {
    confirmTitle.value = currentLang.value === 'ar' ? 'حذف قراءة الضغط' : 'Delete BP Reading';
    confirmDescription.value = currentLang.value === 'ar'
      ? 'هل أنت متأكد من حذف هذه القراءة؟ لا يمكن التراجع عن هذا الإجراء.'
      : 'Are you sure you want to delete this blood pressure reading? This action cannot be undone.';
  }
  confirmOpen.value = true;
};

const executeDelete = async () => {
  if (!pendingDelete.value.id) return;

  deleteLoading.value = true;
  try {
    if (pendingDelete.value.type === 'sugar') {
      await trackerService.deleteSugar(props.patientId, pendingDelete.value.id);
    } else {
      await trackerService.deleteBp(props.patientId, pendingDelete.value.id);
    }
    toast.add({ title: currentLang.value === 'ar' ? 'تم الحذف' : 'Log deleted', color: 'green' });
    confirmOpen.value = false;
    loadVitals();
  } catch (error) {
    toast.add({ title: error.message || 'Failed to delete log', color: 'red' });
  } finally {
    deleteLoading.value = false;
    pendingDelete.value = { type: null, id: null };
  }
};

const deleteSugar = async (id) => {
  showDeleteConfirm('sugar', id);
};

const deleteBp = async (id) => {
  showDeleteConfirm('bp', id);
};
</script>

<style scoped>
</style>
