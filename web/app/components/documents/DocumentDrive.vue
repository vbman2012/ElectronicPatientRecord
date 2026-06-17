<template>
  <div class="space-y-6">
    <!-- Action Header -->
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-4" style="border-bottom: 1px solid var(--border-color);">
      <div class="flex items-center gap-3">
        <UIcon name="i-heroicons-folder-open" class="w-6 h-6 text-brand" />
        <h3 class="text-base font-bold" style="color: var(--text-primary);">
          {{ currentLang === 'ar' ? 'سجل الملفات والمستندات الطبية' : 'Patient Document Drive' }}
        </h3>
      </div>
      <div>
        <UButton
          color="teal"
          variant="soft"
          icon="i-heroicons-cloud-arrow-up"
          size="sm"
          @click="uploadModalOpen = true"
        >
          {{ t('upload') }}
        </UButton>
      </div>
    </div>

    <!-- Category Filters -->
    <div class="flex flex-wrap gap-2">
      <UButton
        v-for="cat in categories"
        :key="cat.value"
        size="xs"
        :color="selectedCategory === cat.value ? 'teal' : 'gray'"
        :variant="selectedCategory === cat.value ? 'solid' : 'soft'"
        @click="selectedCategory = cat.value"
        class="capitalize"
      >
        {{ cat.label }}
      </UButton>
    </div>

    <!-- Loading Skeleton -->
    <div v-if="loading" class="grid grid-cols-1 md:grid-cols-3 gap-6">
      <USkeleton class="h-32 w-full rounded-xl" style="background-color: var(--bg-card); border: 1px solid var(--border-color);" />
      <USkeleton class="h-32 w-full rounded-xl" style="background-color: var(--bg-card); border: 1px solid var(--border-color);" />
      <USkeleton class="h-32 w-full rounded-xl" style="background-color: var(--bg-card); border: 1px solid var(--border-color);" />
    </div>

    <!-- Empty State -->
    <div v-else-if="filteredDocs.length === 0" class="text-center py-16 rounded-2xl" style="background-color: var(--bg-surface); border: 1px dashed var(--border-color);">
      <UIcon name="i-heroicons-document-text" class="w-12 h-12 mb-2" style="color: var(--text-faint);" />
      <p class="text-sm" style="color: var(--text-muted);">
        {{ currentLang === 'ar' ? 'لا توجد مستندات مرفوعة في هذا القسم' : 'No documents uploaded in this category.' }}
      </p>
    </div>

    <!-- Documents Grid -->
    <div v-else class="grid grid-cols-1 md:grid-cols-3 gap-6">
      <div
        v-for="doc in filteredDocs"
        :key="doc.id"
        class="group p-5 rounded-2xl transition-all shadow-lg flex flex-col justify-between relative theme-card"
        style="border: 1px solid var(--border-color);"
        @mouseenter="$event.currentTarget.style.borderColor = 'var(--border-strong)'"
        @mouseleave="$event.currentTarget.style.borderColor = 'var(--border-color)'"
      >
        <!-- Category Badge -->
        <div class="absolute top-4 right-4 rtl:right-auto rtl:left-4">
          <span class="px-2 py-0.5 rounded text-[10px] font-bold uppercase" style="background-color: var(--bg-surface-2); color: var(--text-muted); border: 1px solid var(--border-color);">
            {{ formatCategory(doc.category) }}
          </span>
        </div>

        <div class="space-y-4">
          <!-- File Icon & Details -->
          <div class="flex items-start gap-3">
            <span class="p-3 rounded-xl flex items-center justify-center shrink-0" style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);">
              <UIcon :name="getFileIcon(doc.file_type)" :class="getFileIconColor(doc.file_type)" class="w-6 h-6" />
            </span>
            <div class="pr-16 rtl:pr-0 rtl:pl-16">
              <h4 class="text-sm font-bold line-clamp-1 transition-colors group-hover:text-brand" :title="doc.file_name" style="color: var(--text-primary);">
                {{ doc.file_name }}
              </h4>
              <span class="text-[11px] block mt-0.5" style="color: var(--text-faint);">{{ doc.issuing_authority || '-' }}</span>
            </div>
          </div>

          <!-- Tags -->
          <div v-if="doc.tags" class="flex flex-wrap gap-1.5 pt-1">
            <span
              v-for="tag in doc.tags.split(',')"
              :key="tag"
              class="px-1.5 py-0.5 rounded text-[10px] border"
              style="background-color: var(--brand-teal-soft); color: var(--brand-teal); border-color: var(--brand-teal-soft);"
            >
              #{{ tag.trim() }}
            </span>
          </div>

          <p v-if="doc.notes" class="text-xs line-clamp-2 leading-relaxed" style="color: var(--text-muted);">
            {{ doc.notes }}
          </p>
        </div>

        <!-- Action Buttons -->
        <div class="flex justify-between items-center pt-4 mt-4 text-xs" style="border-top: 1px solid var(--border-color); color: var(--text-faint);">
          <span>{{ formatDate(doc.document_date) }}</span>
          <div class="flex gap-1">
            <!-- Download Button -->
            <UButton
              color="teal"
              variant="ghost"
              icon="i-heroicons-arrow-down-tray"
              size="xs"
              @click="downloadFile(doc)"
            />
            <!-- Preview Button -->
            <UButton
              v-if="isPreviewable(doc.file_type)"
              color="cyan"
              variant="ghost"
              icon="i-heroicons-eye"
              size="xs"
              @click="previewFile(doc)"
            />
            <!-- Delete Button -->
            <UButton
              color="red"
              variant="ghost"
              icon="i-heroicons-trash"
              size="xs"
              @click="deleteFile(doc.id)"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Upload Document Modal -->
    <UModal v-model:open="uploadModalOpen" scrollable class="max-w-4xl w-full">
      <template #content>
        <div class="p-6 rounded-xl space-y-6 theme-modal">
          <div>
            <h3 class="text-lg font-bold" style="color: var(--text-primary);">{{ t('upload') }}</h3>
            <p class="text-xs mt-1" style="color: var(--text-muted);">
              {{ currentLang === 'ar' ? 'اختر ملفاً وأدخل تفاصيل المستند الطبي لحفظه' : 'Select a medical report, prescription, or radiology file to upload.' }}
            </p>
          </div>

          <form @submit.prevent="handleUpload" class="space-y-6">
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
              <!-- Left Side: Source Input (File / Camera) -->
              <div class="space-y-4">
                <!-- Upload Mode Toggle -->
                <div class="flex gap-2 p-1 rounded-lg text-xs" style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);">
                  <button
                    type="button"
                    class="flex-1 py-1.5 px-3 rounded-md font-semibold transition-colors flex items-center justify-center gap-1.5"
                    :style="uploadMode === 'file' ? { backgroundColor: 'var(--brand-teal-dim)', color: 'var(--brand-teal)', border: '1px solid var(--brand-teal-soft)' } : { color: 'var(--text-muted)' }"
                    @click="setUploadMode('file')"
                  >
                    <UIcon name="i-heroicons-document-arrow-up" class="w-4 h-4" />
                    {{ currentLang === 'ar' ? 'رفع ملف' : 'File Upload' }}
                  </button>
                  <button
                    type="button"
                    class="flex-1 py-1.5 px-3 rounded-md font-semibold transition-colors flex items-center justify-center gap-1.5"
                    :style="uploadMode === 'camera' ? { backgroundColor: 'var(--brand-teal-dim)', color: 'var(--brand-teal)', border: '1px solid var(--brand-teal-soft)' } : { color: 'var(--text-muted)' }"
                    @click="setUploadMode('camera')"
                  >
                    <UIcon name="i-heroicons-camera" class="w-4 h-4" />
                    {{ currentLang === 'ar' ? 'كاميرا / مسح ضوئي' : 'Camera / Scanner' }}
                  </button>
                </div>

                <!-- File Input -->
                <UFormField v-show="uploadMode === 'file'" :label="currentLang === 'ar' ? 'اختر ملفاً' : 'Select File'" name="file">
                  <input
                    type="file"
                    ref="fileInputRef"
                    @change="onFileSelected"
                    class="w-full text-sm file:mr-4 file:py-2 file:px-4 file:rounded-lg file:border-0 file:text-xs file:font-semibold file:cursor-pointer"
                    style="color: var(--text-muted);"
                  />
                </UFormField>

                <!-- Camera Capture -->
                <div v-show="uploadMode === 'camera'" class="space-y-3">
                  <label class="text-sm font-medium text-slate-300 block">
                    {{ currentLang === 'ar' ? 'المسح الضوئي بالكاميرا' : 'Camera Scanner' }}
                  </label>

                  <!-- Video Stream / Static Capture Preview -->
                  <div class="relative bg-slate-950 border border-slate-800 rounded-xl overflow-hidden aspect-[4/3] flex items-center justify-center">
                    <!-- 1. Live Video Stream -->
                    <video
                      v-show="cameraActive && !capturedImage"
                      ref="videoRef"
                      autoplay
                      playsinline
                      class="w-full h-full object-cover"
                    ></video>

                    <!-- Scanning Grid Overlay on Video -->
                    <div v-if="cameraActive && !capturedImage" class="absolute inset-4 border border-dashed border-teal-400/50 rounded-lg pointer-events-none flex items-center justify-center">
                      <div class="absolute inset-0 bg-teal-500/5 animate-pulse"></div>
                      <span class="text-[10px] text-teal-400/70 font-semibold px-2 py-0.5 bg-slate-900/90 rounded border border-teal-500/20">
                        {{ currentLang === 'ar' ? 'ضع المستند داخل الإطار' : 'Align document within frame' }}
                      </span>
                    </div>

                    <!-- 2. Captured Image Preview -->
                    <img
                      v-if="capturedImage"
                      :src="capturedImage"
                      class="w-full h-full object-contain"
                      alt="Captured document preview"
                    />

                    <!-- 3. Loading/Error State -->
                    <div v-if="!cameraActive && !capturedImage" class="p-6 text-center space-y-3">
                      <UIcon name="i-heroicons-video-camera" class="w-10 h-10 text-slate-600" />
                      <p class="text-xs text-slate-400">
                        {{ cameraError || (currentLang === 'ar' ? 'الكاميرا غير نشطة. اضغط لبدء التشغيل.' : 'Camera is inactive. Click start to activate.') }}
                      </p>
                      <UButton
                        type="button"
                        size="sm"
                        color="teal"
                        variant="soft"
                        icon="i-heroicons-play"
                        @click="startCamera"
                      >
                        {{ currentLang === 'ar' ? 'تشغيل الكاميرا' : 'Start Camera' }}
                      </UButton>
                    </div>
                  </div>

                  <!-- Camera Controls -->
                  <div class="flex justify-center gap-2">
                    <UButton
                      v-if="cameraActive && !capturedImage"
                      type="button"
                      color="teal"
                      icon="i-heroicons-camera"
                      size="sm"
                      @click="captureSnapshot"
                    >
                      {{ currentLang === 'ar' ? 'التقاط صورة' : 'Capture Photo' }}
                    </UButton>
                    <UButton
                      v-if="capturedImage"
                      type="button"
                      color="gray"
                      variant="soft"
                      icon="i-heroicons-arrow-path"
                      size="sm"
                      @click="retakeSnapshot"
                    >
                      {{ currentLang === 'ar' ? 'إعادة المحاولة' : 'Retake' }}
                    </UButton>
                    <UButton
                      v-if="cameraActive || capturedImage"
                      type="button"
                      color="red"
                      variant="ghost"
                      icon="i-heroicons-stop"
                      size="sm"
                      @click="stopCamera"
                    >
                      {{ currentLang === 'ar' ? 'إيقاف الكاميرا' : 'Stop' }}
                    </UButton>
                  </div>
                </div>

                <!-- Scanner Controls (visible after capture/selection of image) -->
                <div v-if="capturedImage" class="p-4 backdrop-blur-md rounded-xl space-y-4 mt-4" style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);">
                  <div class="flex items-center gap-2 pb-2" style="border-bottom: 1px solid var(--border-color);">
                    <UIcon name="i-heroicons-sparkles" class="w-4 h-4 text-brand" />
                    <span class="text-xs font-bold" style="color: var(--text-secondary);">
                      {{ currentLang === 'ar' ? 'خيارات تحسين المستند والتعرف على النصوص' : 'Document Scanner & OCR Options' }}
                    </span>
                  </div>

                  <div class="grid grid-cols-2 gap-4">
                    <!-- Scan Mode Selector -->
                    <UFormField :label="currentLang === 'ar' ? 'وضع المسح' : 'Scan Mode'">
                      <USelect
                        v-model="scanSettings.mode"
                        :items="scanModeOptions"
                        class="w-full"
                      />
                    </UFormField>

                    <!-- OCR Language Selector -->
                    <UFormField :label="currentLang === 'ar' ? 'لغة التعرف (OCR)' : 'OCR Language'">
                      <USelect
                        v-model="scanSettings.language"
                        :items="ocrLanguageOptions"
                        class="w-full"
                      />
                    </UFormField>
                  </div>

                  <!-- Auto-Crop Checkbox -->
                  <div class="flex items-center gap-2 py-1">
                    <UCheckbox
                      v-model="scanSettings.autoCrop"
                      :label="currentLang === 'ar' ? 'اكتشاف حدود الصفحة وقصها تلقائياً' : 'Auto-detect borders and perspective crop'"
                    />
                  </div>

                  <!-- Scan & Enhance Action Button -->
                  <UButton
                    type="button"
                    color="teal"
                    icon="i-heroicons-sparkles"
                    class="w-full justify-center"
                    :loading="enhancing"
                    @click="enhanceCapturedImage"
                  >
                    {{ enhancing ? (currentLang === 'ar' ? 'جاري معالجة المستند...' : 'Processing scan...') : (currentLang === 'ar' ? 'تحسين المستند والتعرف على النصوص' : 'Scan & Enhance') }}
                  </UButton>
                </div>
              </div>

              <!-- Right Side: Document Details -->
              <div class="space-y-4">
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                  <!-- Document Title -->
                  <UFormField :label="currentLang === 'ar' ? 'عنوان المستند' : 'Document Title'" name="file_name" required>
                    <UInput v-model="uploadForm.file_name" type="text" placeholder="CBC Blood Test" class="w-full" required />
                  </UFormField>

                  <!-- Category -->
                  <UFormField :label="currentLang === 'ar' ? 'التصنيف' : 'Category'" name="category" required>
                    <USelect v-model="uploadForm.category" :items="uploadCategoryOptions" class="w-full" required />
                  </UFormField>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                  <!-- Document Date -->
                  <UFormField :label="currentLang === 'ar' ? 'تاريخ المستند' : 'Document Date'" name="document_date" required>
                    <UInput v-model="uploadForm.document_date" type="date" class="w-full" required />
                  </UFormField>

                  <!-- Issuing Authority -->
                  <UFormField :label="currentLang === 'ar' ? 'الجهة المصدرة' : 'Issuing Authority'" name="issuing_authority">
                    <UInput v-model="uploadForm.issuing_authority" type="text" placeholder="City Clinic Hospital" class="w-full" />
                  </UFormField>
                </div>

                <!-- Tags -->
                <UFormField :label="currentLang === 'ar' ? 'الوسوم (مفصولة بفاصلة)' : 'Tags (comma separated)'" name="tags">
                  <UInput v-model="uploadForm.tags" type="text" placeholder="blood, cbc, lab"  class="w-full" />
                </UFormField>

                <!-- Save Format Toggle -->
                <UFormField :label="currentLang === 'ar' ? 'صيغة حفظ الملف' : 'Save Format'" name="save_as_pdf">
                  <div class="flex gap-2 p-1 rounded-lg text-xs w-full" style="background-color: var(--bg-surface-2); border: 1px solid var(--border-color);">
                    <button
                      type="button"
                      class="flex-1 py-1.5 px-3 rounded-md font-semibold transition-colors flex items-center justify-center gap-1.5"
                      :style="!uploadForm.save_as_pdf ? { backgroundColor: 'var(--brand-teal-dim)', color: 'var(--brand-teal)', border: '1px solid var(--brand-teal-soft)' } : { color: 'var(--text-muted)' }"
                      @click="uploadForm.save_as_pdf = false"
                    >
                      <UIcon name="i-heroicons-photo" class="w-4 h-4" />
                      {{ currentLang === 'ar' ? 'صورة (JPEG)' : 'Image (JPEG)' }}
                    </button>
                    <button
                      type="button"
                      class="flex-1 py-1.5 px-3 rounded-md font-semibold transition-colors flex items-center justify-center gap-1.5"
                      :style="uploadForm.save_as_pdf ? { backgroundColor: 'var(--brand-teal-dim)', color: 'var(--brand-teal)', border: '1px solid var(--brand-teal-soft)' } : { color: 'var(--text-muted)' }"
                      @click="uploadForm.save_as_pdf = true"
                    >
                      <UIcon name="i-heroicons-document-text" class="w-4 h-4" />
                      {{ currentLang === 'ar' ? 'ملف PDF' : 'PDF Document' }}
                    </button>
                  </div>
                </UFormField>

                <!-- Notes -->
                <UFormField :label="t('notes')" name="notes">
                  <UTextarea v-model="uploadForm.notes" class="w-full" placeholder="General file remarks..." :rows="3" />
                </UFormField>
              </div>
            </div>

            <!-- Actions -->
            <div class="flex justify-end gap-3 pt-4" style="border-top: 1px solid var(--border-color);">
              <UButton color="gray" variant="ghost" @click="uploadModalOpen = false">
                {{ t('cancel') }}
              </UButton>
              <UButton type="submit" color="teal" :loading="uploading">
                {{ t('upload') }}
              </UButton>
            </div>
          </form>
        </div>
      </template>
    </UModal>

    <!-- Document Previewer Modal -->
    <UModal v-model:open="previewModalOpen" class="max-w-4xl w-full">
      <template #content>
        <div class="p-6 rounded-xl space-y-4 w-full flex flex-col h-[80vh] theme-modal">
          <div class="flex justify-between items-center pb-3" style="border-bottom: 1px solid var(--border-color);">
            <h3 class="text-base font-bold" style="color: var(--text-primary);">{{ previewDoc?.file_name }}</h3>
            <UButton color="gray" variant="ghost" icon="i-heroicons-x-mark" size="sm" @click="previewModalOpen = false" />
          </div>

          <div class="flex-grow rounded-lg overflow-hidden relative flex items-center justify-center" style="background-color: var(--bg-surface-2);">
            <iframe
              v-if="previewDoc?.file_type === 'application/pdf'"
              :src="previewUrl"
              class="w-full h-full border-0"
            ></iframe>
            <img
              v-else
              :src="previewUrl"
              class="max-w-full max-h-full object-contain"
              alt="Document preview"
            />
          </div>
        </div>
      </template>
    </UModal>

    <!-- Confirm Delete Dialog -->
    <ConfirmDialog
      v-model:open="confirmOpen"
      type="danger"
      :title="currentLang === 'ar' ? 'حذف المستند' : 'Delete Document'"
      :description="confirmDescription"
      :confirm-label="currentLang === 'ar' ? 'حذف' : 'Delete'"
      :cancel-label="currentLang === 'ar' ? 'إلغاء' : 'Cancel'"
      confirm-color="red"
      :loading="deleteLoading"
      @confirm="executeDelete"
    />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue';
