<template>
  <UModal v-model:open="isOpen" :dismissible="!loading" :ui="{ wrapper: 'z-50', inner: 'max-w-md w-full' }">
    <template #content>
      <div class="relative overflow-hidden rounded-2xl theme-modal">
        <!-- Animated Background Gradient -->
        <div class="absolute inset-0 opacity-10 pointer-events-none" :class="gradientClass" />

        <!-- Icon Header with Animation -->
        <div class="relative pt-8 pb-4 px-6 text-center">
          <div class="relative inline-flex items-center justify-center">
            <!-- Pulsing ring animation -->
            <div class="absolute inset-0 rounded-full animate-ping opacity-20" :class="iconBgClass" />
            <!-- Icon container -->
            <div
              class="relative w-16 h-16 rounded-2xl flex items-center justify-center shadow-lg"
              :class="iconContainerClass"
            >
              <UIcon :name="iconName" class="w-8 h-8" :class="iconClass" />
            </div>
          </div>

          <!-- Title -->
          <h3 class="mt-5 text-xl font-bold tracking-tight" style="color: var(--text-primary);">
            {{ title || defaultTitle }}
          </h3>

          <!-- Description -->
          <p class="mt-2 text-sm leading-relaxed" style="color: var(--text-muted);">
            {{ description || defaultDescription }}
          </p>
        </div>

        <!-- Action Buttons -->
        <div class="relative px-6 pb-6 pt-2 flex flex-col sm:flex-row gap-3" :class="rtlDirection">
          <UButton
            color="gray"
            variant="ghost"
            :label="cancelLabel || t('cancel')"
            :disabled="loading"
            class="flex-1 order-2 sm:order-1"
            @click="onCancel"
          />
          <UButton
            :color="confirmColor"
            :variant="confirmVariant"
            :label="confirmLabel || t('confirm')"
            :loading="loading"
            :disabled="loading"
            class="flex-1 order-1 sm:order-2 font-semibold"
            @click="onConfirm"
          />
        </div>
      </div>
    </template>
  </UModal>
</template>

<script setup>
import { computed } from 'vue';
import { useI18n } from '~/composables/useI18n';

const props = defineProps({
  open: { type: Boolean, default: false },
  type: {
    type: String,
    default: 'warning',
    validator: (value) => ['danger', 'warning', 'info', 'success'].includes(value),
  },
  title: { type: String, default: '' },
  description: { type: String, default: '' },
  confirmLabel: { type: String, default: '' },
  cancelLabel: { type: String, default: '' },
  loading: { type: Boolean, default: false },
  confirmColor: {
    type: String,
    default: 'red',
    validator: (value) => ['red', 'orange', 'blue', 'green', 'teal', 'gray'].includes(value),
  },
  confirmVariant: {
    type: String,
    default: 'solid',
    validator: (value) => ['solid', 'soft', 'outline', 'ghost'].includes(value),
  },
});

const emit = defineEmits(['update:open', 'confirm', 'cancel']);

const { t, currentLang } = useI18n();

const isOpen = computed({
  get: () => props.open,
  set: (value) => emit('update:open', value),
});

const rtlDirection = computed(() => ({
  'rtl:flex-row-reverse': currentLang.value === 'ar',
}));

// Type-based styling configurations
const typeConfig = {
  danger: {
    icon: 'i-heroicons-exclamation-triangle',
    iconClass: 'text-red-500',
    iconBgClass: 'bg-red-500',
    iconContainerClass: 'bg-red-500/10 border border-red-500/20',
    gradientClass: 'bg-gradient-to-br from-red-500 to-orange-600',
    defaultTitle: { ar: 'تأكيد الحذف', en: 'Confirm Deletion' },
    defaultDescription: { ar: 'هل أنت متأكد؟ لا يمكن التراجع عن هذا الإجراء.', en: 'Are you sure? This action cannot be undone.' },
  },
  warning: {
    icon: 'i-heroicons-exclamation-circle',
    iconClass: 'text-amber-500',
    iconBgClass: 'bg-amber-500',
    iconContainerClass: 'bg-amber-500/10 border border-amber-500/20',
    gradientClass: 'bg-gradient-to-br from-amber-400 to-orange-500',
    defaultTitle: { ar: 'تنبيه', en: 'Warning' },
    defaultDescription: { ar: 'هل تريد المتابعة مع هذا الإجراء؟', en: 'Do you want to proceed with this action?' },
  },
  info: {
    icon: 'i-heroicons-information-circle',
    iconClass: 'text-blue-500',
    iconBgClass: 'bg-blue-500',
    iconContainerClass: 'bg-blue-500/10 border border-blue-500/20',
    gradientClass: 'bg-gradient-to-br from-blue-400 to-cyan-500',
    defaultTitle: { ar: 'معلومة', en: 'Information' },
    defaultDescription: { ar: 'يرجى مراجعة التفاصيل قبل المتابعة.', en: 'Please review the details before proceeding.' },
  },
  success: {
    icon: 'i-heroicons-check-circle',
    iconClass: 'text-green-500',
    iconBgClass: 'bg-green-500',
    iconContainerClass: 'bg-green-500/10 border border-green-500/20',
    gradientClass: 'bg-gradient-to-br from-green-400 to-teal-500',
    defaultTitle: { ar: 'تأكيد', en: 'Confirm' },
    defaultDescription: { ar: 'هل تريد المتابعة؟', en: 'Do you want to proceed?' },
  },
};

const config = computed(() => typeConfig[props.type]);

const iconName = computed(() => config.value.icon);
const iconClass = computed(() => config.value.iconClass);
const iconBgClass = computed(() => config.value.iconBgClass);
const iconContainerClass = computed(() => config.value.iconContainerClass);
const gradientClass = computed(() => config.value.gradientClass);

const defaultTitle = computed(() => {
  if (props.title) return props.title;
  return currentLang.value === 'ar' ? config.value.defaultTitle.ar : config.value.defaultTitle.en;
});

const defaultDescription = computed(() => {
  if (props.description) return props.description;
  return currentLang.value === 'ar' ? config.value.defaultDescription.ar : config.value.defaultDescription.en;
});

const onConfirm = () => {
  emit('confirm');
};

const onCancel = () => {
  isOpen.value = false;
  emit('cancel');
};
</script>

<style scoped>
/* Custom animation for the dialog entrance */
:deep(.u-modal-content) {
  animation: dialogEnter 0.3s cubic-bezier(0.16, 1, 0.3, 1);
}

@keyframes dialogEnter {
  from {
    opacity: 0;
    transform: scale(0.95) translateY(-10px);
  }
  to {
    opacity: 1;
    transform: scale(1) translateY(0);
  }
}

/* Override modal overlay for smoother appearance */
:deep(.u-modal-overlay) {
  backdrop-filter: blur(4px);
}
</style>
