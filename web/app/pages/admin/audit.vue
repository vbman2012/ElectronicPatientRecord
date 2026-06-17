<template>
  <div class="space-y-6">
    <!-- Header -->
    <div>
      <h1 class="text-2xl font-bold" style="color: var(--text-primary);">{{ currentLang === 'ar' ? 'سجل تتبع العمليات (Audit Trail)' : 'System Audit Trail' }}</h1>
      <p class="text-sm" style="color: var(--text-muted);">
        {{ currentLang === 'ar' ? 'سجل الأمان والعمليات الطبي لمراقبة كل تغيير أو فحص طبي أو تعديل على السجلات' : 'Comprehensive security and medical audit logs tracking all reads, updates, creations, and file uploads.' }}
      </p>
    </div>

    <!-- Filters Panel -->
    <div class="p-6 rounded-2xl gap-4 grid grid-cols-1 md:grid-cols-4 theme-card">
      <UFormField :label="currentLang === 'ar' ? 'تصفية حسب العملية' : 'Filter by Action'">
        <USelect v-model="filters.action" :items="actionOptions" @change="resetAndLoad" />
      </UFormField>

      <UFormField :label="currentLang === 'ar' ? 'تصفية حسب نوع البيانات' : 'Filter by Resource'">
        <USelect v-model="filters.entity_type" :items="entityTypeOptions" @change="resetAndLoad" />
      </UFormField>

      <div class="md:col-span-2 flex items-end">
        <UButton
          color="gray"
          variant="outline"
          icon="i-heroicons-x-mark"
          @click="clearFilters"
          block
        >
          {{ currentLang === 'ar' ? 'إعادة ضبط الفلاتر' : 'Clear Filters' }}
        </UButton>
      </div>
    </div>

    <!-- Loading State -->
    <div v-if="loading" class="p-8 rounded-2xl space-y-4 theme-card">
      <USkeleton class="h-8 w-1/4" style="background-color: var(--bg-surface-2);" />
      <USkeleton class="h-16 w-full" v-for="i in 4" :key="i" style="background-color: var(--bg-surface-2);" />
    </div>

    <!-- Audit Logs Table -->
    <div v-else class="space-y-4">
      <div v-if="logs.length === 0" class="text-center py-16 rounded-2xl theme-card">
        <UIcon name="i-heroicons-clipboard" class="w-12 h-12 mb-2" style="color: var(--text-faint);" />
        <p class="text-sm" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'لا توجد سجلات مطابقة للبحث' : 'No audit records match your filters.' }}</p>
      </div>

      <div v-else class="space-y-4">
        <div class="rounded-2xl overflow-hidden shadow-xl theme-card">
          <div class="overflow-x-auto">
            <table class="w-full border-collapse text-left rtl:text-right text-sm theme-table">
              <thead>
                <tr style="background-color: var(--bg-surface-2); border-bottom: 1px solid var(--border-color);">
                  <th class="p-4 font-semibold" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'العملية' : 'Action' }}</th>
                  <th class="p-4 font-semibold" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'نوع السجل' : 'Resource' }}</th>
                  <th class="p-4 font-semibold" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'التفاصيل والوصف' : 'Description' }}</th>
                  <th class="p-4 font-semibold" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'المستخدم' : 'User' }}</th>
                  <th class="p-4 font-semibold" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'عنوان IP' : 'IP Address' }}</th>
                  <th class="p-4 font-semibold" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'التوقيت' : 'Timestamp' }}</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="l in logs" :key="l.id" class="transition-colors hover-surface" style="border-bottom: 1px solid var(--border-subtle);">
                  <td class="p-4">
                    <span
                      class="px-2 py-0.5 rounded text-xs font-bold uppercase"
                      :style="getActionBadgeStyle(l.action)"
                    >
                      {{ l.action }}
                    </span>
                  </td>
                  <td class="p-4 text-xs font-mono capitalize" style="color: var(--text-muted);">{{ l.entity_type }}</td>
                  <td class="p-4 font-medium max-w-xs truncate md:max-w-md" :title="l.description" style="color: var(--text-secondary);">
                    {{ l.description }}
                  </td>
                  <td class="p-4 text-xs">
                    <div v-if="l.user" class="font-bold" style="color: var(--text-secondary);">
                      {{ l.user.full_name }}
                      <span class="block text-[10px] font-mono" style="color: var(--text-faint);">{{ l.user.email }}</span>
                    </div>
                    <span v-else class="italic" style="color: var(--text-muted);">{{ currentLang === 'ar' ? 'النظام' : 'System' }}</span>
                  </td>
                  <td class="p-4 font-mono text-xs" style="color: var(--text-faint);">{{ l.ip_address || 'local' }}</td>
                  <td class="p-4 text-xs font-semibold whitespace-nowrap" style="color: var(--text-muted);">
                    {{ formatDateTime(l.timestamp) }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- Pagination -->
        <div class="flex items-center justify-between gap-4">
          <div class="text-xs" style="color: var(--text-muted);">
            {{ currentLang === 'ar' ? `إجمالي السجلات: ${total}` : `Total entries: ${total}` }}
          </div>
          <div class="flex gap-2">
            <UButton
              color="gray"
              variant="ghost"
              icon="i-heroicons-chevron-left"
              class="rtl:rotate-180"
              :disabled="page <= 1"
              @click="changePage(page - 1)"
            >
              {{ currentLang === 'ar' ? 'السابق' : 'Previous' }}
            </UButton>
            <span class="px-3 py-1 rounded text-xs flex items-center justify-center font-bold" style="background-color: var(--bg-card); border: 1px solid var(--border-color); color: var(--text-secondary);">
              {{ page }}
            </span>
            <UButton
              color="gray"
              variant="ghost"
              icon="i-heroicons-chevron-right"
              class="rtl:rotate-180"
              :disabled="page * size >= total"
              @click="changePage(page + 1)"
            >
              {{ currentLang === 'ar' ? 'التالي' : 'Next' }}
            </UButton>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue';
import { useI18n } from '~/composables/useI18n';
import { auditService } from '~/services/modules/audit';

const { t, currentLang } = useI18n();
const toast = useToast();

const loading = ref(true);
const logs = ref([]);
const total = ref(0);
const page = ref(1);
const size = ref(25);

const filters = reactive({
  action: 'all',
  entity_type: 'all'
});

const actionOptions = computed(() => [
  { value: 'all', label: currentLang.value === 'ar' ? 'الكل' : 'All Actions' },
  { value: 'CREATE', label: 'CREATE' },
  { value: 'UPDATE', label: 'UPDATE' },
  { value: 'DELETE', label: 'DELETE' },
  { value: 'UPLOAD', label: 'UPLOAD' },
  { value: 'LOGIN', label: 'LOGIN' }
]);

const entityTypeOptions = computed(() => [
  { value: 'all', label: currentLang.value === 'ar' ? 'الكل' : 'All Resources' },
  { value: 'patient', label: 'Patient' },
  { value: 'visit', label: 'Visit' },
  { value: 'document', label: 'Document' },
  { value: 'sugar', label: 'Sugar Log' },
  { value: 'bp', label: 'BP Log' },
  { value: 'user', label: 'User' }
]);

const loadLogs = async () => {
  loading.value = true;
  try {
    const params = {
      page: page.value,
      size: size.value
    };
    if (filters.action && filters.action !== 'all') params.action = filters.action;
    if (filters.entity_type && filters.entity_type !== 'all') params.entity_type = filters.entity_type;

    const data = await auditService.getLogs(params);
    logs.value = data.items;
    total.value = data.total;
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to fetch audit logs',
      color: 'red'
    });
  } finally {
    loading.value = false;
  }
};

