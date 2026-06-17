<template>
  <div>
    <!-- 1. Cookie Consent Banner -->
    <div
      v-if="showCookieBanner"
      class="fixed bottom-6 left-6 right-6 md:left-auto md:right-6 md:max-w-md p-6 rounded-2xl shadow-2xl backdrop-blur-md z-[9999] transition-transform duration-300 transform translate-y-0"
      style="background-color: var(--bg-surface); border: 1px solid var(--border-color);"
    >
      <div class="space-y-4">
        <div class="flex items-start gap-3">
          <span class="p-2 bg-brand-dim text-brand rounded-lg">
            <UIcon name="i-heroicons-shield-check" class="w-6 h-6" />
          </span>
          <div class="space-y-1">
            <h4 class="text-sm font-bold" style="color: var(--text-primary);">
              {{ currentLang === 'ar' ? 'ملفات تعريف الارتباط والأمان' : 'Cookies & Browser Security' }}
            </h4>
            <p class="text-xs leading-relaxed" style="color: var(--text-muted);">
              {{ currentLang === 'ar' 
                ? 'نحن نستخدم ملفات تعريف الارتباط لتأمين حسابك وحفظ تفضيلاتك الطبية. يمكنك أيضاً تفعيل صلاحيات الكاميرا والتنبيهات والميكروفون من متصفحك للحصول على كامل مزايا النظام الطبي الإلكتروني.'
                : 'We use cookies to secure your session and optimize dashboard preferences. You can also configure camera, microphone, and notification settings for a complete medical experience.' }}
            </p>
          </div>
        </div>

        <div class="flex flex-col sm:flex-row gap-2 pt-2">
          <UButton
            class="flex-1 text-center justify-center"
            color="teal"
            size="sm"
            @click="acceptCookies"
          >
            {{ currentLang === 'ar' ? 'قبول الكل' : 'Accept All' }}
          </UButton>
          <UButton
            class="flex-1 text-center justify-center"
            color="gray"
            variant="subtle"
            size="sm"
            @click="openPermissionsModal"
          >
            <UIcon name="i-heroicons-cog-6-tooth" class="w-4 h-4" />
            {{ currentLang === 'ar' ? 'إعدادات الصلاحيات' : 'Manage Permissions' }}
          </UButton>
        </div>
      </div>
    </div>

    <!-- 2. Security & Permissions Center Modal -->
    <UModal v-model:open="permissionsModalOpen" scrollable class="max-w-lg w-full">
      <template #content>
        <div class="p-4 sm:p-6 rounded-xl space-y-6 max-h-[85vh] overflow-y-auto" style="background-color: var(--bg-card); border: 1px solid var(--border-color);">
          <div class="flex justify-between items-start pb-4 gap-4" style="border-bottom: 1px solid var(--border-color);">
            <div class="space-y-1">
              <h3 class="text-lg font-bold" style="color: var(--text-primary);">
                {{ currentLang === 'ar' ? 'مركز صلاحيات وأمان المتصفح' : 'System Security & Device Permissions' }}
              </h3>
              <p class="text-xs" style="color: var(--text-muted);">
                {{ currentLang === 'ar' ? 'إدارة صلاحيات الأجهزة والأمان الخاصة بملفات المرضى' : 'Manage browser permissions for scanner, microphone, and clinical alerts.' }}
              </p>
            </div>
            <UButton
              color="gray"
              variant="ghost"
              icon="i-heroicons-x-mark"
              size="sm"
              @click="permissionsModalOpen = false"
            />
          </div>
 
          <!-- Permissions List -->
          <div class="space-y-4">
            <!-- Camera Row -->
            <div class="p-4 rounded-xl flex flex-col sm:flex-row sm:items-center justify-between gap-3" style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);">
              <div class="flex items-start sm:items-center gap-3">
                <span class="p-2 rounded-lg bg-brand-dim text-brand shrink-0">
                  <UIcon name="i-heroicons-camera" class="w-5 h-5" />
                </span>
                <div class="flex-grow">
                  <span class="text-sm font-semibold block" style="color: var(--text-secondary);">
                    {{ currentLang === 'ar' ? 'صلاحية الكاميرا (المسح الضوئي)' : 'Camera Access (Document Scanner)' }}
                  </span>
                  <span class="text-xs block mt-0.5" style="color: var(--text-faint);">
                    {{ currentLang === 'ar' ? 'مطلوب لالتقاط صور التقارير والروشتات الطبية للمريض' : 'Required to capture radiology scans & paper documents.' }}
                  </span>
                </div>
              </div>
 
              <div class="flex items-center justify-end gap-2 shrink-0 w-full sm:w-auto mt-2 sm:mt-0">
                <span
                  class="px-2.5 py-0.5 rounded text-xs font-bold capitalize"
                  :style="getStatusBadgeStyle(permissionStatus.camera)"
                >
                  {{ formatStatusText(permissionStatus.camera) }}
                </span>
                <UButton
                  v-if="permissionStatus.camera !== 'granted'"
                  color="teal"
                  size="xs"
                  variant="soft"
                  @click="requestCameraPermission"
                >
                  {{ currentLang === 'ar' ? 'تفعيل' : 'Allow' }}
                </UButton>
              </div>
            </div>
 
            <!-- Microphone Row -->
            <div class="p-4 rounded-xl flex flex-col sm:flex-row sm:items-center justify-between gap-3" style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);">
              <div class="flex items-start sm:items-center gap-3">
                <span class="p-2 rounded-lg bg-info-dim text-info shrink-0">
                  <UIcon name="i-heroicons-microphone" class="w-5 h-5" />
                </span>
                <div class="flex-grow">
                  <span class="text-sm font-semibold block" style="color: var(--text-secondary);">
                    {{ currentLang === 'ar' ? 'صلاحية الميكروفون (الإملاء الصوتي)' : 'Microphone Access (Voice Dictation)' }}
                  </span>
                  <span class="text-xs block mt-0.5" style="color: var(--text-faint);">
                    {{ currentLang === 'ar' ? 'يستخدم لإملاء الملاحظات والتشخيصات الطبية صوتياً' : 'Allows dictating visit consult remarks and clinical notes.' }}
                  </span>
                </div>
              </div>
 
              <div class="flex items-center justify-end gap-2 shrink-0 w-full sm:w-auto mt-2 sm:mt-0">
                <span
                  class="px-2.5 py-0.5 rounded text-xs font-bold capitalize"
                  :style="getStatusBadgeStyle(permissionStatus.microphone)"
                >
                  {{ formatStatusText(permissionStatus.microphone) }}
                </span>
                <UButton
                  v-if="permissionStatus.microphone !== 'granted'"
                  color="teal"
                  size="xs"
                  variant="soft"
                  @click="requestMicrophonePermission"
                >
                  {{ currentLang === 'ar' ? 'تفعيل' : 'Allow' }}
                </UButton>
              </div>
            </div>
 
            <!-- Notifications Row -->
            <div class="p-4 rounded-xl flex flex-col sm:flex-row sm:items-center justify-between gap-3" style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);">
              <div class="flex items-start sm:items-center gap-3">
                <span class="p-2 rounded-lg shrink-0" style="background-color: rgba(139, 92, 246, 0.15); color: #a78bfa;">
                  <UIcon name="i-heroicons-bell" class="w-5 h-5" />
                </span>
                <div class="grow">
                  <span class="text-sm font-semibold block" style="color: var(--text-secondary);">
                    {{ currentLang === 'ar' ? 'تنبيهات النظام' : 'System Notifications' }}
                  </span>
                  <span class="text-xs block mt-0.5" style="color: var(--text-faint);">
                    {{ currentLang === 'ar' ? 'مهم للحصول على تنبيهات وتحذيرات المؤشرات الحيوية الطارئة' : 'Used for urgent blood pressure or glucose vital alerts.' }}
                  </span>
                </div>
              </div>
 
              <div class="flex items-center justify-end gap-2 shrink-0 w-full sm:w-auto mt-2 sm:mt-0">
                <span
                  class="px-2.5 py-0.5 rounded text-xs font-bold capitalize"
                  :style="getStatusBadgeStyle(permissionStatus.notifications)"
                >
                  {{ formatStatusText(permissionStatus.notifications) }}
                </span>
                <UButton
                  v-if="permissionStatus.notifications !== 'granted'"
                  color="teal"
                  size="xs"
                  variant="soft"
                  @click="requestNotificationPermission"
                >
                  {{ currentLang === 'ar' ? 'تفعيل' : 'Allow' }}
                </UButton>
              </div>
            </div>
          </div>
 
          <!-- Help Info for blocked state -->
          <div
            v-if="hasBlockedPermission"
            class="p-4 rounded-xl text-xs flex gap-3 leading-relaxed bg-warning-dim text-warning"
            style="border: 1px solid var(--color-warning-dim);"
          >
            <UIcon name="i-heroicons-information-circle" class="w-5 h-5 shrink-0" />
            <div>
              <span class="font-bold block mb-0.5">
                {{ currentLang === 'ar' ? 'تعديل الصلاحيات المحظورة:' : 'Changing Blocked Permissions:' }}
              </span>
              <p>
                {{ currentLang === 'ar'
                  ? 'إذا تم حظر الكاميرا أو التنبيهات سابقاً، يرجى النقر على أيقونة القفل (🔒) الموجودة بجانب شريط عنوان المتصفح بالأعلى وتغيير الإعدادات إلى "سماح".'
                  : 'If a device was previously blocked, click the Lock icon (🔒) in your browser address bar and modify the permission status to "Allow".' }}
              </p>
            </div>
          </div>
 
          <div class="flex justify-end gap-3 pt-4" style="border-top: 1px solid var(--border-color);">
            <UButton color="gray" variant="subtle" @click="permissionsModalOpen = false">
              {{ currentLang === 'ar' ? 'إغلاق' : 'Close' }}
            </UButton>
          </div>
        </div>
      </template>
    </UModal>

    <!-- Floating Quick Settings Trigger Button -->
    <div class="fixed bottom-6 right-6 z-[9990]" v-if="!showCookieBanner">
      <UButton
        color="teal"
        variant="subtle"
        size="md"
        class="rounded-full shadow-2xl hover:scale-105 transition-transform"
        icon="i-heroicons-shield-check"
        @click="openPermissionsModal"
      >
        <span class="text-xs font-semibold hidden md:inline ml-1.5" style="color: var(--text-inverse);">
          {{ currentLang === 'ar' ? 'الأمان والصلاحيات' : 'Security Settings' }}
        </span>
      </UButton>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue';