import { useI18n } from '~/composables/useI18n';
import { documentService } from '~/services/modules/document';

const props = defineProps({
  patientId: {
    type: String,
    required: true
  }
});

const { t, currentLang } = useI18n();
const toast = useToast();

const loading = ref(true);
const documents = ref([]);
const selectedCategory = ref('');

const uploadModalOpen = ref(false);
const uploading = ref(false);
const selectedFile = ref(null);

// Camera scanner variables
const uploadMode = ref('file'); // 'file' or 'camera'
const fileInputRef = ref(null);
const videoRef = ref(null);
const cameraActive = ref(false);
const cameraError = ref(null);
const capturedImage = ref(null);
let stream = null;

// Scanner enhancement and OCR states
const enhancing = ref(false);
const scanSettings = ref({
  mode: 'color_enhanced',
  language: 'eng+ara',
  autoCrop: true,
});

const previewModalOpen = ref(false);
const previewDoc = ref(null);
const previewUrl = ref('');

const uploadForm = ref({
  file_name: '',
  category: 'prescription',
  document_date: new Date().toISOString().substring(0, 10),
  issuing_authority: '',
  notes: '',
  tags: '',
  save_as_pdf: false
});

const categories = computed(() => [
  { value: '', label: currentLang.value === 'ar' ? 'كل المستندات' : 'All Documents' },
  { value: 'prescription', label: currentLang.value === 'ar' ? 'روشتات علاجية' : 'Prescriptions' },
  { value: 'lab_result', label: currentLang.value === 'ar' ? 'تحاليل مخبرية' : 'Lab Results' },
  { value: 'radiology', label: currentLang.value === 'ar' ? 'تقارير الأشعة' : 'Radiology' },
  { value: 'report', label: currentLang.value === 'ar' ? 'تقارير طبية' : 'Medical Reports' },
  { value: 'medical_image', label: currentLang.value === 'ar' ? 'صور طبية' : 'Clinical Images' }
]);

