import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with employee number and password
  Future<UserModel?> signInWithEmployeeNumber(
      String employeeNumber, String password) async {
    try {
      // First, find the user by employee number
      final userQuery = await _firestore
          .collection('users')
          .where('employeeNumber', isEqualTo: employeeNumber)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        throw Exception('رقم التوظيف غير موجود');
      }

      final userData = userQuery.docs.first.data();
      final email = userData['email'] ?? '${employeeNumber}@easyeducation.com';

      // Sign in with email and password
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Get user data from Firestore
        final userDoc = await _firestore
            .collection('users')
            .doc(credential.user!.uid)
            .get();

        if (userDoc.exists) {
          return UserModel.fromFirestore(userDoc);
        }
      }
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('رقم التوظيف غير موجود');
        case 'wrong-password':
          throw Exception('كلمة المرور غير صحيحة');
        case 'invalid-email':
          throw Exception('البريد الإلكتروني غير صالح');
        case 'user-disabled':
          throw Exception('تم تعطيل هذا الحساب');
        default:
          throw Exception('خطأ في تسجيل الدخول: ${e.message}');
      }
    } catch (e) {
      throw Exception('خطأ غير متوقع: $e');
    }
  }

  // Create user account (for admin use)
  Future<UserModel?> createUserAccount({
    required String fullName,
    required UserRole role,
    required String employeeNumber,
    required String password,
    String? establishmentId,
    List<String>? communes,
  }) async {
    try {
      final email = '${employeeNumber}@easyeducation.com';
      
      // Create Firebase Auth user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final now = DateTime.now();
        final userModel = UserModel(
          id: credential.user!.uid,
          fullName: fullName,
          role: role,
          employeeNumber: employeeNumber,
          establishmentId: establishmentId,
          communes: communes,
          createdAt: now,
          updatedAt: now,
        );

        // Save user data to Firestore
        await _firestore
            .collection('users')
            .doc(credential.user!.uid)
            .set({
          ...userModel.toFirestore(),
          'email': email,
        });

        return userModel;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'weak-password':
          throw Exception('كلمة المرور ضعيفة جداً');
        case 'email-already-in-use':
          throw Exception('رقم التوظيف مستخدم بالفعل');
        default:
          throw Exception('خطأ في إنشاء الحساب: ${e.message}');
      }
    } catch (e) {
      throw Exception('خطأ غير متوقع: $e');
    }
  }

  // Get current user data
  Future<UserModel?> getCurrentUserData() async {
    try {
      final user = currentUser;
      if (user != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          return UserModel.fromFirestore(userDoc);
        }
      }
      return null;
    } catch (e) {
      throw Exception('خطأ في جلب بيانات المستخدم: $e');
    }
  }

  // Update user data
  Future<void> updateUserData(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update({
        ...user.copyWith(updatedAt: DateTime.now()).toFirestore(),
      });
    } catch (e) {
      throw Exception('خطأ في تحديث البيانات: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('خطأ في تسجيل الخروج: $e');
    }
  }

  // Reset password
  Future<void> resetPassword(String employeeNumber) async {
    try {
      // Find user by employee number
      final userQuery = await _firestore
          .collection('users')
          .where('employeeNumber', isEqualTo: employeeNumber)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        throw Exception('رقم التوظيف غير موجود');
      }

      final userData = userQuery.docs.first.data();
      final email = userData['email'] ?? '${employeeNumber}@easyeducation.com';

      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('رقم التوظيف غير موجود');
        default:
          throw Exception('خطأ في إرسال رابط إعادة تعيين كلمة المرور: ${e.message}');
      }
    } catch (e) {
      throw Exception('خطأ غير متوقع: $e');
    }
  }

  // Check if user has permission to access data
  Future<bool> canAccessTeacherData(String teacherId) async {
    try {
      final currentUserData = await getCurrentUserData();
      if (currentUserData == null) return false;

      // Teachers can only access their own data
      if (currentUserData.role == UserRole.teacher) {
        return currentUserData.id == teacherId;
      }

      // Get teacher data
      final teacherDoc = await _firestore
          .collection('teachers')
          .where('userId', isEqualTo: teacherId)
          .limit(1)
          .get();

      if (teacherDoc.docs.isEmpty) return false;

      final teacherData = teacherDoc.docs.first.data();

      // Directors can access teachers in their establishment
      if (currentUserData.role == UserRole.director) {
        return currentUserData.establishmentId == teacherData['establishmentId'];
      }

      // Inspectors can access teachers in their communes
      if (currentUserData.role == UserRole.inspector) {
        if (currentUserData.communes == null) return false;
        
        // Get establishment data to check commune
        final establishmentDoc = await _firestore
            .collection('establishments')
            .doc(teacherData['establishmentId'])
            .get();

        if (!establishmentDoc.exists) return false;

        final establishmentData = establishmentDoc.data()!;
        return currentUserData.communes!.contains(establishmentData['communeId']);
      }

      return false;
    } catch (e) {
      return false;
    }
  }
}
