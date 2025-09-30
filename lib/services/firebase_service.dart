import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../models/teacher_model.dart';
import '../models/pedagogical_document_model.dart';
import '../models/attendance_model.dart';
import '../models/grades_model.dart';
import '../models/establishment_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Teachers Collection Methods
  Future<List<TeacherModel>> getTeachersByEstablishment(String establishmentId) async {
    try {
      final querySnapshot = await _firestore
          .collection('teachers')
          .where('establishmentId', isEqualTo: establishmentId)
          .get();

      return querySnapshot.docs
          .map((doc) => TeacherModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب بيانات الأساتذة: $e');
    }
  }

  Future<List<TeacherModel>> getTeachersByCommunes(List<String> communeIds) async {
    try {
      // First get establishments in these communes
      final establishmentsQuery = await _firestore
          .collection('establishments')
          .where('communeId', whereIn: communeIds)
          .get();

      final establishmentIds = establishmentsQuery.docs.map((doc) => doc.id).toList();

      if (establishmentIds.isEmpty) return [];

      // Then get teachers in these establishments
      final teachersQuery = await _firestore
          .collection('teachers')
          .where('establishmentId', whereIn: establishmentIds)
          .get();

      return teachersQuery.docs
          .map((doc) => TeacherModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب بيانات الأساتذة: $e');
    }
  }

  Future<TeacherModel?> getTeacherByUserId(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('teachers')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return TeacherModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب بيانات الأستاذ: $e');
    }
  }

  Future<void> createTeacher(TeacherModel teacher) async {
    try {
      await _firestore.collection('teachers').add(teacher.toFirestore());
    } catch (e) {
      throw Exception('خطأ في إنشاء ملف الأستاذ: $e');
    }
  }

  // Pedagogical Documents Methods
  Future<List<PedagogicalDocumentModel>> getDocumentsByTeacher(String teacherId) async {
    try {
      final querySnapshot = await _firestore
          .collection('pedagogical_documents')
          .where('teacherId', isEqualTo: teacherId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => PedagogicalDocumentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب الوثائق: $e');
    }
  }

  Future<List<PedagogicalDocumentModel>> getDocumentsByType(
      String teacherId, DocumentType type) async {
    try {
      final querySnapshot = await _firestore
          .collection('pedagogical_documents')
          .where('teacherId', isEqualTo: teacherId)
          .where('type', isEqualTo: type.toString().split('.').last)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => PedagogicalDocumentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب الوثائق: $e');
    }
  }

  Future<String> createDocument(PedagogicalDocumentModel document) async {
    try {
      final docRef = await _firestore
          .collection('pedagogical_documents')
          .add(document.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('خطأ في إنشاء الوثيقة: $e');
    }
  }

  Future<void> updateDocument(PedagogicalDocumentModel document) async {
    try {
      await _firestore
          .collection('pedagogical_documents')
          .doc(document.id)
          .update(document.toFirestore());
    } catch (e) {
      throw Exception('خطأ في تحديث الوثيقة: $e');
    }
  }

  // File Upload Methods
  Future<String> uploadFile(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('خطأ في رفع الملف: $e');
    }
  }

  Future<void> deleteFile(String path) async {
    try {
      await _storage.ref().child(path).delete();
    } catch (e) {
      throw Exception('خطأ في حذف الملف: $e');
    }
  }

  // Attendance Methods
  Future<List<AttendanceModel>> getAttendanceByTeacher(String teacherId) async {
    try {
      final querySnapshot = await _firestore
          .collection('attendance')
          .where('teacherId', isEqualTo: teacherId)
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب بيانات الحضور: $e');
    }
  }

  Future<AttendanceModel?> getAttendanceByDate(
      String teacherId, String level, DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final querySnapshot = await _firestore
          .collection('attendance')
          .where('teacherId', isEqualTo: teacherId)
          .where('level', isEqualTo: level)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return AttendanceModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب بيانات الحضور: $e');
    }
  }

  Future<String> createAttendance(AttendanceModel attendance) async {
    try {
      final docRef = await _firestore
          .collection('attendance')
          .add(attendance.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('خطأ في حفظ بيانات الحضور: $e');
    }
  }

  Future<void> updateAttendance(AttendanceModel attendance) async {
    try {
      await _firestore
          .collection('attendance')
          .doc(attendance.id)
          .update(attendance.toFirestore());
    } catch (e) {
      throw Exception('خطأ في تحديث بيانات الحضور: $e');
    }
  }

  // Grades Methods
  Future<List<GradesModel>> getGradesByTeacher(String teacherId) async {
    try {
      final querySnapshot = await _firestore
          .collection('grades')
          .where('teacherId', isEqualTo: teacherId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => GradesModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب بيانات النقاط: $e');
    }
  }

  Future<GradesModel?> getGradesByLevelAndTerm(
      String teacherId, String level, Term term) async {
    try {
      final querySnapshot = await _firestore
          .collection('grades')
          .where('teacherId', isEqualTo: teacherId)
          .where('level', isEqualTo: level)
          .where('term', isEqualTo: term.toString().split('.').last)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return GradesModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب بيانات النقاط: $e');
    }
  }

  Future<String> createGrades(GradesModel grades) async {
    try {
      final docRef = await _firestore
          .collection('grades')
          .add(grades.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('خطأ في حفظ بيانات النقاط: $e');
    }
  }

  Future<void> updateGrades(GradesModel grades) async {
    try {
      await _firestore
          .collection('grades')
          .doc(grades.id)
          .update(grades.toFirestore());
    } catch (e) {
      throw Exception('خطأ في تحديث بيانات النقاط: $e');
    }
  }

  // Establishments and Communes Methods
  Future<List<EstablishmentModel>> getAllEstablishments() async {
    try {
      final querySnapshot = await _firestore
          .collection('establishments')
          .orderBy('name')
          .get();

      return querySnapshot.docs
          .map((doc) => EstablishmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب بيانات المؤسسات: $e');
    }
  }

  Future<List<CommuneModel>> getAllCommunes() async {
    try {
      final querySnapshot = await _firestore
          .collection('communes')
          .orderBy('name')
          .get();

      return querySnapshot.docs
          .map((doc) => CommuneModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب بيانات البلديات: $e');
    }
  }

  Future<EstablishmentModel?> getEstablishmentById(String id) async {
    try {
      final doc = await _firestore
          .collection('establishments')
          .doc(id)
          .get();

      if (doc.exists) {
        return EstablishmentModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب بيانات المؤسسة: $e');
    }
  }

  Future<CommuneModel?> getCommuneById(String id) async {
    try {
      final doc = await _firestore
          .collection('communes')
          .doc(id)
          .get();

      if (doc.exists) {
        return CommuneModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب بيانات البلدية: $e');
    }
  }

  // Audit Logs
  Future<void> logAction({
    required String action,
    required String actorId,
    required String targetType,
    required String targetId,
  }) async {
    try {
      await _firestore.collection('audit_logs').add({
        'action': action,
        'actorId': actorId,
        'targetType': targetType,
        'targetId': targetId,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Log errors silently to avoid disrupting main functionality
      print('خطأ في تسجيل العملية: $e');
    }
  }
}