const uploadCategoryOptions = computed(() => [
  { value: 'prescription', label: currentLang.value === 'ar' ? 'روشتة علاجية' : 'Prescription' },
  { value: 'lab_result', label: currentLang.value === 'ar' ? 'تحليل مخبري' : 'Lab Result' },
  { value: 'radiology', label: currentLang.value === 'ar' ? 'تقرير أشعة' : 'Radiology' },
  { value: 'report', label: currentLang.value === 'ar' ? 'تقرير طبي' : 'Medical Report' },
  { value: 'medical_image', label: currentLang.value === 'ar' ? 'صورة طبية' : 'Clinical Image' }
]);

const scanModeOptions = computed(() => [
  { value: 'color_enhanced', label: currentLang.value === 'ar' ? 'ألوان محسنة' : 'Color Enhanced' },
  { value: 'black_white', label: currentLang.value === 'ar' ? 'أبيض وأسود' : 'Black & White' },
  { value: 'original', label: currentLang.value === 'ar' ? 'الأصل' : 'Original' }
]);

const ocrLanguageOptions = computed(() => [
  { value: 'eng+ara', label: currentLang.value === 'ar' ? 'إنجليزية + عربية' : 'English + Arabic' },
  { value: 'eng', label: currentLang.value === 'ar' ? 'إنجليزية فقط' : 'English Only' },
  { value: 'ara', label: currentLang.value === 'ar' ? 'عربية فقط' : 'Arabic Only' }
]);

