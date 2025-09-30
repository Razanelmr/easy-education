import 'package:cloud_firestore/cloud_firestore.dart';

enum DocumentType {
  cahierJournal,
  cahierPedagogique,
  carnetSuiviAbsences,
  carnetNotes,
  cahierFormation,
  other
}

class FileInfo {
  final String storagePath;
  final String fileName;
  final String mimeType;
  final DateTime uploadedAt;

  FileInfo({
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.uploadedAt,
  });

  factory FileInfo.fromMap(Map<String, dynamic> map) {
    return FileInfo(
      storagePath: map['storagePath'] ?? '',
      fileName: map['fileName'] ?? '',
      mimeType: map['mimeType'] ?? '',
      uploadedAt: (map['uploadedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'storagePath': storagePath,
      'fileName': fileName,
      'mimeType': mimeType,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }
}

class DocumentMetadata {
  final String? niveau;
  final String? objectif;
  final String? duree;
  final String? remarques;

  DocumentMetadata({
    this.niveau,
    this.objectif,
    this.duree,
    this.remarques,
  });

  factory DocumentMetadata.fromMap(Map<String, dynamic>? map) {
    if (map == null) return DocumentMetadata();
    return DocumentMetadata(
      niveau: map['niveau'],
      objectif: map['objectif'],
      duree: map['duree'],
      remarques: map['remarques'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'niveau': niveau,
      'objectif': objectif,
      'duree': duree,
      'remarques': remarques,
    };
  }
}

class PedagogicalDocumentModel {
  final String id;
  final String teacherId;
  final DocumentType type;
  final String title;
  final String description;
  final List<FileInfo> files;
  final DocumentMetadata metadata;
  final DateTime createdAt;

  PedagogicalDocumentModel({
    required this.id,
    required this.teacherId,
    required this.type,
    required this.title,
    required this.description,
    required this.files,
    required this.metadata,
    required this.createdAt,
  });

  factory PedagogicalDocumentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PedagogicalDocumentModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      type: DocumentType.values.firstWhere(
        (e) => e.toString().split('.').last == data['type'],
        orElse: () => DocumentType.other,
      ),
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      files: (data['files'] as List<dynamic>?)
              ?.map((file) => FileInfo.fromMap(file as Map<String, dynamic>))
              .toList() ??
          [],
      metadata: DocumentMetadata.fromMap(data['metadata']),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'type': type.toString().split('.').last,
      'title': title,
      'description': description,
      'files': files.map((file) => file.toMap()).toList(),
      'metadata': metadata.toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  PedagogicalDocumentModel copyWith({
    String? id,
    String? teacherId,
    DocumentType? type,
    String? title,
    String? description,
    List<FileInfo>? files,
    DocumentMetadata? metadata,
    DateTime? createdAt,
  }) {
    return PedagogicalDocumentModel(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      files: files ?? this.files,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
