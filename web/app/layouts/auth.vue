<template>
  <div class="min-h-screen flex flex-col justify-between bg-slate-900 text-slate-100 font-sans selection:bg-teal-500 selection:text-slate-900">
    <header class="p-6 flex justify-between items-center max-w-7xl mx-auto w-full">
      <div class="flex items-center gap-2">
        <span class="text-xl font-bold tracking-tight bg-gradient-to-r from-teal-400 to-cyan-400 bg-clip-text text-transparent">
          EPR Platform
        </span>
      </div>
      <div>
        <UButton
          color="gray"
          variant="ghost"
          @click="toggleLang"
          class="font-medium text-sm text-slate-300 hover:text-white"
        >
          {{ currentLang === 'ar' ? 'English' : 'العربية' }}
        </UButton>
      </div>
    </header>

    <main class="flex-grow flex items-center justify-center px-4 py-12">
      <slot />
    </main>

    <footer class="p-6 text-center text-xs text-slate-500 border-t border-slate-850">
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

<style scoped>
.bg-slate-850 {
  background-color: #1e293b;
}
</style>
