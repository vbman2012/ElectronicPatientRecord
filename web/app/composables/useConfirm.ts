import { ref, shallowRef } from 'vue';

interface ConfirmOptions {
  type?: 'danger' | 'warning' | 'info' | 'success';
  title?: string;
  description?: string;
  confirmLabel?: string;
  cancelLabel?: string;
  confirmColor?: 'red' | 'orange' | 'blue' | 'green' | 'teal' | 'gray';
  confirmVariant?: 'solid' | 'soft' | 'outline' | 'ghost';
}

interface ConfirmState extends Required<ConfirmOptions> {
  isOpen: boolean;
  loading: boolean;
  resolve: ((value: boolean) => void) | null;
}

const state = ref<ConfirmState>({
  isOpen: false,
  loading: false,
  type: 'warning',
  title: '',
  description: '',
  confirmLabel: '',
  cancelLabel: '',
  confirmColor: 'red',
  confirmVariant: 'solid',
  resolve: null,
});

export const useConfirm = () => {
  const confirm = (options: ConfirmOptions = {}): Promise<boolean> => {
    return new Promise((resolve) => {
      state.value = {
        ...state.value,
        ...options,
        isOpen: true,
        loading: false,
        resolve,
      };
    });
  };

  const onConfirm = async () => {
    state.value.loading = true;
    // Give UI time to show loading state before resolving
    await new Promise((resolve) => setTimeout(resolve, 100));

    state.value.isOpen = false;
    state.value.loading = false;
    state.value.resolve?.(true);
    state.value.resolve = null;
  };

  const onCancel = () => {
    state.value.isOpen = false;
    state.value.loading = false;
    state.value.resolve?.(false);
    state.value.resolve = null;
  };

  // Convenience methods for common types
  const danger = (options: Omit<ConfirmOptions, 'type'>) =>
    confirm({ ...options, type: 'danger', confirmColor: options.confirmColor || 'red' });

  const warning = (options: Omit<ConfirmOptions, 'type'>) =>
    confirm({ ...options, type: 'warning', confirmColor: options.confirmColor || 'orange' });

  const info = (options: Omit<ConfirmOptions, 'type'>) =>
    confirm({ ...options, type: 'info', confirmColor: options.confirmColor || 'blue' });

  const success = (options: Omit<ConfirmOptions, 'type'>) =>
    confirm({ ...options, type: 'success', confirmColor: options.confirmColor || 'green' });

  return {
    state: readonly(state),
    confirm,
    danger,
    warning,
    info,
    success,
    onConfirm,
    onCancel,
  };
};

// Helper to make state readonly
function readonly<T>(ref: { value: T }): { value: Readonly<T> } {
  return ref as { value: Readonly<T> };
}
