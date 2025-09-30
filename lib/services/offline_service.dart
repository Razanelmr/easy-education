import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import '../constants/app_constants.dart';
import '../models/pedagogical_document_model.dart';
import '../models/attendance_model.dart';
import '../models/grades_model.dart';
import 'firebase_service.dart';

class OfflineService {
  static Database? _database;
  final FirebaseService _firebaseService = FirebaseService();
  final Connectivity _connectivity = Connectivity();

  // Database initialization
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final dbPath = path.join(documentsDirectory.path, 'easy_education_offline.db');
    
    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: _createTables,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Pending sync operations table
    await db.execute('''
      CREATE TABLE pending_sync (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        operation_type TEXT NOT NULL,
        collection_name TEXT NOT NULL,
        document_id TEXT NOT NULL,
        data TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        retry_count INTEGER DEFAULT 0,
        user_id TEXT NOT NULL
      )
    ''');

    // Cached documents table
    await db.execute('''
      CREATE TABLE cached_documents (
        id TEXT PRIMARY KEY,
        collection_name TEXT NOT NULL,
        data TEXT NOT NULL,
        last_updated INTEGER NOT NULL,
        user_id TEXT NOT NULL
      )
    ''');

    // Offline pedagogical documents
    await db.execute('''
      CREATE TABLE offline_pedagogical_documents (
        id TEXT PRIMARY KEY,
        teacher_id TEXT NOT NULL,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        content TEXT,
        file_paths TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Offline attendance records
    await db.execute('''
      CREATE TABLE offline_attendance (
        id TEXT PRIMARY KEY,
        teacher_id TEXT NOT NULL,
        class_name TEXT NOT NULL,
        subject TEXT NOT NULL,
        date INTEGER NOT NULL,
        students_data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Offline grades records
    await db.execute('''
      CREATE TABLE offline_grades (
        id TEXT PRIMARY KEY,
        teacher_id TEXT NOT NULL,
        class_name TEXT NOT NULL,
        subject TEXT NOT NULL,
        evaluation_type TEXT NOT NULL,
        grades_data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Offline files table
    await db.execute('''
      CREATE TABLE offline_files (
        id TEXT PRIMARY KEY,
        file_path TEXT NOT NULL,
        original_name TEXT NOT NULL,
        mime_type TEXT,
        size INTEGER NOT NULL,
        document_id TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        is_uploaded INTEGER DEFAULT 0
      )
    ''');
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
    if (oldVersion < newVersion) {
      // Add migration logic for future versions
    }
  }

  // Connectivity management
  Future<bool> isConnected() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Stream<bool> get connectivityStream {
    return _connectivity.onConnectivityChanged.map(
      (result) => result != ConnectivityResult.none,
    );
  }

  // Offline document management
  Future<String> saveDocumentOffline(PedagogicalDocument document) async {
    final db = await database;
    
    final data = {
      'id': document.id,
      'teacher_id': document.teacherId,
      'title': document.title,
      'type': document.type,
      'content': document.content,
      'file_paths': jsonEncode(document.filePaths ?? []),
      'created_at': document.createdAt.millisecondsSinceEpoch,
      'updated_at': document.updatedAt.millisecondsSinceEpoch,
      'is_synced': 0,
    };

    await db.insert(
      'offline_pedagogical_documents',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Add to pending sync
    await _addToPendingSync(
      operationType: 'create',
      collectionName: 'pedagogical_documents',
      documentId: document.id,
      data: jsonEncode(document.toJson()),
      userId: document.teacherId,
    );

    return document.id;
  }

  Future<List<PedagogicalDocument>> getOfflineDocuments(String teacherId) async {
    final db = await database;
    
    final maps = await db.query(
      'offline_pedagogical_documents',
      where: 'teacher_id = ?',
      whereArgs: [teacherId],
      orderBy: 'updated_at DESC',
    );

    return maps.map((map) {
      return PedagogicalDocument(
        id: map['id'] as String,
        teacherId: map['teacher_id'] as String,
        title: map['title'] as String,
        type: map['type'] as String,
        content: map['content'] as String?,
        filePaths: map['file_paths'] != null 
            ? List<String>.from(jsonDecode(map['file_paths'] as String))
            : null,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
    }).toList();
  }

  Future<void> updateDocumentOffline(PedagogicalDocument document) async {
    final db = await database;
    
    final data = {
      'title': document.title,
      'type': document.type,
      'content': document.content,
      'file_paths': jsonEncode(document.filePaths ?? []),
      'updated_at': DateTime.now().millisecondsSinceEpoch,
      'is_synced': 0,
    };

    await db.update(
      'offline_pedagogical_documents',
      data,
      where: 'id = ?',
      whereArgs: [document.id],
    );

    // Add to pending sync
    await _addToPendingSync(
      operationType: 'update',
      collectionName: 'pedagogical_documents',
      documentId: document.id,
      data: jsonEncode(document.toJson()),
      userId: document.teacherId,
    );
  }

  Future<void> deleteDocumentOffline(String documentId, String teacherId) async {
    final db = await database;
    
    await db.delete(
      'offline_pedagogical_documents',
      where: 'id = ?',
      whereArgs: [documentId],
    );

    // Add to pending sync
    await _addToPendingSync(
      operationType: 'delete',
      collectionName: 'pedagogical_documents',
      documentId: documentId,
      data: jsonEncode({'id': documentId}),
      userId: teacherId,
    );
  }

  // Offline attendance management
  Future<String> saveAttendanceOffline(Attendance attendance) async {
    final db = await database;
    
    final data = {
      'id': attendance.id,
      'teacher_id': attendance.teacherId,
      'class_name': attendance.className,
      'subject': attendance.subject,
      'date': attendance.date.millisecondsSinceEpoch,
      'students_data': jsonEncode(attendance.students.map((s) => s.toJson()).toList()),
      'created_at': attendance.createdAt.millisecondsSinceEpoch,
      'updated_at': attendance.updatedAt.millisecondsSinceEpoch,
      'is_synced': 0,
    };

    await db.insert(
      'offline_attendance',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Add to pending sync
    await _addToPendingSync(
      operationType: 'create',
      collectionName: 'attendance',
      documentId: attendance.id,
      data: jsonEncode(attendance.toJson()),
      userId: attendance.teacherId,
    );

    return attendance.id;
  }

  Future<List<Attendance>> getOfflineAttendance(String teacherId) async {
    final db = await database;
    
    final maps = await db.query(
      'offline_attendance',
      where: 'teacher_id = ?',
      whereArgs: [teacherId],
      orderBy: 'date DESC',
    );

    return maps.map((map) {
      final studentsData = jsonDecode(map['students_data'] as String) as List;
      return Attendance(
        id: map['id'] as String,
        teacherId: map['teacher_id'] as String,
        className: map['class_name'] as String,
        subject: map['subject'] as String,
        date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
        students: studentsData.map((s) => AttendanceStudent.fromJson(s)).toList(),
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
    }).toList();
  }

  // Offline grades management
  Future<String> saveGradesOffline(Grades grades) async {
    final db = await database;
    
    final data = {
      'id': grades.id,
      'teacher_id': grades.teacherId,
      'class_name': grades.className,
      'subject': grades.subject,
      'evaluation_type': grades.evaluationType,
      'grades_data': jsonEncode(grades.studentGrades.map((g) => g.toJson()).toList()),
      'created_at': grades.createdAt.millisecondsSinceEpoch,
      'updated_at': grades.updatedAt.millisecondsSinceEpoch,
      'is_synced': 0,
    };

    await db.insert(
      'offline_grades',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Add to pending sync
    await _addToPendingSync(
      operationType: 'create',
      collectionName: 'grades',
      documentId: grades.id,
      data: jsonEncode(grades.toJson()),
      userId: grades.teacherId,
    );

    return grades.id;
  }

  Future<List<Grades>> getOfflineGrades(String teacherId) async {
    final db = await database;
    
    final maps = await db.query(
      'offline_grades',
      where: 'teacher_id = ?',
      whereArgs: [teacherId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) {
      final gradesData = jsonDecode(map['grades_data'] as String) as List;
      return Grades(
        id: map['id'] as String,
        teacherId: map['teacher_id'] as String,
        className: map['class_name'] as String,
        subject: map['subject'] as String,
        evaluationType: map['evaluation_type'] as String,
        studentGrades: gradesData.map((g) => StudentGrade.fromJson(g)).toList(),
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
    }).toList();
  }

  // File management for offline
  Future<String> saveFileOffline({
    required String filePath,
    required String originalName,
    required String documentId,
    String? mimeType,
  }) async {
    final db = await database;
    final file = File(filePath);
    
    if (!file.existsSync()) {
      throw Exception('File does not exist: $filePath');
    }

    final fileId = DateTime.now().millisecondsSinceEpoch.toString();
    final size = await file.length();

    final data = {
      'id': fileId,
      'file_path': filePath,
      'original_name': originalName,
      'mime_type': mimeType,
      'size': size,
      'document_id': documentId,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'is_uploaded': 0,
    };

    await db.insert('offline_files', data);
    return fileId;
  }

  Future<List<Map<String, dynamic>>> getOfflineFiles(String documentId) async {
    final db = await database;
    
    return await db.query(
      'offline_files',
      where: 'document_id = ?',
      whereArgs: [documentId],
    );
  }

  // Pending sync operations
  Future<void> _addToPendingSync({
    required String operationType,
    required String collectionName,
    required String documentId,
    required String data,
    required String userId,
  }) async {
    final db = await database;
    
    await db.insert('pending_sync', {
      'operation_type': operationType,
      'collection_name': collectionName,
      'document_id': documentId,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'retry_count': 0,
      'user_id': userId,
    });
  }

  Future<List<Map<String, dynamic>>> getPendingSyncOperations() async {
    final db = await database;
    
    return await db.query(
      'pending_sync',
      orderBy: 'timestamp ASC',
    );
  }

  // Synchronization
  Future<void> syncPendingOperations() async {
    if (!await isConnected()) {
      print('No internet connection. Skipping sync.');
      return;
    }

    final pendingOps = await getPendingSyncOperations();
    final db = await database;

    for (final op in pendingOps) {
      try {
        await _executeSyncOperation(op);
        
        // Remove from pending sync on success
        await db.delete(
          'pending_sync',
          where: 'id = ?',
          whereArgs: [op['id']],
        );

        // Mark as synced in respective table
        await _markAsSynced(op['collection_name'], op['document_id']);
        
      } catch (e) {
        print('Sync operation failed: $e');
        
        // Increment retry count
        final retryCount = (op['retry_count'] as int) + 1;
        if (retryCount >= AppConstants.maxSyncRetries) {
          // Remove operation after max retries
          await db.delete(
            'pending_sync',
            where: 'id = ?',
            whereArgs: [op['id']],
          );
        } else {
          // Update retry count
          await db.update(
            'pending_sync',
            {'retry_count': retryCount},
            where: 'id = ?',
            whereArgs: [op['id']],
          );
        }
      }
    }
  }

  Future<void> _executeSyncOperation(Map<String, dynamic> operation) async {
    final operationType = operation['operation_type'] as String;
    final collectionName = operation['collection_name'] as String;
    final documentId = operation['document_id'] as String;
    final data = jsonDecode(operation['data'] as String);

    switch (operationType) {
      case 'create':
        await _firebaseService.createDocument(collectionName, documentId, data);
        break;
      case 'update':
        await _firebaseService.updateDocument(collectionName, documentId, data);
        break;
      case 'delete':
        await _firebaseService.deleteDocument(collectionName, documentId);
        break;
    }
  }

  Future<void> _markAsSynced(String collectionName, String documentId) async {
    final db = await database;
    String tableName;

    switch (collectionName) {
      case 'pedagogical_documents':
        tableName = 'offline_pedagogical_documents';
        break;
      case 'attendance':
        tableName = 'offline_attendance';
        break;
      case 'grades':
        tableName = 'offline_grades';
        break;
      default:
        return;
    }

    await db.update(
      tableName,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [documentId],
    );
  }

  // Cache management
  Future<void> cacheDocument(String collectionName, String documentId, Map<String, dynamic> data, String userId) async {
    final db = await database;
    
    await db.insert(
      'cached_documents',
      {
        'id': documentId,
        'collection_name': collectionName,
        'data': jsonEncode(data),
        'last_updated': DateTime.now().millisecondsSinceEpoch,
        'user_id': userId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getCachedDocument(String documentId) async {
    final db = await database;
    
    final maps = await db.query(
      'cached_documents',
      where: 'id = ?',
      whereArgs: [documentId],
    );

    if (maps.isNotEmpty) {
      final data = jsonDecode(maps.first['data'] as String);
      return data;
    }

    return null;
  }

  Future<void> clearOldCache({int maxAgeInDays = 7}) async {
    final db = await database;
    final cutoffTime = DateTime.now().subtract(Duration(days: maxAgeInDays)).millisecondsSinceEpoch;
    
    await db.delete(
      'cached_documents',
      where: 'last_updated < ?',
      whereArgs: [cutoffTime],
    );
  }

  // Utility methods
  Future<int> getPendingSyncCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM pending_sync');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<bool> hasUnsyncedData(String userId) async {
    final db = await database;
    
    final pendingCount = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pending_sync WHERE user_id = ?',
      [userId],
    );
    
    return (Sqflite.firstIntValue(pendingCount) ?? 0) > 0;
  }

  Future<void> clearUserData(String userId) async {
    final db = await database;
    
    await db.delete('pending_sync', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('cached_documents', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('offline_pedagogical_documents', where: 'teacher_id = ?', whereArgs: [userId]);
    await db.delete('offline_attendance', where: 'teacher_id = ?', whereArgs: [userId]);
    await db.delete('offline_grades', where: 'teacher_id = ?', whereArgs: [userId]);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
