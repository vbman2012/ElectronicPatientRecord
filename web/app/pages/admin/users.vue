<template>
  <div class="space-y-6">
    <!-- Header -->
    <div class="flex items-center justify-between gap-4">
      <div>
        <h1 class="text-2xl font-bold text-slate-100">{{ currentLang === 'ar' ? 'إدارة المستخدمين والكوادر الطبية' : 'Users & Staff Management' }}</h1>
        <p class="text-sm text-slate-400">
          {{ currentLang === 'ar' ? 'إنشاء وتعديل وإدارة حسابات الأطباء والممرضين وموظفي الاستقبال' : 'Create, edit, and manage accounts for doctors, nurses, receptionists, and admins.' }}
        </p>
      </div>
      <UButton
        color="teal"
        icon="i-heroicons-user-plus"
        @click="openAddModal"
      >
        {{ currentLang === 'ar' ? 'إضافة مستخدم جديد' : 'Add New User' }}
      </UButton>
    </div>

    <!-- Loading State -->
    <div v-if="loading" class="p-8 bg-slate-900 border border-slate-800 rounded-2xl space-y-4">
      <USkeleton class="h-8 w-1/4 bg-slate-800" />
      <USkeleton class="h-20 w-full bg-slate-800" v-for="i in 3" :key="i" />
    </div>

    <!-- Users Grid -->
    <div v-else class="space-y-4">
      <div v-if="users.length === 0" class="text-center py-16 bg-slate-900 border border-slate-800 rounded-2xl">
        <UIcon name="i-heroicons-users" class="w-12 h-12 text-slate-700 mb-2" />
        <p class="text-sm text-slate-500">{{ currentLang === 'ar' ? 'لا يوجد مستخدمون مسجلون حالياً' : 'No users registered yet.' }}</p>
      </div>

      <div v-else class="bg-slate-900 border border-slate-800 rounded-2xl overflow-hidden shadow-xl">
        <div class="overflow-x-auto">
          <table class="w-full border-collapse text-left rtl:text-right text-sm text-slate-300">
            <thead>
              <tr class="bg-slate-950 border-b border-slate-800 text-slate-400 font-semibold">
                <th class="p-4">{{ currentLang === 'ar' ? 'الاسم الكامل' : 'Full Name' }}</th>
                <th class="p-4">{{ currentLang === 'ar' ? 'البريد الإلكتروني' : 'Email' }}</th>
                <th class="p-4">{{ currentLang === 'ar' ? 'الدور الطبي' : 'Role' }}</th>
                <th class="p-4">{{ currentLang === 'ar' ? 'الحالة' : 'Status' }}</th>
                <th class="p-4 text-right rtl:text-left">{{ currentLang === 'ar' ? 'الخيارات' : 'Actions' }}</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-slate-850">
              <tr v-for="u in users" :key="u.id" class="hover:bg-slate-850/50 transition-colors">
                <td class="p-4 font-bold text-slate-100 flex items-center gap-3">
                  <UAvatar :name="u.full_name" size="sm" class="bg-teal-500/20 text-teal-400 border border-teal-500/30" />
                  {{ u.full_name }}
                </td>
                <td class="p-4 font-mono text-xs text-slate-400">{{ u.email }}</td>
                <td class="p-4">
                  <span
                    class="px-2 py-0.5 rounded text-xs font-bold uppercase"
                    :class="getRoleBadgeClass(u.role)"
                  >
                    {{ u.role }}
                  </span>
                </td>
                <td class="p-4">
                  <span class="inline-flex items-center gap-1.5">
                    <span class="w-2 h-2 rounded-full" :class="u.is_active ? 'bg-green-400' : 'bg-red-400'"></span>
                    <span class="text-xs text-slate-400">{{ u.is_active ? (currentLang === 'ar' ? 'نشط' : 'Active') : (currentLang === 'ar' ? 'معطل' : 'Disabled') }}</span>
                  </span>
                </td>
                <td class="p-4 text-right rtl:text-left space-x-1 rtl:space-x-reverse">
                  <UButton
                    color="gray"
                    variant="ghost"
                    icon="i-heroicons-pencil-square"
                    size="xs"
                    @click="openEditModal(u)"
                  />
                  <UButton
                    color="red"
                    variant="ghost"
                    icon="i-heroicons-trash"
                    size="xs"
                    @click="handleDeleteUser(u.id)"
                  />
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <!-- User Modal (Add / Edit) -->
    <UModal v-model:open="modalOpen">
      <template #content>
        <div class="p-6 bg-slate-900 border border-slate-800 rounded-xl space-y-6">
          <div>
            <h3 class="text-lg font-bold text-slate-100">
              {{ isEdit ? (currentLang === 'ar' ? 'تعديل بيانات الحساب' : 'Edit User Account') : (currentLang === 'ar' ? 'إنشاء حساب جديد' : 'Create New Account') }}
            </h3>
            <p class="text-xs text-slate-400 mt-1">
              {{ currentLang === 'ar' ? 'أدخل البيانات الأساسية للمستخدم وعين الصلاحية الطبية المناسبة له' : 'Enter basic credentials and assign the appropriate medical permission roles.' }}
            </p>
          </div>

          <form @submit.prevent="handleSubmit" class="space-y-4">
            <UFormField :label="currentLang === 'ar' ? 'الاسم الكامل' : 'Full Name'" name="full_name" required>
              <UInput v-model="form.full_name" placeholder="Dr. John Doe" required />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'البريد الإلكتروني' : 'Email Address'" name="email" required>
              <UInput v-model="form.email" type="email" placeholder="john.doe@epr.com" required />
            </UFormField>

            <UFormField
              :label="currentLang === 'ar' ? 'كلمة المرور' : 'Password'"
              name="password"
              :required="!isEdit"
              :help="isEdit ? (currentLang === 'ar' ? 'اترك الحقل فارغاً للإبقاء على كلمة المرور القديمة' : 'Leave empty to keep current password') : undefined"
            >
              <UInput v-model="form.password" type="password" placeholder="••••••••" :required="!isEdit" />
            </UFormField>

            <UFormField :label="currentLang === 'ar' ? 'الصلاحية / الدور' : 'System Role'" name="role" required>
              <USelect v-model="form.role" :items="roleOptions" required />
            </UFormField>

            <UFormField label="" name="is_active">
              <UCheckbox v-model="form.is_active" :label="currentLang === 'ar' ? 'الحساب نشط (تمكين الدخول)' : 'Account Active (Enable access)'" />
            </UFormField>

            <div class="flex justify-end gap-3 border-t border-slate-800 pt-4">
              <UButton color="gray" variant="ghost" @click="modalOpen = false">
                {{ t('cancel') }}
              </UButton>
              <UButton type="submit" color="teal" :loading="submitting">
                {{ t('save') }}
              </UButton>
            </div>
          </form>
        </div>
      </template>
    </UModal>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { useI18n } from '~/composables/useI18n';
