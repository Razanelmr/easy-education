import 'package:cloud_firestore/cloud_firestore.dart';

class EstablishmentModel {
  final String id;
  final String name;
  final String address;
  final String communeId;

  EstablishmentModel({
    required this.id,
    required this.name,
    required this.address,
    required this.communeId,
  });

  factory EstablishmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EstablishmentModel(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      communeId: data['communeId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'address': address,
      'communeId': communeId,
    };
  }

  EstablishmentModel copyWith({
    String? id,
    String? name,
    String? address,
    String? communeId,
  }) {
    return EstablishmentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      communeId: communeId ?? this.communeId,
    );
  }
}

class CommuneModel {
  final String id;
  final String name;
  final String governorateId;

  CommuneModel({
    required this.id,
    required this.name,
    required this.governorateId,
  });

  factory CommuneModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommuneModel(
      id: doc.id,
      name: data['name'] ?? '',
      governorateId: data['governorateId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'governorateId': governorateId,
    };
  }

  CommuneModel copyWith({
    String? id,
    String? name,
    String? governorateId,
  }) {
    return CommuneModel(
      id: id ?? this.id,
      name: name ?? this.name,
      governorateId: governorateId ?? this.governorateId,
    );
  }
}
