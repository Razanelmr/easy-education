import 'package:cloud_firestore/cloud_firestore.dart';

class PupilAttendance {
  final String name;
  final bool present;
  final String? absenceReason;
  final bool? sportsUniform;
  final bool? sick;

  PupilAttendance({
    required this.name,
    required this.present,
    this.absenceReason,
    this.sportsUniform,
    this.sick,
  });

  factory PupilAttendance.fromMap(Map<String, dynamic> map) {
    return PupilAttendance(
      name: map['name'] ?? '',
      present: map['present'] ?? false,
      absenceReason: map['absenceReason'],
      sportsUniform: map['sportsUniform'],
      sick: map['sick'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'present': present,
      'absenceReason': absenceReason,
      'sportsUniform': sportsUniform,
      'sick': sick,
    };
  }

  PupilAttendance copyWith({
    String? name,
    bool? present,
    String? absenceReason,
    bool? sportsUniform,
    bool? sick,
  }) {
    return PupilAttendance(
      name: name ?? this.name,
      present: present ?? this.present,
      absenceReason: absenceReason ?? this.absenceReason,
      sportsUniform: sportsUniform ?? this.sportsUniform,
      sick: sick ?? this.sick,
    );
  }
}

class AttendanceModel {
  final String id;
  final String teacherId;
  final String level;
  final DateTime date;
  final List<PupilAttendance> pupils;
  final DateTime createdAt;

  AttendanceModel({
    required this.id,
    required this.teacherId,
    required this.level,
    required this.date,
    required this.pupils,
    required this.createdAt,
  });

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      level: data['level'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      pupils: (data['pupils'] as List<dynamic>?)
              ?.map((pupil) => PupilAttendance.fromMap(pupil as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'level': level,
      'date': Timestamp.fromDate(date),
      'pupils': pupils.map((pupil) => pupil.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AttendanceModel copyWith({
    String? id,
    String? teacherId,
    String? level,
    DateTime? date,
    List<PupilAttendance>? pupils,
    DateTime? createdAt,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      level: level ?? this.level,
      date: date ?? this.date,
      pupils: pupils ?? this.pupils,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
