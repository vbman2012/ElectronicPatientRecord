<template>
  <div class="space-y-6">
    <!-- Welcome Panel -->
    <div class="p-6 rounded-2xl bg-gradient-to-r from-slate-900 to-slate-850 border border-slate-800 flex flex-col md:flex-row md:items-center justify-between gap-4">
      <div>
        <h1 class="text-2xl font-bold text-slate-100 mb-1">
          {{ currentLang === 'ar' ? 'أهلاً بك، ' : 'Welcome, ' }}{{ auth.user?.full_name }}
        </h1>
        <p class="text-sm text-slate-400">
          {{ currentLang === 'ar' ? 'سجل الوصول الطبي والملفات الصحية الإلكترونية' : 'Access electronic health records and track clinical progress.' }}
        </p>
      </div>
      <div>
        <span class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full text-xs font-semibold bg-teal-500/10 text-teal-400 border border-teal-500/20">
          <UIcon name="i-heroicons-shield-check" class="w-4 h-4" />
          {{ auth.user?.role?.toUpperCase() }}
        </span>
      </div>
    </div>

    <!-- Loading State -->
    <div v-if="loading" class="grid grid-cols-1 md:grid-cols-4 gap-6">
      <USkeleton v-for="i in 4" :key="i" class="h-32 bg-slate-900 border border-slate-800 rounded-2xl" />
    </div>

    <div v-else class="space-y-6">
      <!-- Status Widgets -->
      <div class="grid grid-cols-1 md:grid-cols-4 gap-6">
        <div class="p-6 rounded-2xl bg-slate-900 border border-slate-800/80 hover:border-slate-700/60 transition-colors flex flex-col justify-between">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium text-slate-400">{{ t('total_patients') }}</span>
            <UIcon name="i-heroicons-users" class="w-6 h-6 text-teal-400" />
          </div>
          <div>
            <span class="text-3xl font-bold text-slate-100">{{ summary.total_patients }}</span>
          </div>
        </div>

        <div class="p-6 rounded-2xl bg-slate-900 border border-slate-800/80 hover:border-slate-700/60 transition-colors flex flex-col justify-between">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium text-slate-400">{{ t('active_encounters') }}</span>
            <UIcon name="i-heroicons-calendar-days" class="w-6 h-6 text-cyan-400" />
          </div>
          <div>
            <span class="text-3xl font-bold text-slate-100">{{ summary.visits_today }}</span>
          </div>
        </div>

        <div class="p-6 rounded-2xl bg-slate-900 border border-slate-800/80 hover:border-slate-700/60 transition-colors flex flex-col justify-between">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium text-slate-400">
              {{ currentLang === 'ar' ? 'تحذيرات المؤشرات الحيوية' : 'Abnormal Readings' }}
            </span>
            <UIcon name="i-heroicons-exclamation-triangle" class="w-6 h-6 text-red-400" />
          </div>
          <div>
            <span class="text-3xl font-bold text-slate-100">{{ summary.abnormal_vitals_count }}</span>
          </div>
        </div>

        <div class="p-6 rounded-2xl bg-slate-900 border border-slate-800/80 hover:border-slate-700/60 transition-colors flex flex-col justify-between">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium text-slate-400">{{ t('recent_uploads') }}</span>
            <UIcon name="i-heroicons-document-arrow-up" class="w-6 h-6 text-yellow-400" />
          </div>
          <div>
            <span class="text-3xl font-bold text-slate-100">{{ summary.total_documents }}</span>
          </div>
        </div>
      </div>

      <!-- Activity Panel -->
      <div class="p-6 rounded-2xl bg-slate-900 border border-slate-800 space-y-4">
        <h2 class="text-lg font-bold text-slate-200">{{ t('recent_activity') }}</h2>
        
        <div v-if="summary.recent_activities?.length === 0" class="text-center py-12 border border-dashed border-slate-850 rounded-xl">
          <UIcon name="i-heroicons-clipboard" class="w-12 h-12 text-slate-600 mb-2" />
          <p class="text-sm text-slate-500">{{ t('no_activities') }}</p>
        </div>

        <div v-else class="divide-y divide-slate-800">
          <div
            v-for="activity in summary.recent_activities"
            :key="activity.id"
            class="py-4 flex flex-col sm:flex-row justify-between gap-4 first:pt-0 last:pb-0"
          >
            <div class="space-y-1">
              <div class="flex items-center gap-2">
                <span
                  class="px-2 py-0.5 rounded-full text-[10px] font-bold uppercase"
                  :class="getActivityBadgeClass(activity.action)"
                >
                  {{ activity.action }}
                </span>
                <span class="text-sm font-medium text-slate-200">{{ activity.description }}</span>
              </div>
              <div class="text-xs text-slate-500 flex items-center gap-2">
                <span>{{ currentLang === 'ar' ? 'بواسطة:' : 'By:' }} {{ activity.user?.full_name || 'System' }}</span>
                <span>•</span>
                <span>IP: {{ activity.ip_address || 'local' }}</span>
              </div>
            </div>
            <div class="text-xs text-slate-400 shrink-0 font-semibold self-start sm:self-center">
              {{ formatDateTime(activity.timestamp) }}
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import { useAuthStore } from '~/stores/auth';
import { useI18n } from '~/composables/useI18n';
import { dashboardService } from '~/services/modules/dashboard';

const auth = useAuthStore();
const { t, currentLang } = useI18n();

const loading = ref(true);
const summary = ref({
  total_patients: 0,
  visits_today: 0,
  total_documents: 0,
  abnormal_vitals_count: 0,
  recent_activities: []
});

const loadSummary = async () => {
  try {
    const data = await dashboardService.getSummary();
    summary.value = data;
  } catch (error) {
    console.error('Failed to load dashboard summary:', error);
  } finally {
    loading.value = false;
  }
};

onMounted(() => {
  loadSummary();
});

const getActivityBadgeClass = (action) => {
  if (action === 'CREATE') return 'bg-green-500/10 text-green-400 border border-green-500/20';
  if (action === 'UPDATE') return 'bg-amber-500/10 text-amber-400 border border-amber-500/20';
  if (action === 'DELETE') return 'bg-red-500/10 text-red-400 border border-red-500/20';
  if (action === 'UPLOAD') return 'bg-yellow-500/10 text-yellow-400 border border-yellow-500/20';
  return 'bg-blue-500/10 text-blue-400 border border-blue-500/20'; // LOGIN, etc
};

const formatDateTime = (dateStr) => {
  if (!dateStr) return '';
  return new Date(dateStr).toLocaleString(currentLang.value === 'ar' ? 'ar-EG' : 'en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
};
</script>

<style scoped>
.bg-slate-850 {
  background-color: #1e293b;
}
</style>