import { userService } from '~/services/modules/user';

const { t, currentLang } = useI18n();
const toast = useToast();

const loading = ref(true);
const users = ref([]);
const modalOpen = ref(false);
const submitting = ref(false);
const isEdit = ref(false);
const editUserId = ref(null);

const form = ref({
  full_name: '',
  email: '',
  password: '',
  role: 'doctor',
  is_active: true
});

const roleOptions = computed(() => [
  { value: 'super_admin', label: currentLang.value === 'ar' ? 'مدير النظام (Super Admin)' : 'Super Admin' },
  { value: 'doctor', label: currentLang.value === 'ar' ? 'طبيب (Doctor)' : 'Doctor' },
  { value: 'nurse', label: currentLang.value === 'ar' ? 'ممرض/ة (Nurse)' : 'Nurse' },
  { value: 'receptionist', label: currentLang.value === 'ar' ? 'موظف استقبال (Receptionist)' : 'Receptionist' }
]);

const loadUsers = async () => {
  loading.value = true;
  try {
    users.value = await userService.list();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to fetch user accounts',
      color: 'red'
    });
  } finally {
    loading.value = false;
  }
};

onMounted(() => {
  loadUsers();
});

const getRoleBadgeClass = (role) => {
  if (role === 'super_admin') return 'bg-purple-500/10 text-purple-400 border border-purple-500/20';
  if (role === 'doctor') return 'bg-teal-500/10 text-teal-400 border border-teal-500/20';
  if (role === 'nurse') return 'bg-blue-500/10 text-blue-400 border border-blue-500/20';
  return 'bg-amber-500/10 text-amber-400 border border-amber-500/20';
};

const openAddModal = () => {
  isEdit.value = false;
  editUserId.value = null;
  form.value = {
    full_name: '',
    email: '',
    password: '',
    role: 'doctor',
    is_active: true
  };
  modalOpen.value = true;
};

const openEditModal = (user) => {
  isEdit.value = true;
  editUserId.value = user.id;
  form.value = {
    full_name: user.full_name,
    email: user.email,
    password: '',
    role: user.role,
    is_active: user.is_active
  };
  modalOpen.value = true;
};

const handleSubmit = async () => {
  submitting.value = true;
  try {
    if (isEdit.value) {
      const payload = { ...form.value };
      if (!payload.password) {
        delete payload.password; // Do not send empty password to keep current
      }
      await userService.update(editUserId.value, payload);
      toast.add({
        title: currentLang.value === 'ar' ? 'تم تحديث حساب المستخدم بنجاح' : 'User account updated successfully',
        color: 'green'
      });
    } else {
      await userService.create(form.value);
      toast.add({
        title: currentLang.value === 'ar' ? 'تم إنشاء الحساب بنجاح' : 'User account created successfully',
        color: 'green'
      });
    }
    modalOpen.value = false;
    loadUsers();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to save account changes',
      color: 'red'
    });
  } finally {
    submitting.value = false;
  }
};

const handleDeleteUser = async (id) => {
  if (!confirm(currentLang.value === 'ar' ? 'هل أنت متأكد من رغبتك في حذف هذا المستخدم نهائياً؟' : 'Are you sure you want to delete this user permanently?')) return;
  try {
    await userService.delete(id);
    toast.add({
      title: currentLang.value === 'ar' ? 'تم حذف حساب المستخدم بنجاح' : 'User account deleted successfully',
      color: 'green'
    });
    loadUsers();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to delete user account',
      color: 'red'
    });
  }
};
</script>

<style scoped>
.bg-slate-850 {
  background-color: #1e293b;
}
</style>