const filteredDocs = computed(() => {
  if (!selectedCategory.value) return documents.value;
  return documents.value.filter(d => d.category === selectedCategory.value);
});

const loadDocuments = async () => {
  loading.value = true;
  try {
    documents.value = await documentService.list(props.patientId);
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to load documents',
      color: 'red'
    });
  } finally {
    loading.value = false;
  }
};

onMounted(() => {
  loadDocuments();
});

const formatCategory = (cat) => {
  const match = uploadCategoryOptions.value.find(o => o.value === cat);
  return match ? match.label : cat;
};

const formatDate = (dateStr) => {
  if (!dateStr) return '';
  const utcStr = dateStr.endsWith('Z') || dateStr.includes('+') ? dateStr : dateStr + 'Z';
  return new Date(utcStr).toLocaleDateString(currentLang.value === 'ar' ? 'ar-EG' : 'en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric'
  });
};

const getFileIcon = (type) => {
  if (type === 'application/pdf') return 'i-heroicons-document-chart-bar';
  if (type.startsWith('image/')) return 'i-heroicons-photo';
  return 'i-heroicons-document';
};

const getFileIconColor = (type) => {
  if (type === 'application/pdf') return 'text-red-400';
  if (type.startsWith('image/')) return 'text-green-400';
  return 'text-blue-400';
};

