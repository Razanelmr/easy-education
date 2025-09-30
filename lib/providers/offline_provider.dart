import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/offline_service.dart';
import '../models/pedagogical_document_model.dart';
import '../models/attendance_model.dart';
import '../models/grades_model.dart';

// Offline Service Provider
final offlineServiceProvider = Provider<OfflineService>((ref) => OfflineService());

// Connectivity State
class ConnectivityState {
  final bool isConnected;
  final ConnectivityResult connectionType;
  final DateTime lastChecked;

  const ConnectivityState({
    required this.isConnected,
    required this.connectionType,
    required this.lastChecked,
  });

  ConnectivityState copyWith({
    bool? isConnected,
    ConnectivityResult? connectionType,
    DateTime? lastChecked,
  }) {
    return ConnectivityState(
      isConnected: isConnected ?? this.isConnected,
      connectionType: connectionType ?? this.connectionType,
      lastChecked: lastChecked ?? this.lastChecked,
    );
  }
}

// Connectivity Notifier
class ConnectivityNotifier extends StateNotifier<ConnectivityState> {
  final OfflineService _offlineService;
  final Connectivity _connectivity = Connectivity();

  ConnectivityNotifier(this._offlineService) 
      : super(ConnectivityState(
          isConnected: false,
          connectionType: ConnectivityResult.none,
          lastChecked: DateTime.now(),
        )) {
    _initConnectivity();
    _listenToConnectivityChanges();
  }

  Future<void> _initConnectivity() async {
    final isConnected = await _offlineService.isConnected();
    final connectionType = await _connectivity.checkConnectivity();
    
    state = state.copyWith(
      isConnected: isConnected,
      connectionType: connectionType,
      lastChecked: DateTime.now(),
    );
  }

  void _listenToConnectivityChanges() {
    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      final isConnected = result != ConnectivityResult.none;
      
      state = state.copyWith(
        isConnected: isConnected,
        connectionType: result,
        lastChecked: DateTime.now(),
      );

      // Trigger sync when connection is restored
      if (isConnected && !state.isConnected) {
        _triggerSync();
      }
    });
  }

  Future<void> _triggerSync() async {
    try {
      await _offlineService.syncPendingOperations();
    } catch (e) {
      print('Auto-sync failed: $e');
    }
  }

  Future<void> checkConnectivity() async {
    await _initConnectivity();
  }
}

// Connectivity Provider
final connectivityProvider = StateNotifierProvider<ConnectivityNotifier, ConnectivityState>((ref) {
  final offlineService = ref.watch(offlineServiceProvider);
  return ConnectivityNotifier(offlineService);
});

// Sync State
class SyncState {
  final bool isSyncing;
  final int pendingOperations;
  final String? error;
  final DateTime? lastSyncTime;
  final double progress;

  const SyncState({
    this.isSyncing = false,
    this.pendingOperations = 0,
    this.error,
    this.lastSyncTime,
    this.progress = 0.0,
  });

  SyncState copyWith({
    bool? isSyncing,
    int? pendingOperations,
    String? error,
    DateTime? lastSyncTime,
    double? progress,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      pendingOperations: pendingOperations ?? this.pendingOperations,
      error: error,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      progress: progress ?? this.progress,
    );
  }
}

// Sync Notifier
class SyncNotifier extends StateNotifier<SyncState> {
  final OfflineService _offlineService;

  SyncNotifier(this._offlineService) : super(const SyncState()) {
    _loadPendingOperationsCount();
  }

