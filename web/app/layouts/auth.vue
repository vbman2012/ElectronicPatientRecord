<template>
  <div class="min-h-screen flex flex-col justify-between font-sans selection:bg-teal-500/30" style="background-color: var(--bg-app); color: var(--text-primary);">
    <header class="p-6 flex justify-between items-center max-w-7xl mx-auto w-full">
      <div class="flex items-center gap-2">
        <span class="text-xl font-bold tracking-tight bg-linear-to-r from-teal-400 to-cyan-400 bg-clip-text text-transparent">
          EPR Platform
        </span>
      </div>
      <div class="flex items-center gap-2">
        <UButton
          color="neutral"
          variant="ghost"
          @click="toggleLang"
          class="font-medium text-sm"
          style="color: var(--text-muted);"
        >
          {{ currentLang === 'ar' ? 'English' : 'العربية' }}
        </UButton>
        <UColorModeButton />
      </div>
    </header>

    <main class="flex-grow flex items-center justify-center px-4 py-12">
      <slot />
    </main>

    <footer class="p-6 text-center text-xs border-t" style="color: var(--text-faint); border-color: var(--border-color);">
      &copy; {{ new Date().getFullYear() }} EPR Healthcare Platform. All rights reserved.
    </footer>
  </div>
</template>

<script setup>
import { onMounted } from 'vue';
import { useI18n } from '~/composables/useI18n';

const { currentLang, switchLanguage, initLanguage } = useI18n();

onMounted(() => {
  initLanguage();
});

const toggleLang = () => {
  switchLanguage(currentLang.value === 'ar' ? 'en' : 'ar');
};
</script>

<style scoped></style>