const isPreviewable = (type) => {
  return type === 'application/pdf' || type.startsWith('image/');
};

const onFileSelected = (event) => {
  const file = event.target.files[0];
  if (file) {
    selectedFile.value = file;
    // Suggest filename as title if blank
    if (!uploadForm.value.file_name) {
      uploadForm.value.file_name = file.name.replace(/\.[^/.]+$/, "");
    }
    
    // Generate a preview if selected file is an image
    if (file.type.startsWith('image/')) {
      const reader = new FileReader();
      reader.onload = (e) => {
        capturedImage.value = e.target.result;
      };
      reader.readAsDataURL(file);
    } else {
      capturedImage.value = null;
    }
  }
};

const handleUpload = async () => {
  if (!selectedFile.value) {
    toast.add({ title: 'Please select a file to upload', color: 'red' });
    return;
  }
  uploading.value = true;
  try {
    const formData = new FormData();
    formData.append('file', selectedFile.value);
    formData.append('file_name', uploadForm.value.file_name);
    formData.append('category', uploadForm.value.category);
    formData.append('document_date', uploadForm.value.document_date);
    if (uploadForm.value.issuing_authority) {
      formData.append('issuing_authority', uploadForm.value.issuing_authority);
    }
    if (uploadForm.value.notes) {
      formData.append('notes', uploadForm.value.notes);
    }
    if (uploadForm.value.tags) {
      formData.append('tags', uploadForm.value.tags);
    }
    formData.append('save_as_pdf', uploadForm.value.save_as_pdf ? 'true' : 'false');

    await documentService.upload(props.patientId, formData);
    
    toast.add({
      title: currentLang.value === 'ar' ? 'تم رفع المستند بنجاح' : 'Document uploaded successfully',
      color: 'green'
    });
    
    uploadModalOpen.value = false;
    selectedFile.value = null;
    uploadForm.value = {
      file_name: '',
      category: 'prescription',
      document_date: new Date().toISOString().substring(0, 10),
      issuing_authority: '',
      notes: '',
      tags: '',
      save_as_pdf: false
    };
    loadDocuments();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to upload document',
      color: 'red'
    });
  } finally {
    uploading.value = false;
  }
};

