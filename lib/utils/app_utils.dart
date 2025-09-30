import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AppUtils {
  // Date formatting
  static String formatDate(DateTime date, {String? locale}) {
    final formatter = DateFormat('dd/MM/yyyy', locale ?? 'ar');
    return formatter.format(date);
  }

  static String formatDateTime(DateTime dateTime, {String? locale}) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm', locale ?? 'ar');
    return formatter.format(dateTime);
  }

  static String formatTime(DateTime time, {String? locale}) {
    final formatter = DateFormat('HH:mm', locale ?? 'ar');
    return formatter.format(time);
  }

  static String formatDateArabic(DateTime date) {
    final arabicMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    
    return '${date.day} ${arabicMonths[date.month - 1]} ${date.year}';
  }

  // File utilities
  static String getFileExtension(String fileName) {
    return fileName.split('.').last.toLowerCase();
  }

  static bool isValidFileType(String fileName) {
    final extension = getFileExtension(fileName);
    return AppConstants.allowedFileTypes.contains(extension);
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  static IconData getFileIcon(String fileName) {
    final extension = getFileExtension(fileName);
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'xlsx':
      case 'xls':
        return Icons.table_chart;
      case 'docx':
      case 'doc':
        return Icons.description;
      case 'png':
      case 'jpg':
      case 'jpeg':
        return Icons.image;
      case 'zip':
        return Icons.archive;
      default:
        return Icons.insert_drive_file;
    }
  }

  // Validation utilities
  static bool isValidEmployeeNumber(String employeeNumber) {
    return employeeNumber.isNotEmpty && employeeNumber.length >= 6;
  }

  static bool isValidPassword(String password) {
    return password.isNotEmpty && password.length >= 6;
  }

  static String? validateEmployeeNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'رقم التوظيف مطلوب';
    }
    if (value.length < 6) {
      return 'رقم التوظيف يجب أن يكون 6 أرقام على الأقل';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName مطلوب';
    }
    return null;
  }

  // Grade calculation utilities
  static double calculateAverage(double devoirs, double controle, double examen) {
    return (devoirs * 0.3) + (controle * 0.3) + (examen * 0.4);
  }

  static String getGradeStatus(double moyenne) {
    if (moyenne >= 16) return 'ممتاز';
    if (moyenne >= 14) return 'جيد جداً';
    if (moyenne >= 12) return 'جيد';
    if (moyenne >= 10) return 'مقبول';
    return 'ضعيف';
  }

  static Color getGradeColor(double moyenne) {
    if (moyenne >= 16) return Colors.green;
    if (moyenne >= 14) return Colors.lightGreen;
    if (moyenne >= 12) return Colors.orange;
    if (moyenne >= 10) return Colors.amber;
    return Colors.red;
  }

  // UI utilities
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
          textDirection: TextDirection.rtl,
        ),
        backgroundColor: isError ? Colors.red : AppConstants.primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        margin: const EdgeInsets.all(AppConstants.paddingM),
      ),
    );
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    showSnackBar(context, message, isError: true);
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    showSnackBar(context, message, isError: false);
  }

  static Future<bool?> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String content,
    String confirmText = 'تأكيد',
    String cancelText = 'إلغاء',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          content,
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  static void showLoadingDialog(BuildContext context, {String message = 'جاري التحميل...'}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: AppConstants.paddingM),
            Expanded(
              child: Text(
                message,
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }

  // Network utilities
  static String getErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('network') || errorString.contains('connection')) {
      return AppConstants.errorMessages['networkError']!;
    }
    if (errorString.contains('permission')) {
      return AppConstants.errorMessages['permissionDenied']!;
    }
    if (errorString.contains('auth')) {
      return AppConstants.errorMessages['authError']!;
    }
    
    return error.toString();
  }

  // Text direction utilities
  static TextDirection getTextDirection(String text) {
    // Simple heuristic: if text contains Arabic characters, use RTL
    final arabicRegex = RegExp(r'[\u0600-\u06FF]');
    return arabicRegex.hasMatch(text) ? TextDirection.rtl : TextDirection.ltr;
  }

  // Color utilities
  static Color lighten(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }

  static Color darken(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  // Storage path utilities
  static String getDocumentStoragePath(String teacherId, String documentId, String fileName) {
    return 'pedagogical_documents/$teacherId/$documentId/$fileName';
  }

  static String getProfileImagePath(String userId) {
    return 'profile_images/$userId.jpg';
  }

  // Attendance utilities
  static int calculatePresentCount(List<dynamic> pupils) {
    return pupils.where((pupil) => pupil['present'] == true).length;
  }

  static int calculateAbsentCount(List<dynamic> pupils) {
    return pupils.where((pupil) => pupil['present'] == false).length;
  }

  static double calculateAttendanceRate(List<dynamic> pupils) {
    if (pupils.isEmpty) return 0.0;
    final presentCount = calculatePresentCount(pupils);
    return (presentCount / pupils.length) * 100;
  }

  // Document type utilities
  static String getDocumentTypeArabic(String type) {
    return AppConstants.documentTypesArabic[type] ?? type;
  }

  static String getUserRoleArabic(String role) {
    return AppConstants.userRolesArabic[role] ?? role;
  }

  static String getTermArabic(String term) {
    return AppConstants.termsArabic[term] ?? term;
  }
}
