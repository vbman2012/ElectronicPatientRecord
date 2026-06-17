<template>
  <div class="space-y-6">
    <!-- Welcome Panel -->
    <div class="p-6 rounded-2xl flex flex-col md:flex-row md:items-center justify-between gap-4" style="background: linear-gradient(135deg, var(--bg-surface) 0%, var(--bg-surface-2) 100%); border: 1px solid var(--border-color);">
      <div>
        <h1 class="text-2xl font-bold mb-1" style="color: var(--text-primary);">
          {{ currentLang === 'ar' ? 'أهلاً بك، ' : 'Welcome, ' }}{{ auth.user?.full_name }}
        </h1>
        <p class="text-sm" style="color: var(--text-muted);">
          {{ currentLang === 'ar' ? 'سجل الوصول الطبي والملفات الصحية الإلكترونية' : 'Access electronic health records and track clinical progress.' }}
        </p>
      </div>
      <div>
        <span class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full text-xs font-semibold badge-brand">
          <UIcon name="i-heroicons-shield-check" class="w-4 h-4" />
          {{ auth.user?.role?.toUpperCase() }}
        </span>
      </div>
    </div>

    <!-- Loading State -->
    <div v-if="loading" class="grid grid-cols-1 md:grid-cols-4 gap-6">
      <USkeleton v-for="i in 4" :key="i" class="h-32 rounded-2xl" style="background-color: var(--bg-card); border: 1px solid var(--border-color);" />
    </div>

    <div v-else class="space-y-6">
      <!-- Status Widgets -->
      <div class="grid grid-cols-1 md:grid-cols-4 gap-6">
        <div class="p-6 rounded-2xl transition-colors flex flex-col justify-between card-bg" style="border: 1px solid var(--border-color);" :style="{ '--hover-border': 'var(--border-strong)' }" @mouseenter="$event.currentTarget.style.borderColor = 'var(--border-strong)'" @mouseleave="$event.currentTarget.style.borderColor = 'var(--border-color)'">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium" style="color: var(--text-muted);">{{ t('total_patients') }}</span>
            <UIcon name="i-heroicons-users" class="w-6 h-6 text-brand" />
          </div>
          <div>
            <span class="text-3xl font-bold" style="color: var(--text-primary);">{{ summary.total_patients }}</span>
          </div>
        </div>

        <div class="p-6 rounded-2xl transition-colors flex flex-col justify-between card-bg" style="border: 1px solid var(--border-color);" @mouseenter="$event.currentTarget.style.borderColor = 'var(--border-strong)'" @mouseleave="$event.currentTarget.style.borderColor = 'var(--border-color)'">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium" style="color: var(--text-muted);">{{ t('active_encounters') }}</span>
            <UIcon name="i-heroicons-calendar-days" class="w-6 h-6 text-info" />
          </div>
          <div>
            <span class="text-3xl font-bold" style="color: var(--text-primary);">{{ summary.visits_today }}</span>
          </div>
        </div>

        <div class="p-6 rounded-2xl transition-colors flex flex-col justify-between card-bg" style="border: 1px solid var(--border-color);" @mouseenter="$event.currentTarget.style.borderColor = 'var(--border-strong)'" @mouseleave="$event.currentTarget.style.borderColor = 'var(--border-color)'">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium" style="color: var(--text-muted);">
              {{ currentLang === 'ar' ? 'تحذيرات المؤشرات الحيوية' : 'Abnormal Readings' }}
            </span>
            <UIcon name="i-heroicons-exclamation-triangle" class="w-6 h-6 text-danger" />
          </div>
          <div>
            <span class="text-3xl font-bold" style="color: var(--text-primary);">{{ summary.abnormal_vitals_count }}</span>
          </div>
        </div>

        <div class="p-6 rounded-2xl transition-colors flex flex-col justify-between card-bg" style="border: 1px solid var(--border-color);" @mouseenter="$event.currentTarget.style.borderColor = 'var(--border-strong)'" @mouseleave="$event.currentTarget.style.borderColor = 'var(--border-color)'">
          <div class="flex items-center justify-between mb-4">
            <span class="text-sm font-medium" style="color: var(--text-muted);">{{ t('recent_uploads') }}</span>
            <UIcon name="i-heroicons-document-arrow-up" class="w-6 h-6 text-warning" />
          </div>
          <div>
            <span class="text-3xl font-bold" style="color: var(--text-primary);">{{ summary.total_documents }}</span>
          </div>
        </div>
      </div>

      <!-- Activity Panel -->
      <div class="p-6 rounded-2xl space-y-4 card-bg" style="border: 1px solid var(--border-color);">
        <h2 class="text-lg font-bold" style="color: var(--text-secondary);">{{ t('recent_activity') }}</h2>

        <div v-if="summary.recent_activities?.length === 0" class="text-center py-12 rounded-xl" style="border: 1px dashed var(--border-color);">
          <UIcon name="i-heroicons-clipboard" class="w-12 h-12 mb-2" style="color: var(--text-faint);" />
          <p class="text-sm" style="color: var(--text-muted);">{{ t('no_activities') }}</p>
        </div>

        <div v-else style="border-top: 1px solid var(--border-color);">
          <div
            v-for="(activity, index) in summary.recent_activities"
            :key="activity.id"
            class="py-4 flex flex-col sm:flex-row justify-between gap-4 first:pt-0 last:pb-0"
            :style="index !== summary.recent_activities.length - 1 ? { borderBottom: '1px solid var(--border-color)' } : {}"
          >
            <div class="space-y-1">
              <div class="flex items-center gap-2">
                <span
                  class="px-2 py-0.5 rounded-full text-[10px] font-bold uppercase"
                  :style="getActivityBadgeStyle(activity.action)"
                >
                  {{ activity.action }}
                </span>
                <span class="text-sm font-medium" style="color: var(--text-secondary);">{{ activity.description }}</span>
              </div>
              <div class="text-xs flex items-center gap-2" style="color: var(--text-faint);">
                <span>{{ currentLang === 'ar' ? 'بواسطة:' : 'By:' }} {{ activity.user?.full_name || 'System' }}</span>
                <span>•</span>
                <span>IP: {{ activity.ip_address || 'local' }}</span>
              </div>
            </div>
            <div class="text-xs shrink-0 font-semibold self-start sm:self-center" style="color: var(--text-muted);">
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

const getActivityBadgeStyle = (action) => {
  const baseStyle = { borderRadius: '9999px', padding: '2px 8px', fontSize: '10px', fontWeight: 'bold', textTransform: 'uppercase' };
  if (action === 'CREATE') return { ...baseStyle, backgroundColor: 'var(--color-success-dim)', color: 'var(--color-success)', border: '1px solid var(--color-success-dim)' };
  if (action === 'UPDATE') return { ...baseStyle, backgroundColor: 'var(--color-warning-dim)', color: 'var(--color-warning)', border: '1px solid var(--color-warning-dim)' };
  if (action === 'DELETE') return { ...baseStyle, backgroundColor: 'var(--color-danger-dim)', color: 'var(--color-danger)', border: '1px solid var(--color-danger-dim)' };
  if (action === 'UPLOAD') return { ...baseStyle, backgroundColor: 'var(--color-warning-dim)', color: 'var(--color-warning)', border: '1px solid var(--color-warning-dim)' };
  return { ...baseStyle, backgroundColor: 'var(--color-info-dim)', color: 'var(--color-info)', border: '1px solid var(--color-info-dim)' };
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
</style>
