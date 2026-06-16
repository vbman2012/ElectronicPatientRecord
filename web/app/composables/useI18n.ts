import { ref } from 'vue';

const currentLang = ref('en');

const translations: Record<string, Record<string, string>> = {
  en: {
    // Auth & General
    app_title: 'Electronic Patient Record (EPR)',
    login_title: 'Sign in to EPR Platform',
    login_subtitle: 'Secure medical portal for authorized healthcare staff',
    email: 'Email Address',
    password: 'Password',
    login_btn: 'Sign In',
    logging_in: 'Signing in...',
    logout: 'Logout',
    dashboard: 'Dashboard',
    patients: 'Patients',
    admin_panel: 'Admin Panel',
    users_mgmt: 'Users Management',
    audit_trail: 'Audit Trail',
    english: 'English',
    arabic: 'العربية',
    
    // Dashboard Stats
    total_patients: 'Total Patients',
    active_encounters: 'Today\'s Visits',
    vitals_logged: 'Vitals Logged',
    recent_uploads: 'Recent Uploads',
    recent_activity: 'Recent Activities',
    no_activities: 'No recent activity recorded.',
    
    // Patient Profile
    patient_id: 'Patient MRN',
    full_name: 'Full Name',
    gender: 'Gender',
    dob: 'Date of Birth',
    phone: 'Phone Number',
    address: 'Home Address',
    blood_type: 'Blood Type',
    allergies: 'Allergies',
    chronic_diseases: 'Chronic Diseases',
    notes: 'General Notes',
    timeline: 'Patient Clinical Timeline',
    documents: 'Uploaded Documents',
    vitals: 'Vitals History',
    
    // Actions & Modals
    add_patient: 'Register New Patient',
    register: 'Register',
    save: 'Save Changes',
    cancel: 'Cancel',
    delete: 'Delete',
    upload: 'Upload Document',
    add_visit: 'New Consult Visit',
    log_sugar: 'Log Blood Glucose',
    log_bp: 'Log Blood Pressure',
  },
  ar: {
    // Auth & General
    app_title: 'نظام السجل الطبي الإلكتروني (EPR)',
    login_title: 'تسجيل الدخول لبوابة السجلات',
    login_subtitle: 'بوابة طبية آمنة للكوادر الصحية المصرح لها',
    email: 'البريد الإلكتروني',
    password: 'كلمة المرور',
    login_btn: 'تسجيل الدخول',
    logging_in: 'جاري الدخول...',
    logout: 'تسجيل الخروج',
    dashboard: 'لوحة التحكم',
    patients: 'المرضى',
    admin_panel: 'لوحة الإدارة',
    users_mgmt: 'إدارة المستخدمين',
    audit_trail: 'سجل العمليات',
    english: 'English',
    arabic: 'العربية',

    // Dashboard Stats
    total_patients: 'إجمالي المرضى',
    active_encounters: 'زيارات اليوم',
    vitals_logged: 'المؤشرات الحيوية',
    recent_uploads: 'الملفات المرفوعة',
    recent_activity: 'آخر العمليات',
    no_activities: 'لا توجد أنشطة مسجلة مؤخراً.',

    // Patient Profile
    patient_id: 'الرقم الطبي للمريض',
    full_name: 'الاسم الكامل',
    gender: 'الجنس',
    dob: 'تاريخ الميلاد',
    phone: 'رقم الهاتف',
    address: 'العنوان السكني',
    blood_type: 'فصيلة الدم',
    allergies: 'الحساسية للأدوية',
    chronic_diseases: 'الأمراض المزمنة',
    notes: 'ملاحظات عامة',
    timeline: 'الخط الزمني الطبي للمريض',
    documents: 'المستندات الطبية',
    vitals: 'سجل المؤشرات الحيوية',

    // Actions & Modals
    add_patient: 'تسجيل مريض جديد',
    register: 'تسجيل',
    save: 'حفظ التغييرات',
    cancel: 'إلغاء',
    delete: 'حذف',
    upload: 'رفع مستند',
    add_visit: 'تسجيل زيارة عيادة',
    log_sugar: 'قياس السكر',
    log_bp: 'قياس ضغط الدم',
  }
};

export const useI18n = () => {
  const t = (key: string): string => {
    return translations[currentLang.value]?.[key] || key;
  };

  const switchLanguage = (lang: 'en' | 'ar') => {
    currentLang.value = lang;
    if (typeof window !== 'undefined') {
      localStorage.setItem('lang', lang);
      document.documentElement.lang = lang;
      document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
    }
  };

  const initLanguage = () => {
    if (typeof window !== 'undefined') {
      const saved = localStorage.getItem('lang') as 'en' | 'ar';
      if (saved) {
        switchLanguage(saved);
      } else {
        switchLanguage('en');
      }
    }
  };

  return {
    t,
    currentLang,
    switchLanguage,
    initLanguage,
  };
};