const downloadFile = (doc) => {
  const url = documentService.getDownloadUrl(props.patientId, doc.id);
  window.open(url, '_blank');
};

const previewFile = (doc) => {
  previewDoc.value = doc;
  previewUrl.value = documentService.getDownloadUrl(props.patientId, doc.id);
  previewModalOpen.value = true;
};

// Confirm dialog state for document deletion
const confirmOpen = ref(false);
const confirmDescription = ref('');
const deleteLoading = ref(false);
const pendingDeleteId = ref(null);

const deleteFile = async (docId) => {
  pendingDeleteId.value = docId;
  confirmDescription.value = currentLang.value === 'ar'
    ? 'هل أنت متأكد من رغبتك في حذف هذا المستند؟ لا يمكن التراجع عن هذا الإجراء.'
    : 'Are you sure you want to delete this document? This action cannot be undone.';
  confirmOpen.value = true;
};

const executeDelete = async () => {
  if (!pendingDeleteId.value) return;

  deleteLoading.value = true;
  try {
    await documentService.delete(props.patientId, pendingDeleteId.value);
    toast.add({
      title: currentLang.value === 'ar' ? 'تم حذف المستند بنجاح' : 'Document deleted successfully',
      color: 'green'
    });
    confirmOpen.value = false;
    loadDocuments();
  } catch (error) {
    toast.add({
      title: error.message || 'Failed to delete document',
      color: 'red'
    });
  } finally {
    deleteLoading.value = false;
    pendingDeleteId.value = null;
  }
};

