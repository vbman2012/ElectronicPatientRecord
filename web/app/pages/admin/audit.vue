<template>
  <div class="space-y-6">
    <!-- Header -->
    <div>
      <h1 class="text-2xl font-bold text-slate-100">{{ currentLang === 'ar' ? 'سجل تتبع العمليات (Audit Trail)' : 'System Audit Trail' }}</h1>
      <p class="text-sm text-slate-400">
        {{ currentLang === 'ar' ? 'سجل الأمان والعمليات الطبي لمراقبة كل تغيير أو فحص طبي أو تعديل على السجلات' : 'Comprehensive security and medical audit logs tracking all reads, updates, creations, and file uploads.' }}
      </p>
    </div>

    <!-- Filters Panel -->
    <div class="p-6 bg-slate-900 border border-slate-800 rounded-2xl gap-4 grid grid-cols-1 md:grid-cols-4">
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
    <div v-if="loading" class="p-8 bg-slate-900 border border-slate-800 rounded-2xl space-y-4">
      <USkeleton class="h-8 w-1/4 bg-slate-800" />
      <USkeleton class="h-16 w-full bg-slate-800" v-for="i in 4" :key="i" />
    </div>

    <!-- Audit Logs Table -->
    <div v-else class="space-y-4">
      <div v-if="logs.length === 0" class="text-center py-16 bg-slate-900 border border-slate-800 rounded-2xl">
        <UIcon name="i-heroicons-clipboard" class="w-12 h-12 text-slate-700 mb-2" />
        <p class="text-sm text-slate-500">{{ currentLang === 'ar' ? 'لا توجد سجلات مطابقة للبحث' : 'No audit records match your filters.' }}</p>
      </div>

      <div v-else class="space-y-4">
        <div class="bg-slate-900 border border-slate-800 rounded-2xl overflow-hidden shadow-xl">
          <div class="overflow-x-auto">
            <table class="w-full border-collapse text-left rtl:text-right text-sm text-slate-300">
              <thead>
                <tr class="bg-slate-950 border-b border-slate-800 text-slate-400 font-semibold">
                  <th class="p-4">{{ currentLang === 'ar' ? 'العملية' : 'Action' }}</th>
                  <th class="p-4">{{ currentLang === 'ar' ? 'نوع السجل' : 'Resource' }}</th>
                  <th class="p-4">{{ currentLang === 'ar' ? 'التفاصيل والوصف' : 'Description' }}</th>
                  <th class="p-4">{{ currentLang === 'ar' ? 'المستخدم' : 'User' }}</th>
                  <th class="p-4">{{ currentLang === 'ar' ? 'عنوان IP' : 'IP Address' }}</th>
                  <th class="p-4">{{ currentLang === 'ar' ? 'التوقيت' : 'Timestamp' }}</th>
                </tr>
              </thead>
              <tbody class="divide-y divide-slate-850">
                <tr v-for="l in logs" :key="l.id" class="hover:bg-slate-850/50 transition-colors">
                  <td class="p-4">
                    <span
                      class="px-2 py-0.5 rounded text-xs font-bold uppercase"
                      :class="getActionBadgeClass(l.action)"
                    >
                      {{ l.action }}
                    </span>
                  </td>
                  <td class="p-4 text-xs font-mono text-slate-400 capitalize">{{ l.entity_type }}</td>
                  <td class="p-4 text-slate-200 font-medium max-w-xs truncate md:max-w-md" :title="l.description">
                    {{ l.description }}
                  </td>
                  <td class="p-4 text-xs">
                    <div v-if="l.user" class="font-bold text-slate-300">
                      {{ l.user.full_name }}
                      <span class="block text-[10px] text-slate-500 font-mono">{{ l.user.email }}</span>
                    </div>
                    <span v-else class="text-slate-500 italic">{{ currentLang === 'ar' ? 'النظام' : 'System' }}</span>
                  </td>
                  <td class="p-4 font-mono text-xs text-slate-500">{{ l.ip_address || 'local' }}</td>
                  <td class="p-4 text-xs text-slate-400 font-semibold whitespace-nowrap">
                    {{ formatDateTime(l.timestamp) }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- Pagination -->
        <div class="flex items-center justify-between gap-4">
          <div class="text-xs text-slate-500">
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
            <span class="px-3 py-1 bg-slate-900 border border-slate-800 rounded text-xs text-slate-300 flex items-center justify-center font-bold">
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

const getActionBadgeClass = (action) => {
  if (action === 'CREATE') return 'bg-green-500/10 text-green-400 border border-green-500/20';
  if (action === 'UPDATE') return 'bg-amber-500/10 text-amber-400 border border-amber-500/20';
  if (action === 'DELETE') return 'bg-red-500/10 text-red-400 border border-red-500/20';
  if (action === 'UPLOAD') return 'bg-yellow-500/10 text-yellow-400 border border-yellow-500/20';
  return 'bg-blue-500/10 text-blue-400 border border-blue-500/20';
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
.bg-slate-850 {
  background-color: #1e293b;
}
</style>
