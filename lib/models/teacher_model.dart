import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherModel {
  final String id;
  final String userId;
  final String fullName;
  final String employeeNumber;
  final String grade; // الدرجة
  final String category; // الصنف
  final String subject; // المادة
  final String establishmentId;
  final DateTime createdAt;

  TeacherModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.employeeNumber,
    required this.grade,
    required this.category,
    required this.subject,
    required this.establishmentId,
    required this.createdAt,
  });

  factory TeacherModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TeacherModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      fullName: data['fullName'] ?? '',
      employeeNumber: data['employeeNumber'] ?? '',
      grade: data['grade'] ?? '',
      category: data['category'] ?? '',
      subject: data['subject'] ?? '',
      establishmentId: data['establishmentId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'fullName': fullName,
      'employeeNumber': employeeNumber,
      'grade': grade,
      'category': category,
      'subject': subject,
      'establishmentId': establishmentId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  TeacherModel copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? employeeNumber,
    String? grade,
    String? category,
    String? subject,
    String? establishmentId,
    DateTime? createdAt,
  }) {
    return TeacherModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      employeeNumber: employeeNumber ?? this.employeeNumber,
      grade: grade ?? this.grade,
      category: category ?? this.category,
      subject: subject ?? this.subject,
      establishmentId: establishmentId ?? this.establishmentId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