  Future<void> _loadPendingOperationsCount() async {
    try {
      final count = await _offlineService.getPendingSyncCount();
      state = state.copyWith(pendingOperations: count);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> syncNow() async {
    if (state.isSyncing) return;

    state = state.copyWith(isSyncing: true, error: null, progress: 0.0);

    try {
      await _offlineService.syncPendingOperations();
      
      state = state.copyWith(
        isSyncing: false,
        progress: 1.0,
        lastSyncTime: DateTime.now(),
        pendingOperations: 0,
      );
    } catch (e) {
      state = state.copyWith(
        isSyncing: false,
        error: e.toString(),
      );
    }

    // Reload pending operations count
    await _loadPendingOperationsCount();
  }

  Future<bool> hasUnsyncedData(String userId) async {
    return await _offlineService.hasUnsyncedData(userId);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void updateProgress(double progress) {
    state = state.copyWith(progress: progress);
  }
}

// Sync Provider
final syncProvider = StateNotifierProvider<SyncNotifier, SyncState>((ref) {
  final offlineService = ref.watch(offlineServiceProvider);
  return SyncNotifier(offlineService);
});

// Offline Documents Provider
final offlineDocumentsProvider = FutureProvider.family<List<PedagogicalDocument>, String>((ref, teacherId) async {
  final offlineService = ref.watch(offlineServiceProvider);
  return await offlineService.getOfflineDocuments(teacherId);
});

// Offline Attendance Provider
final offlineAttendanceProvider = FutureProvider.family<List<Attendance>, String>((ref, teacherId) async {
  final offlineService = ref.watch(offlineServiceProvider);
  return await offlineService.getOfflineAttendance(teacherId);
});

// Offline Grades Provider
final offlineGradesProvider = FutureProvider.family<List<Grades>, String>((ref, teacherId) async {
  final offlineService = ref.watch(offlineServiceProvider);
  return await offlineService.getOfflineGrades(teacherId);
});

// Document Management State
class DocumentManagementState {
  final bool isLoading;
  final String? error;
  final List<PedagogicalDocument> documents;

  const DocumentManagementState({
    this.isLoading = false,
    this.error,
    this.documents = const [],
  });

  DocumentManagementState copyWith({
    bool? isLoading,
    String? error,
    List<PedagogicalDocument>? documents,
  }) {
    return DocumentManagementState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      documents: documents ?? this.documents,
    );
  }
}

// Document Management Notifier
class DocumentManagementNotifier extends StateNotifier<DocumentManagementState> {
  final OfflineService _offlineService;
  final Ref _ref;

  DocumentManagementNotifier(this._offlineService, this._ref) : super(const DocumentManagementState());

  Future<void> loadDocuments(String teacherId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final connectivityState = _ref.read(connectivityProvider);
      List<PedagogicalDocument> documents;

      if (connectivityState.isConnected) {
        // Try to load from Firebase first
        try {
          // TODO: Load from Firebase and cache
          documents = await _offlineService.getOfflineDocuments(teacherId);
        } catch (e) {
          // Fallback to offline data
          documents = await _offlineService.getOfflineDocuments(teacherId);
        }
      } else {
        // Load from offline storage
        documents = await _offlineService.getOfflineDocuments(teacherId);
      }

      state = state.copyWith(
        isLoading: false,
        documents: documents,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<String?> saveDocument(PedagogicalDocument document) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final connectivityState = _ref.read(connectivityProvider);
      String documentId;

      if (connectivityState.isConnected) {
        // Try to save to Firebase first
        try {
          // TODO: Save to Firebase
          documentId = await _offlineService.saveDocumentOffline(document);
        } catch (e) {
          // Save offline and queue for sync
          documentId = await _offlineService.saveDocumentOffline(document);
        }
      } else {
        // Save offline
        documentId = await _offlineService.saveDocumentOffline(document);
      }

      // Reload documents
      await loadDocuments(document.teacherId);

      return documentId;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  Future<bool> updateDocument(PedagogicalDocument document) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final connectivityState = _ref.read(connectivityProvider);

      if (connectivityState.isConnected) {
        // Try to update in Firebase first
        try {
          // TODO: Update in Firebase
          await _offlineService.updateDocumentOffline(document);
        } catch (e) {
          // Update offline and queue for sync
          await _offlineService.updateDocumentOffline(document);
        }
      } else {
        // Update offline
        await _offlineService.updateDocumentOffline(document);
      }

      // Reload documents
      await loadDocuments(document.teacherId);

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteDocument(String documentId, String teacherId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final connectivityState = _ref.read(connectivityProvider);

      if (connectivityState.isConnected) {
        // Try to delete from Firebase first
        try {
          // TODO: Delete from Firebase
          await _offlineService.deleteDocumentOffline(documentId, teacherId);
        } catch (e) {
          // Delete offline and queue for sync
          await _offlineService.deleteDocumentOffline(documentId, teacherId);
        }
      } else {
        // Delete offline
        await _offlineService.deleteDocumentOffline(documentId, teacherId);
      }

      // Reload documents
      await loadDocuments(teacherId);

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Document Management Provider
final documentManagementProvider = StateNotifierProvider<DocumentManagementNotifier, DocumentManagementState>((ref) {
  final offlineService = ref.watch(offlineServiceProvider);
  return DocumentManagementNotifier(offlineService, ref);
});

// Attendance Management State and Notifier
class AttendanceManagementState {
  final bool isLoading;
  final String? error;
  final List<Attendance> attendanceRecords;

  const AttendanceManagementState({
    this.isLoading = false,
    this.error,
    this.attendanceRecords = const [],
  });

  AttendanceManagementState copyWith({
    bool? isLoading,
    String? error,
    List<Attendance>? attendanceRecords,
  }) {
    return AttendanceManagementState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      attendanceRecords: attendanceRecords ?? this.attendanceRecords,
    );
  }
}

class AttendanceManagementNotifier extends StateNotifier<AttendanceManagementState> {
  final OfflineService _offlineService;
  final Ref _ref;

  AttendanceManagementNotifier(this._offlineService, this._ref) : super(const AttendanceManagementState());

  Future<void> loadAttendance(String teacherId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final connectivityState = _ref.read(connectivityProvider);
      List<Attendance> records;

      if (connectivityState.isConnected) {
        try {
          // TODO: Load from Firebase and cache
          records = await _offlineService.getOfflineAttendance(teacherId);
        } catch (e) {
          records = await _offlineService.getOfflineAttendance(teacherId);
        }
      } else {
        records = await _offlineService.getOfflineAttendance(teacherId);
      }

      state = state.copyWith(
        isLoading: false,
        attendanceRecords: records,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<String?> saveAttendance(Attendance attendance) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final attendanceId = await _offlineService.saveAttendanceOffline(attendance);
      await loadAttendance(attendance.teacherId);
      return attendanceId;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Attendance Management Provider
final attendanceManagementProvider = StateNotifierProvider<AttendanceManagementNotifier, AttendanceManagementState>((ref) {
  final offlineService = ref.watch(offlineServiceProvider);
  return AttendanceManagementNotifier(offlineService, ref);
});

// Grades Management State and Notifier
class GradesManagementState {
  final bool isLoading;
  final String? error;
  final List<Grades> gradesRecords;

  const GradesManagementState({
    this.isLoading = false,
    this.error,
    this.gradesRecords = const [],
  });

  GradesManagementState copyWith({
    bool? isLoading,
    String? error,
    List<Grades>? gradesRecords,
  }) {
    return GradesManagementState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      gradesRecords: gradesRecords ?? this.gradesRecords,
    );
  }
}

class GradesManagementNotifier extends StateNotifier<GradesManagementState> {
  final OfflineService _offlineService;
  final Ref _ref;

  GradesManagementNotifier(this._offlineService, this._ref) : super(const GradesManagementState());

  Future<void> loadGrades(String teacherId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final connectivityState = _ref.read(connectivityProvider);
      List<Grades> records;

      if (connectivityState.isConnected) {
        try {
          // TODO: Load from Firebase and cache
          records = await _offlineService.getOfflineGrades(teacherId);
        } catch (e) {
          records = await _offlineService.getOfflineGrades(teacherId);
        }
      } else {
        records = await _offlineService.getOfflineGrades(teacherId);
      }

      state = state.copyWith(
        isLoading: false,
        gradesRecords: records,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<String?> saveGrades(Grades grades) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final gradesId = await _offlineService.saveGradesOffline(grades);
      await loadGrades(grades.teacherId);
      return gradesId;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Grades Management Provider
final gradesManagementProvider = StateNotifierProvider<GradesManagementNotifier, GradesManagementState>((ref) {
  final offlineService = ref.watch(offlineServiceProvider);
  return GradesManagementNotifier(offlineService, ref);
});

// Auto Sync Provider
final autoSyncProvider = Provider<void>((ref) {
  final connectivityState = ref.watch(connectivityProvider);
  final syncNotifier = ref.read(syncProvider.notifier);

  // Auto sync when connectivity is restored
  ref.listen(connectivityProvider, (previous, next) {
    if (previous?.isConnected == false && next.isConnected == true) {
      // Connection restored, trigger sync
      Future.delayed(const Duration(seconds: 2), () {
        syncNotifier.syncNow();
      });
    }
  });
});

// Pending Operations Count Provider
final pendingOperationsCountProvider = FutureProvider<int>((ref) async {
  final offlineService = ref.watch(offlineServiceProvider);
  return await offlineService.getPendingSyncCount();
});

// User Unsynced Data Provider
final userUnsyncedDataProvider = FutureProvider.family<bool, String>((ref, userId) async {
  final offlineService = ref.watch(offlineServiceProvider);
  return await offlineService.hasUnsyncedData(userId);
});