const setUploadMode = (mode) => {
  uploadMode.value = mode;
  if (mode === 'file') {
    stopCamera();
  } else {
    startCamera();
  }
};

const startCamera = async () => {
  cameraError.value = null;
  capturedImage.value = null;
  try {
    if (stream) {
      stopCamera();
    }
    stream = await navigator.mediaDevices.getUserMedia({
      video: { facingMode: 'environment', width: { ideal: 1280 }, height: { ideal: 720 } }
    });
    if (videoRef.value) {
      videoRef.value.srcObject = stream;
    }
    cameraActive.value = true;
  } catch (err) {
    console.error('Camera access error:', err);
    cameraError.value = currentLang.value === 'ar'
      ? 'فشل الوصول إلى الكاميرا. يرجى التحقق من الصلاحيات.'
      : 'Failed to access camera. Please check permissions.';
    cameraActive.value = false;
  }
};

const stopCamera = () => {
  if (stream) {
    stream.getTracks().forEach(track => track.stop());
    stream = null;
  }
  if (videoRef.value) {
    videoRef.value.srcObject = null;
  }
  cameraActive.value = false;
};

const captureSnapshot = () => {
  if (!videoRef.value || !stream) return;
  
  const video = videoRef.value;
  const canvas = document.createElement('canvas');
  canvas.width = video.videoWidth || 640;
  canvas.height = video.videoHeight || 480;
  
  const ctx = canvas.getContext('2d');
  ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
  
  const dataUrl = canvas.toDataURL('image/jpeg', 0.85);
  capturedImage.value = dataUrl;
  
  // Convert data URL to file object
  const blob = dataURItoBlob(dataUrl);
  const file = new File([blob], `scanned_document_${Date.now()}.jpg`, { type: 'image/jpeg' });
  
  selectedFile.value = file;
  
  // Auto suggest filename
  if (!uploadForm.value.file_name) {
    const timeStr = new Date().toLocaleTimeString(currentLang.value === 'ar' ? 'ar-EG' : 'en-US', { hour: '2-digit', minute: '2-digit' }).replace(/\s/g, '');
    uploadForm.value.file_name = currentLang.value === 'ar'
      ? `مسح_ضوئي_${new Date().toISOString().substring(0, 10)}_${timeStr}`
      : `Scan_${new Date().toISOString().substring(0, 10)}_${timeStr}`;
  }
  
  stopCamera();
};

