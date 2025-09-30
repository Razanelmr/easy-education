import 'package:cloud_firestore/cloud_firestore.dart';

enum Term { trim1, trim2, trim3 }

class PupilRecord {
  final String name;
  final double devoirs;
  final double controle;
  final double examen;
  final double moyenne;

  PupilRecord({
    required this.name,
    required this.devoirs,
    required this.controle,
    required this.examen,
    required this.moyenne,
  });

  factory PupilRecord.fromMap(Map<String, dynamic> map) {
    return PupilRecord(
      name: map['name'] ?? '',
      devoirs: (map['devoirs'] ?? 0).toDouble(),
      controle: (map['controle'] ?? 0).toDouble(),
      examen: (map['examen'] ?? 0).toDouble(),
      moyenne: (map['moyenne'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'devoirs': devoirs,
      'controle': controle,
      'examen': examen,
      'moyenne': moyenne,
    };
  }

  // Calculate average based on weights: devoirs 30%, controle 30%, examen 40%
  static double calculateMoyenne(double devoirs, double controle, double examen) {
    return (devoirs * 0.3) + (controle * 0.3) + (examen * 0.4);
  }

  PupilRecord copyWith({
    String? name,
    double? devoirs,
    double? controle,
    double? examen,
    double? moyenne,
  }) {
    final newDevoirs = devoirs ?? this.devoirs;
    final newControle = controle ?? this.controle;
    final newExamen = examen ?? this.examen;
    
    return PupilRecord(
      name: name ?? this.name,
      devoirs: newDevoirs,
      controle: newControle,
      examen: newExamen,
      moyenne: moyenne ?? calculateMoyenne(newDevoirs, newControle, newExamen),
    );
  }
}

class GradesModel {
  final String id;
  final String teacherId;
  final String level;
  final Term term;
  final List<PupilRecord> pupilRecords;
  final DateTime createdAt;

  GradesModel({
    required this.id,
    required this.teacherId,
    required this.level,
    required this.term,
    required this.pupilRecords,
    required this.createdAt,
  });

  factory GradesModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GradesModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      level: data['level'] ?? '',
      term: Term.values.firstWhere(
        (e) => e.toString().split('.').last == data['term'],
        orElse: () => Term.trim1,
      ),
      pupilRecords: (data['pupilRecords'] as List<dynamic>?)
              ?.map((record) => PupilRecord.fromMap(record as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'level': level,
      'term': term.toString().split('.').last,
      'pupilRecords': pupilRecords.map((record) => record.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  GradesModel copyWith({
    String? id,
    String? teacherId,
    String? level,
    Term? term,
    List<PupilRecord>? pupilRecords,
    DateTime? createdAt,
  }) {
    return GradesModel(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      level: level ?? this.level,
      term: term ?? this.term,
      pupilRecords: pupilRecords ?? this.pupilRecords,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