const resetAndLoad = () => {
  page.value = 1;
  loadLogs();
};

const clearFilters = () => {
  filters.action = 'all';
  filters.entity_type = 'all';
  resetAndLoad();
};

const changePage = (newPage) => {
  page.value = newPage;
  loadLogs();
};

onMounted(() => {
  loadLogs();
});

const getActionBadgeStyle = (action) => {
  const baseStyle = { borderRadius: '4px', padding: '2px 8px', fontSize: '10px', fontWeight: 'bold', textTransform: 'uppercase', border: '1px solid' };
  if (action === 'CREATE') return { ...baseStyle, backgroundColor: 'var(--color-success-dim)', color: 'var(--color-success)', borderColor: 'var(--color-success-dim)' };
  if (action === 'UPDATE') return { ...baseStyle, backgroundColor: 'var(--color-warning-dim)', color: 'var(--color-warning)', borderColor: 'var(--color-warning-dim)' };
  if (action === 'DELETE') return { ...baseStyle, backgroundColor: 'var(--color-danger-dim)', color: 'var(--color-danger)', borderColor: 'var(--color-danger-dim)' };
  if (action === 'UPLOAD') return { ...baseStyle, backgroundColor: 'var(--color-warning-dim)', color: 'var(--color-warning)', borderColor: 'var(--color-warning-dim)' };
  return { ...baseStyle, backgroundColor: 'var(--color-info-dim)', color: 'var(--color-info)', borderColor: 'var(--color-info-dim)' };
};

const formatDateTime = (dateStr) => {
  if (!dateStr) return '';
  return new Date(dateStr).toLocaleString(currentLang.value === 'ar' ? 'ar-EG' : 'en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit'
  });
};
</script>

<style scoped>
</style>
