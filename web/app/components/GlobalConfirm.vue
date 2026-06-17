<template>
  <ConfirmDialog
    v-model:open="confirm.state.value.isOpen"
    :type="confirm.state.value.type"
    :title="confirm.state.value.title"
    :description="confirm.state.value.description"
    :confirm-label="confirm.state.value.confirmLabel"
    :cancel-label="confirm.state.value.cancelLabel"
    :confirm-color="confirm.state.value.confirmColor"
    :confirm-variant="confirm.state.value.confirmVariant"
    :loading="confirm.state.value.loading"
    @confirm="confirm.onConfirm"
    @cancel="confirm.onCancel"
  />
</template>

<script setup>
import { useConfirm } from '~/composables/useConfirm';

// This component provides a global confirm dialog instance
// Place it in your layout (e.g., default.vue) to enable
// programmatic confirm dialogs anywhere in your app

const confirm = useConfirm();

// Expose for global access via template refs if needed
defineExpose({ confirm });
</script>