const retakeSnapshot = () => {
  capturedImage.value = null;
  selectedFile.value = null;
  startCamera();
};

// Helper to convert base64 dataURI to Blob
const dataURItoBlob = (dataURI) => {
  const byteString = atob(dataURI.split(',')[1]);
  const mimeString = dataURI.split(',')[0].split(':')[1].split(';')[0];
  const ab = new ArrayBuffer(byteString.length);
  const ia = new Uint8Array(ab);
  for (let i = 0; i < byteString.length; i++) {
    ia[i] = byteString.charCodeAt(i);
  }
  return new Blob([ab], { type: mimeString });
};

const enhanceCapturedImage = async () => {
  if (!selectedFile.value) return;
  enhancing.value = true;
  try {
    const formData = new FormData();
    formData.append('file', selectedFile.value);
    formData.append('mode', scanSettings.value.mode);
    formData.append('auto_crop', scanSettings.value.autoCrop ? 'true' : 'false');
    formData.append('language', scanSettings.value.language);

    const res = await documentService.processScan(formData);
    
    // Update preview with enhanced image
    capturedImage.value = res.processed_image;
    
    // Pre-fill notes with OCR text
    if (res.ocr_text) {
      uploadForm.value.notes = res.ocr_text;
    }
    
    // Replace selectedFile with enhanced image file so it is uploaded
    const blob = dataURItoBlob(res.processed_image);
    selectedFile.value = new File([blob], uploadForm.value.file_name.endsWith('.pdf') ? 'enhanced_document.pdf' : 'enhanced_document.jpg', { type: 'image/jpeg' });
    
    toast.add({
      title: currentLang.value === 'ar' ? 'تم تحسين المستند واستخراج النصوص بنجاح!' : 'Document enhanced and OCR text extracted successfully!',
      color: 'green'
    });
  } catch (error) {
    console.error('Enhancement error:', error);
    toast.add({
      title: error.message || 'Failed to enhance document',
      color: 'red'
    });
  } finally {
    enhancing.value = false;
  }
};

// Watcher to clean up camera on close
watch(uploadModalOpen, (newVal) => {
  if (!newVal) {
    stopCamera();
    uploadMode.value = 'file';
    capturedImage.value = null;
    scanSettings.value = {
      mode: 'color_enhanced',
      language: 'eng+ara',
      autoCrop: true,
    };
    if (fileInputRef.value) {
      fileInputRef.value.value = '';
    }
  }
});
</script>
