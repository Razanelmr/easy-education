import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/teacher_model.dart';
import '../models/pedagogical_document_model.dart';
import '../models/attendance_model.dart';
import '../models/grades_model.dart';
import '../models/establishment_model.dart';
import '../services/firebase_service.dart';
import 'auth_provider.dart';

// Firebase Service Provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) => FirebaseService());

// Teacher Data Providers
final currentTeacherProvider = FutureProvider<TeacherModel?>((ref) async {
  final authState = ref.watch(authProvider);
  final firebaseService = ref.watch(firebaseServiceProvider);
  
  if (authState.user?.id != null) {
    return await firebaseService.getTeacherByUserId(authState.user!.id);
  }
  return null;
});

final teachersByEstablishmentProvider = FutureProvider.family<List<TeacherModel>, String>((ref, establishmentId) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getTeachersByEstablishment(establishmentId);
});

final teachersByCommunesProvider = FutureProvider.family<List<TeacherModel>, List<String>>((ref, communeIds) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getTeachersByCommunes(communeIds);
});

// Document Providers
final teacherDocumentsProvider = FutureProvider.family<List<PedagogicalDocumentModel>, String>((ref, teacherId) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getDocumentsByTeacher(teacherId);
});

final documentsByTypeProvider = FutureProvider.family<List<PedagogicalDocumentModel>, ({String teacherId, DocumentType type})>((ref, params) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getDocumentsByType(params.teacherId, params.type);
});

final currentTeacherDocumentsProvider = FutureProvider<List<PedagogicalDocumentModel>>((ref) async {
  final currentTeacher = await ref.watch(currentTeacherProvider.future);
  final firebaseService = ref.watch(firebaseServiceProvider);
  
  if (currentTeacher?.userId != null) {
    return await firebaseService.getDocumentsByTeacher(currentTeacher!.userId);
  }
  return [];
});

// Attendance Providers
final teacherAttendanceProvider = FutureProvider.family<List<AttendanceModel>, String>((ref, teacherId) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getAttendanceByTeacher(teacherId);
});

final attendanceByDateProvider = FutureProvider.family<AttendanceModel?, ({String teacherId, String level, DateTime date})>((ref, params) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getAttendanceByDate(params.teacherId, params.level, params.date);
});

final currentTeacherAttendanceProvider = FutureProvider<List<AttendanceModel>>((ref) async {
  final currentTeacher = await ref.watch(currentTeacherProvider.future);
  final firebaseService = ref.watch(firebaseServiceProvider);
  
  if (currentTeacher?.userId != null) {
    return await firebaseService.getAttendanceByTeacher(currentTeacher!.userId);
  }
  return [];
});

// Grades Providers
final teacherGradesProvider = FutureProvider.family<List<GradesModel>, String>((ref, teacherId) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getGradesByTeacher(teacherId);
});

final gradesByLevelAndTermProvider = FutureProvider.family<GradesModel?, ({String teacherId, String level, Term term})>((ref, params) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getGradesByLevelAndTerm(params.teacherId, params.level, params.term);
});

final currentTeacherGradesProvider = FutureProvider<List<GradesModel>>((ref) async {
  final currentTeacher = await ref.watch(currentTeacherProvider.future);
  final firebaseService = ref.watch(firebaseServiceProvider);
  
  if (currentTeacher?.userId != null) {
    return await firebaseService.getGradesByTeacher(currentTeacher!.userId);
  }
  return [];
});

// Establishment and Commune Providers
final allEstablishmentsProvider = FutureProvider<List<EstablishmentModel>>((ref) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getAllEstablishments();
});

final allCommunesProvider = FutureProvider<List<CommuneModel>>((ref) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getAllCommunes();
});

final establishmentByIdProvider = FutureProvider.family<EstablishmentModel?, String>((ref, id) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getEstablishmentById(id);
});

final communeByIdProvider = FutureProvider.family<CommuneModel?, String>((ref, id) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getCommuneById(id);
});

// Inspector specific providers
final inspectorTeachersProvider = FutureProvider<List<TeacherModel>>((ref) async {
  final authState = ref.watch(authProvider);
  final firebaseService = ref.watch(firebaseServiceProvider);
  
  if (authState.user?.role == UserRole.inspector && authState.user?.communes != null) {
    return await firebaseService.getTeachersByCommunes(authState.user!.communes!);
  }
  return [];
});

// Director specific providers
final directorTeachersProvider = FutureProvider<List<TeacherModel>>((ref) async {
  final authState = ref.watch(authProvider);
  final firebaseService = ref.watch(firebaseServiceProvider);
  
  if (authState.user?.role == UserRole.director && authState.user?.establishmentId != null) {
    return await firebaseService.getTeachersByEstablishment(authState.user!.establishmentId!);
  }
  return [];
});

// Data refresh providers
class DataRefreshNotifier extends StateNotifier<int> {
  DataRefreshNotifier() : super(0);

  void refresh() {
    state++;
  }
}

final dataRefreshProvider = StateNotifierProvider<DataRefreshNotifier, int>((ref) {
  return DataRefreshNotifier();
});

// Helper to refresh all data
final refreshAllDataProvider = Provider<VoidCallback>((ref) {
  return () {
    ref.invalidate(currentTeacherProvider);
    ref.invalidate(currentTeacherDocumentsProvider);
    ref.invalidate(currentTeacherAttendanceProvider);
    ref.invalidate(currentTeacherGradesProvider);
    ref.invalidate(inspectorTeachersProvider);
    ref.invalidate(directorTeachersProvider);
    ref.read(dataRefreshProvider.notifier).refresh();
  };
});