import { useI18n } from '~/composables/useI18n';

const { currentLang } = useI18n();
const toast = useToast();

const showCookieBanner = ref(false);
const permissionsModalOpen = ref(false);

const permissionStatus = ref({
  camera: 'prompt',
  microphone: 'prompt',
  notifications: 'prompt'
});

const hasBlockedPermission = computed(() => {
  return permissionStatus.value.camera === 'denied' ||
         permissionStatus.value.microphone === 'denied' ||
         permissionStatus.value.notifications === 'denied';
});

onMounted(() => {
  // Check cookie consent
  const consent = localStorage.getItem('cookies-accepted');
  if (!consent) {
    showCookieBanner.value = true;
  }
  // Check browser permissions
  checkPermissions();
});

const acceptCookies = () => {
  localStorage.setItem('cookies-accepted', 'true');
  showCookieBanner.value = false;
  toast.add({
    title: currentLang.value === 'ar' ? 'تم حفظ تفضيلات الخصوصية' : 'Privacy preferences saved',
    color: 'green'
  });
};

const openPermissionsModal = () => {
  permissionsModalOpen.value = true;
  checkPermissions();
};

const checkPermissions = async () => {
  // 1. Notifications
  if (typeof window !== 'undefined' && 'Notification' in window) {
    permissionStatus.value.notifications = Notification.permission;
  } else {
    permissionStatus.value.notifications = 'unsupported';
  }

  // 2. Camera & Microphone Queries (using try-catch fallback for browsers like Safari)
  if (typeof window !== 'undefined' && navigator.permissions && navigator.permissions.query) {
    try {
      const cam = await navigator.permissions.query({ name: 'camera' });
      permissionStatus.value.camera = cam.state;
      cam.onchange = () => { permissionStatus.value.camera = cam.state; };
    } catch (e) {
      permissionStatus.value.camera = 'prompt';
    }

    try {
      const mic = await navigator.permissions.query({ name: 'microphone' });
      permissionStatus.value.microphone = mic.state;
      mic.onchange = () => { permissionStatus.value.microphone = mic.state; };
    } catch (e) {
      permissionStatus.value.microphone = 'prompt';
    }
  } else {
    permissionStatus.value.camera = 'prompt';
    permissionStatus.value.microphone = 'prompt';
  }
};

