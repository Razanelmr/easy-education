import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Easy Education';
  static const String appVersion = '1.0.0';
  
  // Colors (based on Canva mockup analysis)
  static const Color primaryBlue = Color(0xFF4A90E2);
  static const Color darkBlue = Color(0xFF2E5BBA);
  static const Color lightBlue = Color(0xFF87CEEB);
  static const Color accentGreen = Color(0xFF7ED321);
  static const Color accentOrange = Color(0xFFF5A623);
  static const Color accentRed = Color(0xFFD0021B);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color darkGray = Color(0xFF666666);
  static const Color backgroundColor = Color(0xFFFAFAFA);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF333333);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFF999999);
  static const Color textWhite = Colors.white;
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, darkBlue],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Colors.white, lightGray],
  );
  
  // Spacing
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  
  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  
  // Elevation
  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;
  
  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // File Upload
  static const int maxFileSize = 20 * 1024 * 1024; // 20MB
  static const List<String> allowedFileTypes = [
    'pdf', 'xlsx', 'xls', 'csv', 'docx', 'png', 'jpg', 'jpeg', 'zip'
  ];
  
  // Document Types in Arabic
  static const Map<String, String> documentTypesArabic = {
    'cahierJournal': 'دفتر اليومية',
    'cahierPedagogique': 'الدفتر البيداغوجي',
    'carnetSuiviAbsences': 'دفتر متابعة الغيابات',
    'carnetNotes': 'دفتر النقاط',
    'cahierFormation': 'دفتر التكوين',
    'other': 'أخرى',
  };
  
  // User Roles in Arabic
  static const Map<String, String> userRolesArabic = {
    'teacher': 'أستاذ',
    'inspector': 'مفتش',
    'director': 'مدير',
  };
  
  // Terms in Arabic
  static const Map<String, String> termsArabic = {
    'trim1': 'الثلاثي الأول',
    'trim2': 'الثلاثي الثاني',
    'trim3': 'الثلاثي الثالث',
  };
  
  // Common Levels
  static const List<String> schoolLevels = [
    'التحضيري',
    'السنة الأولى',
    'السنة الثانية',
    'السنة الثالثة',
    'السنة الرابعة',
    'السنة الخامسة',
  ];
  
  // Common Subjects
  static const List<String> subjects = [
    'اللغة العربية',
    'الرياضيات',
    'التربية الإسلامية',
    'التربية المدنية',
    'التاريخ والجغرافيا',
    'التربية العلمية والتكنولوجية',
    'التربية الفنية',
    'التربية البدنية',
    'اللغة الفرنسية',
    'اللغة الإنجليزية',
  ];
  
  // Teacher Grades
  static const List<String> teacherGrades = [
    'أستاذ مساعد قسم أ',
    'أستاذ مساعد قسم ب',
    'أستاذ محاضر قسم أ',
    'أستاذ محاضر قسم ب',
    'أستاذ التعليم العالي',
  ];
  
  // Teacher Categories
  static const List<String> teacherCategories = [
    'الصنف 11',
    'الصنف 12',
    'الصنف 13',
    'الصنف 14',
    'الصنف 15',
  ];
  
  // Error Messages in Arabic
  static const Map<String, String> errorMessages = {
    'networkError': 'خطأ في الاتصال بالشبكة',
    'authError': 'خطأ في المصادقة',
    'permissionDenied': 'ليس لديك صلاحية للوصول',
    'fileUploadError': 'خطأ في رفع الملف',
    'invalidFileType': 'نوع الملف غير مدعوم',
    'fileTooLarge': 'حجم الملف كبير جداً',
    'requiredField': 'هذا الحقل مطلوب',
    'invalidEmail': 'البريد الإلكتروني غير صالح',
    'weakPassword': 'كلمة المرور ضعيفة',
    'userNotFound': 'المستخدم غير موجود',
    'wrongPassword': 'كلمة المرور غير صحيحة',
    'emailAlreadyInUse': 'البريد الإلكتروني مستخدم بالفعل',
    'operationNotAllowed': 'العملية غير مسموحة',
    'tooManyRequests': 'محاولات كثيرة، حاول لاحقاً',
    'userDisabled': 'تم تعطيل هذا الحساب',
  };
  
  // Success Messages in Arabic
  static const Map<String, String> successMessages = {
    'loginSuccess': 'تم تسجيل الدخول بنجاح',
    'logoutSuccess': 'تم تسجيل الخروج بنجاح',
    'saveSuccess': 'تم الحفظ بنجاح',
    'updateSuccess': 'تم التحديث بنجاح',
    'deleteSuccess': 'تم الحذف بنجاح',
    'uploadSuccess': 'تم رفع الملف بنجاح',
    'passwordResetSent': 'تم إرسال رابط إعادة تعيين كلمة المرور',
  };
  
  // Navigation Routes
  static const String splashRoute = '/';
  static const String loginRoute = '/login';
  static const String roleSelectionRoute = '/role-selection';
  static const String teacherDashboardRoute = '/teacher-dashboard';
  static const String inspectorDashboardRoute = '/inspector-dashboard';
  static const String directorDashboardRoute = '/director-dashboard';
  static const String documentsRoute = '/documents';
  static const String attendanceRoute = '/attendance';
  static const String gradesRoute = '/grades';
  static const String profileRoute = '/profile';
  static const String settingsRoute = '/settings';
  
  // Shared Preferences Keys
  static const String keyIsFirstLaunch = 'is_first_launch';
  static const String keyLanguage = 'language';
  static const String keyTheme = 'theme';
  static const String keyRememberMe = 'remember_me';
  static const String keyLastEmployeeNumber = 'last_employee_number';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String teachersCollection = 'teachers';
  static const String documentsCollection = 'pedagogical_documents';
  static const String attendanceCollection = 'attendance';
  static const String gradesCollection = 'grades';
  static const String establishmentsCollection = 'establishments';
  static const String communesCollection = 'communes';
  static const String auditLogsCollection = 'audit_logs';
  static const String trainingLogsCollection = 'training_logs';
}
