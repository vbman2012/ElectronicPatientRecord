<template>
  <div class="w-full max-w-md bg-slate-900/60 backdrop-blur-md border border-slate-800 p-8 rounded-2xl shadow-2xl relative overflow-hidden">
    <!-- Aesthetics decoration -->
    <div class="absolute -top-10 -right-10 w-32 h-32 bg-teal-500/10 rounded-full blur-3xl pointer-events-none"></div>
    <div class="absolute -bottom-10 -left-10 w-32 h-32 bg-cyan-500/10 rounded-full blur-3xl pointer-events-none"></div>

    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-slate-100 mb-2">{{ t('login_title') }}</h1>
      <p class="text-xs text-slate-400 leading-relaxed">{{ t('login_subtitle') }}</p>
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

definePageMeta({
  layout: 'auth',
});

const auth = useAuthStore();
const { t } = useI18n();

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
    errorMessage.value = error.message || 'Incorrect credentials, please try again.';
  } finally {
    loading.value = false;
  }
};
</script>
