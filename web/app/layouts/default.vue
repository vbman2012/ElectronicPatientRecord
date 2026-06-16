<template>
  <div class="min-h-screen bg-slate-950 text-slate-100 flex flex-col font-sans" :dir="currentLang === 'ar' ? 'rtl' : 'ltr'">
    <!-- Header -->
    <header class="bg-slate-900 border-b border-slate-800 px-6 py-4 flex justify-between items-center sticky top-0 z-50">
      <div class="flex items-center gap-3">
        <UButton
          color="gray"
          variant="ghost"
          icon="i-heroicons-bars-3"
          class="md:hidden"
          @click="mobileMenuOpen = true"
        />
        <span class="text-lg font-bold bg-gradient-to-r from-teal-400 to-cyan-400 bg-clip-text text-transparent">
          {{ t('app_title') }}
        </span>
      </div>
      
      <div class="flex items-center gap-4">
        <!-- Language Switcher -->
        <UButton
          color="gray"
          variant="ghost"
          @click="toggleLang"
          class="text-sm font-medium hover:text-white"
        >
          {{ currentLang === 'ar' ? 'English' : 'العربية' }}
        </UButton>

        <!-- User Information Badge -->
        <div class="hidden md:flex flex-col text-right" :class="currentLang === 'ar' ? 'text-left' : 'text-right'">
          <span class="text-sm font-semibold text-slate-200">{{ auth.user?.full_name }}</span>
          <span class="text-xs text-teal-400 capitalize">{{ auth.user?.role?.replace('_', ' ') }}</span>
        </div>

        <!-- Logout Button -->
        <UButton
          color="red"
          variant="soft"
          icon="i-heroicons-arrow-left-on-rectangle"
          size="sm"
          @click="auth.logout"
        >
          {{ t('logout') }}
        </UButton>
      </div>
    </header>

    <div class="flex flex-1 overflow-hidden">
      <!-- Sidebar Navigation -->
      <aside class="w-64 bg-slate-900 border-r border-slate-800 flex flex-col justify-between hidden md:flex"
             :class="currentLang === 'ar' ? 'border-l border-r-0' : 'border-r'">
        <nav class="p-4 space-y-1">
          <!-- Dashboard Link -->
          <NuxtLink
            to="/dashboard"
            class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
            :class="route.path === '/dashboard' ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
          >
            <UIcon name="i-heroicons-squares-2-x-2" class="w-5 h-5" />
            <span>{{ t('dashboard') }}</span>
          </NuxtLink>

          <!-- Patients Link -->
          <NuxtLink
            to="/patients"
            class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
            :class="route.path.startsWith('/patients') ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
          >
            <UIcon name="i-heroicons-users" class="w-5 h-5" />
            <span>{{ t('patients') }}</span>
          </NuxtLink>

          <!-- Admin Section -->
          <div v-if="auth.isAdmin" class="pt-4 mt-4 border-t border-slate-800/60">
            <span class="px-4 text-xs font-semibold text-slate-500 uppercase tracking-wider block mb-2">
              {{ t('admin_panel') }}
            </span>
            <!-- Users Link -->
            <NuxtLink
              to="/admin/users"
              class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
              :class="route.path === '/admin/users' ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
            >
              <UIcon name="i-heroicons-user-group" class="w-5 h-5" />
              <span>{{ t('users_mgmt') }}</span>
            </NuxtLink>

            <!-- Audit Logs Link -->
            <NuxtLink
              to="/admin/audit"
              class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
              :class="route.path === '/admin/audit' ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
            >
              <UIcon name="i-heroicons-clipboard-document-list" class="w-5 h-5" />
              <span>{{ t('audit_trail') }}</span>
            </NuxtLink>
          </div>
        </nav>
        
        <div class="p-4 text-xs text-slate-600 border-t border-slate-800/40 text-center">
          v1.0.0
        </div>
      </aside>

      <!-- Main Panel Area -->
      <main class="flex-grow overflow-y-auto p-6 md:p-8">
        <slot />
      </main>
    </div>

    <!-- Mobile Navigation Drawer -->
    <USlideover v-model:open="mobileMenuOpen" :side="currentLang === 'ar' ? 'right' : 'left'">
      <template #content>
        <div class="h-full bg-slate-900 flex flex-col justify-between w-64 p-5"
             :class="currentLang === 'ar' ? 'border-l border-slate-800' : 'border-r border-slate-800'">
          <div class="space-y-6">
            <!-- Header inside slideover -->
            <div class="flex justify-between items-center pb-4 border-b border-slate-800/80">
              <span class="text-lg font-bold bg-gradient-to-r from-teal-400 to-cyan-400 bg-clip-text text-transparent">
                {{ t('app_title') }}
              </span>
              <UButton color="gray" variant="ghost" icon="i-heroicons-x-mark" @click="mobileMenuOpen = false" />
            </div>

            <!-- Navigation Links -->
            <nav class="space-y-1">
              <!-- Dashboard Link -->
              <NuxtLink
                to="/dashboard"
                class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
                :class="route.path === '/dashboard' ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
                @click="mobileMenuOpen = false"
              >
                <UIcon name="i-heroicons-squares-2-x-2" class="w-5 h-5" />
                <span>{{ t('dashboard') }}</span>
              </NuxtLink>

              <!-- Patients Link -->
              <NuxtLink
                to="/patients"
                class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
                :class="route.path.startsWith('/patients') ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
                @click="mobileMenuOpen = false"
              >
                <UIcon name="i-heroicons-users" class="w-5 h-5" />
                <span>{{ t('patients') }}</span>
              </NuxtLink>

              <!-- Admin Section -->
              <div v-if="auth.isAdmin" class="pt-4 mt-4 border-t border-slate-800/60">
                <span class="px-4 text-xs font-semibold text-slate-500 uppercase tracking-wider block mb-2">
                  {{ t('admin_panel') }}
                </span>
                <!-- Users Link -->
                <NuxtLink
                  to="/admin/users"
                  class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
                  :class="route.path === '/admin/users' ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
                  @click="mobileMenuOpen = false"
                >
                  <UIcon name="i-heroicons-user-group" class="w-5 h-5" />
                  <span>{{ t('users_mgmt') }}</span>
                </NuxtLink>

                <!-- Audit Logs Link -->
                <NuxtLink
                  to="/admin/audit"
                  class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors"
                  :class="route.path === '/admin/audit' ? 'bg-teal-500/10 text-teal-400' : 'text-slate-400 hover:bg-slate-850 hover:text-slate-200'"
                  @click="mobileMenuOpen = false"
                >
                  <UIcon name="i-heroicons-clipboard-document-list" class="w-5 h-5" />
                  <span>{{ t('audit_trail') }}</span>
                </NuxtLink>
              </div>
            </nav>
          </div>

          <!-- User Badge / Footer -->
          <div class="pt-4 border-t border-slate-800/60 space-y-4">
            <div class="flex items-center gap-3">
              <UAvatar :name="auth.user?.full_name" size="sm" class="bg-teal-500/20 text-teal-400 border border-teal-500/30" />
              <div class="flex flex-col">
                <span class="text-sm font-semibold text-slate-200">{{ auth.user?.full_name }}</span>
                <span class="text-xs text-teal-400 capitalize">{{ auth.user?.role?.replace('_', ' ') }}</span>
              </div>
            </div>
            <div class="text-[10px] text-slate-600 text-center">
              v1.0.0
            </div>
          </div>
        </div>
      </template>
    </USlideover>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import { useRoute } from 'vue-router';
import { useAuthStore } from '~/stores/auth';
import { useI18n } from '~/composables/useI18n';

const route = useRoute();
const auth = useAuthStore();
const { t, currentLang, switchLanguage, initLanguage } = useI18n();

const mobileMenuOpen = ref(false);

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
