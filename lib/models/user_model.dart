import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { teacher, inspector, director }

class UserModel {
  final String id;
  final String fullName;
  final UserRole role;
  final String employeeNumber;
  final String? establishmentId;
  final List<String>? communes; // For inspectors
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.role,
    required this.employeeNumber,
    this.establishmentId,
    this.communes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      fullName: data['fullName'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == data['role'],
        orElse: () => UserRole.teacher,
      ),
      employeeNumber: data['employeeNumber'] ?? '',
      establishmentId: data['establishmentId'],
      communes: data['communes'] != null 
          ? List<String>.from(data['communes']) 
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'role': role.toString().split('.').last,
      'employeeNumber': employeeNumber,
      'establishmentId': establishmentId,
      'communes': communes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    UserRole? role,
    String? employeeNumber,
    String? establishmentId,
    List<String>? communes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      employeeNumber: employeeNumber ?? this.employeeNumber,
      establishmentId: establishmentId ?? this.establishmentId,
      communes: communes ?? this.communes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