const requestNotificationPermission = async () => {
  if (typeof window !== 'undefined' && 'Notification' in window) {
    try {
      const result = await Notification.requestPermission();
      permissionStatus.value.notifications = result;
      if (result === 'granted') {
        new Notification(currentLang.value === 'ar' ? 'تم تفعيل التنبيهات بنجاح' : 'Notifications enabled successfully');
      }
    } catch (error) {
      console.error('Notification error:', error);
    }
  }
};

const requestCameraPermission = async () => {
  if (typeof window !== 'undefined' && navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
    try {
      const tempStream = await navigator.mediaDevices.getUserMedia({ video: true });
      tempStream.getTracks().forEach(track => track.stop()); // release immediately
      permissionStatus.value.camera = 'granted';
      toast.add({
        title: currentLang.value === 'ar' ? 'صلاحية الكاميرا: نشطة' : 'Camera permission: Granted',
        color: 'green'
      });
    } catch (e) {
      permissionStatus.value.camera = 'denied';
      toast.add({
        title: currentLang.value === 'ar' ? 'تم رفض صلاحية الكاميرا' : 'Camera permission denied',
        color: 'red'
      });
    }
  }
};

const requestMicrophonePermission = async () => {
  if (typeof window !== 'undefined' && navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
    try {
      const tempStream = await navigator.mediaDevices.getUserMedia({ audio: true });
      tempStream.getTracks().forEach(track => track.stop()); // release immediately
      permissionStatus.value.microphone = 'granted';
      toast.add({
        title: currentLang.value === 'ar' ? 'صلاحية الميكروفون: نشطة' : 'Microphone permission: Granted',
        color: 'green'
      });
    } catch (e) {
      permissionStatus.value.microphone = 'denied';
      toast.add({
        title: currentLang.value === 'ar' ? 'تم رفض صلاحية الميكروفون' : 'Microphone permission denied',
        color: 'red'
      });
    }
  }
};

const getStatusBadgeStyle = (status) => {
  if (status === 'granted') {
    return {
      backgroundColor: 'var(--color-success-dim)',
      color: 'var(--color-success)',
      border: '1px solid var(--color-success-dim)'
    };
  }
  if (status === 'denied') {
    return {
      backgroundColor: 'var(--color-danger-dim)',
      color: 'var(--color-danger)',
      border: '1px solid var(--color-danger-dim)'
    };
  }
  // prompt/default
  return {
    backgroundColor: 'var(--color-warning-dim)',
    color: 'var(--color-warning)',
    border: '1px solid var(--color-warning-dim)'
  };
};

const formatStatusText = (status) => {
  if (status === 'granted') return currentLang.value === 'ar' ? 'مسموح' : 'Granted';
  if (status === 'denied') return currentLang.value === 'ar' ? 'محظور' : 'Blocked';
  if (status === 'unsupported') return currentLang.value === 'ar' ? 'غير مدعوم' : 'Unsupported';
  return currentLang.value === 'ar' ? 'بحاجة لتفعيل' : 'Ask / Prompt';
};
</script>
