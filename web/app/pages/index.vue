<template>
  <div class="w-full max-w-md backdrop-blur-md p-8 rounded-2xl shadow-2xl relative overflow-hidden border"
       style="background-color: var(--bg-surface); border-color: var(--border-color); box-shadow: 0 25px 50px -12px rgba(0,0,0,0.15);">
    <!-- Aesthetics decoration -->
    <div class="absolute -top-10 -right-10 w-32 h-32 bg-teal-500/10 rounded-full blur-3xl pointer-events-none"></div>
    <div class="absolute -bottom-10 -left-10 w-32 h-32 bg-cyan-500/10 rounded-full blur-3xl pointer-events-none"></div>

    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold mb-2" style="color: var(--text-primary);">{{ t('login_title') }}</h1>
      <p class="text-xs leading-relaxed" style="color: var(--text-muted);">{{ t('login_subtitle') }}</p>
    </div>

    <!-- Error container -->
    <div v-if="errorMessage" class="mb-6 p-4 rounded-xl bg-red-500/10 border border-red-500/20 text-red-400 text-xs flex gap-2">
      <UIcon name="i-heroicons-exclamation-triangle" class="w-4 h-4 shrink-0" />
      <span>{{ errorMessage }}</span>
    </div>

    <form @submit.prevent="handleLogin" class="space-y-6">
      <UFormField :label="t('email')" name="email" required>
        <UInput
          v-model="email"
          type="email"
          placeholder="admin@epr.com"
          icon="i-heroicons-envelope"
          size="lg"
          required
          class="w-full"
        />
      </UFormField>

      <UFormField :label="t('password')" name="password" required>
        <UInput
          v-model="password"
          type="password"
          placeholder="••••••••"
          icon="i-heroicons-lock-closed"
          size="lg"
          required
          class="w-full"
        />
      </UFormField>

      <UButton
        type="submit"
        block
        size="lg"
        color="teal"
        class="font-semibold text-sm transition-all hover:shadow-lg hover:shadow-teal-500/15"
        :loading="loading"
      >
        {{ loading ? t('logging_in') : t('login_btn') }}
      </UButton>
    </form>
  </div>
</template>

<script setup>
import { ref } from 'vue';
import { useAuthStore } from '~/stores/auth';
import { useI18n } from '~/composables/useI18n';

const { t, currentLang } = useI18n();

definePageMeta({
  layout: 'auth',
});

const auth = useAuthStore();

const email = ref('');
const password = ref('');
const loading = ref(false);
const errorMessage = ref('');

const handleLogin = async () => {
  loading.value = true;
  errorMessage.value = '';
  try {
    await auth.login(email.value, password.value);
  } catch (error) {
    // Provide more specific error messages based on error type
    if (error.status === 401) {
      errorMessage.value = currentLang.value === 'ar'
        ? 'البريد الإلكتروني أو كلمة المرور غير صحيحة'
        : 'Invalid email or password. Please try again.';
    } else if (error.status === 422) {
      errorMessage.value = currentLang.value === 'ar'
        ? 'يرجى التحقق من صحة البيانات المدخلة'
        : 'Please check your input and try again.';
    } else if (error.status === 500) {
      errorMessage.value = currentLang.value === 'ar'
        ? 'خطأ في الخادم، يرجى المحاولة لاحقاً'
        : 'Server error. Please try again later.';
    } else if (!navigator.onLine) {
      errorMessage.value = currentLang.value === 'ar'
        ? 'لا يوجد اتصال بالإنترنت'
        : 'No internet connection. Please check your network.';
    } else {
      errorMessage.value = error.message || (currentLang.value === 'ar'
        ? 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى'
        : 'An unexpected error occurred. Please try again.');
    }
    console.error('Login error:', error);
  } finally {
    loading.value = false;
  }
};
</script>
