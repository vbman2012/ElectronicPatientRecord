<template>
  <div class="min-h-screen flex flex-col font-sans" :dir="currentLang === 'ar' ? 'rtl' : 'ltr'" style="background-color: var(--bg-app); color: var(--text-primary);">
    <!-- Header -->
    <header class="px-6 py-4 flex justify-between items-center sticky top-0 z-50" style="background-color: var(--bg-surface); border-bottom: 1px solid var(--border-color);">
      <div class="flex items-center gap-3">
        <UButton
          color="neutral"
          variant="ghost"
          icon="i-heroicons-bars-3"
          class="md:hidden"
          @click="mobileMenuOpen = true"
        />
        <span class="text-lg font-bold bg-linear-to-r from-teal-400 to-cyan-400 bg-clip-text text-transparent">
          {{ t('app_title') }}
        </span>
      </div>
      
      <div class="flex items-center gap-4">
        <!-- Language Switcher -->
        <UButton
          color="neutral"
          variant="ghost"
          @click="toggleLang"
          class="text-sm font-medium"
          style="color: var(--text-muted);"
        >
          {{ currentLang === 'ar' ? 'English' : 'العربية' }}
        </UButton>

        <!-- Theme Toggle -->
        <UColorModeButton />

        <!-- User Information Badge -->
        <div class="hidden md:flex flex-col text-right" :class="currentLang === 'ar' ? 'text-left' : 'text-right'">
          <span class="text-sm font-semibold" style="color: var(--text-secondary);">{{ auth.user?.full_name }}</span>
          <span class="text-xs capitalize" style="color: var(--brand-teal);">{{ auth.user?.role?.replace('_', ' ') }}</span>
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
      <aside class="w-64 flex-col justify-between hidden md:flex"
             :class="currentLang === 'ar' ? 'border-l border-r-0' : 'border-r'"
             style="background-color: var(--bg-surface); border-color: var(--border-color);">
        <nav class="p-4 space-y-1">
          <!-- Dashboard Link -->
          <NuxtLink
            to="/dashboard"
            class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
            :class="route.path === '/dashboard' ? 'nav-link--active' : 'nav-link--idle'"
          >
            <UIcon name="i-heroicons-squares-2x2" class="w-5 h-5" />
            <span>{{ t('dashboard') }}</span>
          </NuxtLink>

          <!-- Patients Link -->
          <NuxtLink
            to="/patients"
            class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
            :class="route.path.startsWith('/patients') ? 'nav-link--active' : 'nav-link--idle'"
          >
            <UIcon name="i-heroicons-users" class="w-5 h-5" />
            <span>{{ t('patients') }}</span>
          </NuxtLink>

          <!-- Admin Section -->
          <div v-if="auth.isAdmin" class="pt-4 mt-4 border-t" style="border-color: var(--border-color);">
            <span class="px-4 text-xs font-semibold uppercase tracking-wider block mb-2" style="color: var(--text-faint);">
              {{ t('admin_panel') }}
            </span>
            <!-- Users Link -->
            <NuxtLink
              to="/admin/users"
              class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
              :class="route.path === '/admin/users' ? 'nav-link--active' : 'nav-link--idle'"
            >
              <UIcon name="i-heroicons-user-group" class="w-5 h-5" />
              <span>{{ t('users_mgmt') }}</span>
            </NuxtLink>

            <!-- Audit Logs Link -->
            <NuxtLink
              to="/admin/audit"
              class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
              :class="route.path === '/admin/audit' ? 'nav-link--active' : 'nav-link--idle'"
            >
              <UIcon name="i-heroicons-clipboard-document-list" class="w-5 h-5" />
              <span>{{ t('audit_trail') }}</span>
            </NuxtLink>
          </div>
        </nav>
        
        <div class="p-4 text-xs border-t text-center" style="color: var(--text-faint); border-color: var(--border-color);">
          v1.0.0
        </div>
      </aside>

      <!-- Main Panel Area -->
      <main class="grow overflow-y-auto p-6 md:p-8">
        <slot />
      </main>
    </div>

    <!-- Mobile Navigation Drawer -->
    <USlideover v-model:open="mobileMenuOpen" :side="currentLang === 'ar' ? 'right' : 'left'">
      <template #content>
        <div class="h-full flex flex-col justify-between w-64 p-5"
             :class="currentLang === 'ar' ? 'border-l' : 'border-r'"
             style="background-color: var(--bg-surface); border-color: var(--border-color);">
          <div class="space-y-6">
            <!-- Header inside slideover -->
            <div class="flex justify-between items-center pb-4 border-b" style="border-color: var(--border-color);">
              <span class="text-lg font-bold bg-linear-to-r from-teal-400 to-cyan-400 bg-clip-text text-transparent">
                {{ t('app_title') }}
              </span>
              <UButton color="neutral" variant="ghost" icon="i-heroicons-x-mark" @click="mobileMenuOpen = false" />
            </div>

            <!-- Navigation Links -->
            <nav class="space-y-1">
              <!-- Dashboard Link -->
              <NuxtLink
                to="/dashboard"
                class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
                :class="route.path === '/dashboard' ? 'nav-link--active' : 'nav-link--idle'"
                @click="mobileMenuOpen = false"
              >
                <UIcon name="i-heroicons-squares-2x2" class="w-5 h-5" />
                <span>{{ t('dashboard') }}</span>
              </NuxtLink>

              <!-- Patients Link -->
              <NuxtLink
                to="/patients"
                class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
                :class="route.path.startsWith('/patients') ? 'nav-link--active' : 'nav-link--idle'"
                @click="mobileMenuOpen = false"
              >
                <UIcon name="i-heroicons-users" class="w-5 h-5" />
                <span>{{ t('patients') }}</span>
              </NuxtLink>

              <!-- Admin Section -->
              <div v-if="auth.isAdmin" class="pt-4 mt-4 border-t" style="border-color: var(--border-color);">
                <span class="px-4 text-xs font-semibold uppercase tracking-wider block mb-2" style="color: var(--text-faint);">
                  {{ t('admin_panel') }}
                </span>
                <!-- Users Link -->
                <NuxtLink
                  to="/admin/users"
                  class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
                  :class="route.path === '/admin/users' ? 'nav-link--active' : 'nav-link--idle'"
                  @click="mobileMenuOpen = false"
                >
                  <UIcon name="i-heroicons-user-group" class="w-5 h-5" />
                  <span>{{ t('users_mgmt') }}</span>
                </NuxtLink>

                <!-- Audit Logs Link -->
                <NuxtLink
                  to="/admin/audit"
                  class="flex items-center gap-3 px-4 py-2.5 rounded-lg text-sm font-medium transition-colors nav-link"
                  :class="route.path === '/admin/audit' ? 'nav-link--active' : 'nav-link--idle'"
                  @click="mobileMenuOpen = false"
                >
                  <UIcon name="i-heroicons-clipboard-document-list" class="w-5 h-5" />
                  <span>{{ t('audit_trail') }}</span>
                </NuxtLink>
              </div>
            </nav>
          </div>

          <!-- User Badge / Footer -->
          <div class="pt-4 border-t space-y-4" style="border-color: var(--border-color);">
            <div class="flex items-center gap-3">
              <UAvatar :name="auth.user?.full_name" size="sm" class="border border-teal-500/30" style="background-color: var(--brand-teal-dim); color: var(--brand-teal);" />
              <div class="flex flex-col">
                <span class="text-sm font-semibold" style="color: var(--text-secondary);">{{ auth.user?.full_name }}</span>
                <span class="text-xs capitalize" style="color: var(--brand-teal);">{{ auth.user?.role?.replace('_', ' ') }}</span>
              </div>
            </div>
            <div class="text-[10px] text-center" style="color: var(--text-faint);">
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
/* Theme-aware nav link states */
.nav-link--active {
  background-color: var(--brand-teal-dim);
  color: var(--brand-teal);
}

.nav-link--idle {
  color: var(--text-muted);
}

.nav-link--idle:hover {
  background-color: var(--bg-hover);
  color: var(--text-primary);
}
</style>
