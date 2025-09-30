import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

// Storage Service Provider
final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

// Upload State
class UploadState {
  final bool isUploading;
  final double progress;
  final String? error;
  final List<String>? downloadUrls;

  const UploadState({
    this.isUploading = false,
    this.progress = 0.0,
    this.error,
    this.downloadUrls,
  });

  UploadState copyWith({
    bool? isUploading,
    double? progress,
    String? error,
    List<String>? downloadUrls,
  }) {
    return UploadState(
      isUploading: isUploading ?? this.isUploading,
      progress: progress ?? this.progress,
      error: error,
      downloadUrls: downloadUrls ?? this.downloadUrls,
    );
  }
}

// Upload State Notifier
class UploadNotifier extends StateNotifier<UploadState> {
  final StorageService _storageService;

  UploadNotifier(this._storageService) : super(const UploadState());

  // Upload single pedagogical document
  Future<String?> uploadPedagogicalDocument({
    required String teacherId,
    required String documentId,
    required File file,
    required String fileName,
  }) async {
    state = state.copyWith(isUploading: true, progress: 0.0, error: null);

    try {
      final downloadUrl = await _storageService.uploadPedagogicalDocument(
        teacherId: teacherId,
        documentId: documentId,
        file: file,
        fileName: fileName,
      );

      state = state.copyWith(
        isUploading: false,
        progress: 1.0,
        downloadUrls: [downloadUrl],
      );

      return downloadUrl;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  // Upload multiple files
  Future<List<String>?> uploadMultipleFiles({
    required String teacherId,
    required String documentId,
    required List<File> files,
    required List<String> fileNames,
  }) async {
    state = state.copyWith(isUploading: true, progress: 0.0, error: null);

    try {
      final downloadUrls = await _storageService.uploadMultipleFiles(
        teacherId: teacherId,
        documentId: documentId,
        files: files,
        fileNames: fileNames,
      );

      state = state.copyWith(
        isUploading: false,
        progress: 1.0,
        downloadUrls: downloadUrls,
      );

      return downloadUrls;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  // Upload from bytes
  Future<String?> uploadFromBytes({
    required String teacherId,
    required String documentId,
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) async {
    state = state.copyWith(isUploading: true, progress: 0.0, error: null);

    try {
      final downloadUrl = await _storageService.uploadFromBytes(
        teacherId: teacherId,
        documentId: documentId,
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      );

      state = state.copyWith(
        isUploading: false,
        progress: 1.0,
        downloadUrls: [downloadUrl],
      );

      return downloadUrl;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  // Upload profile image
  Future<String?> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    state = state.copyWith(isUploading: true, progress: 0.0, error: null);

    try {
      final downloadUrl = await _storageService.uploadProfileImage(
        userId: userId,
        imageFile: imageFile,
      );

      state = state.copyWith(
        isUploading: false,
        progress: 1.0,
        downloadUrls: [downloadUrl],
      );

      return downloadUrl;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  // Delete file
  Future<bool> deleteFile(String downloadUrl) async {
    try {
      await _storageService.deleteFile(downloadUrl);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Delete multiple files
  Future<bool> deleteMultipleFiles(List<String> downloadUrls) async {
    try {
      await _storageService.deleteMultipleFiles(downloadUrls);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Clear state
  void clearState() {
    state = const UploadState();
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Upload Provider
final uploadProvider = StateNotifierProvider<UploadNotifier, UploadState>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return UploadNotifier(storageService);
});

// Download State
class DownloadState {
  final bool isDownloading;
  final double progress;
  final String? error;
  final Uint8List? data;

  const DownloadState({
    this.isDownloading = false,
    this.progress = 0.0,
    this.error,
    this.data,
  });

  DownloadState copyWith({
    bool? isDownloading,
    double? progress,
    String? error,
    Uint8List? data,
  }) {
    return DownloadState(
      isDownloading: isDownloading ?? this.isDownloading,
      progress: progress ?? this.progress,
      error: error,
      data: data ?? this.data,
    );
  }
}

// Download State Notifier
class DownloadNotifier extends StateNotifier<DownloadState> {
  final StorageService _storageService;

  DownloadNotifier(this._storageService) : super(const DownloadState());

  // Download file
  Future<Uint8List?> downloadFile(String downloadUrl) async {
    state = state.copyWith(isDownloading: true, progress: 0.0, error: null);

    try {
      final data = await _storageService.downloadFile(downloadUrl);

      state = state.copyWith(
        isDownloading: false,
        progress: 1.0,
        data: data,
      );

      return data;
    } catch (e) {
      state = state.copyWith(
        isDownloading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  // Clear state
  void clearState() {
    state = const DownloadState();
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Download Provider
final downloadProvider = StateNotifierProvider<DownloadNotifier, DownloadState>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return DownloadNotifier(storageService);
});

// Storage Usage Provider
final storageUsageProvider = FutureProvider.family<int, String>((ref, teacherId) async {
  final storageService = ref.watch(storageServiceProvider);
  return await storageService.calculateTeacherStorageUsage(teacherId);
});

// File Metadata Provider
final fileMetadataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, downloadUrl) async {
  final storageService = ref.watch(storageServiceProvider);
  
  try {
    final metadata = await storageService.getFileMetadata(downloadUrl);
    return {
      'name': metadata.name,
      'size': metadata.size,
      'contentType': metadata.contentType,
      'timeCreated': metadata.timeCreated,
      'updated': metadata.updated,
      'customMetadata': metadata.customMetadata,
    };
  } catch (e) {
    throw Exception('Failed to get file metadata: $e');
  }
});

// File Existence Provider
final fileExistsProvider = FutureProvider.family<bool, String>((ref, downloadUrl) async {
  final storageService = ref.watch(storageServiceProvider);
  return await storageService.fileExists(downloadUrl);
});

// Teacher Documents Provider
final teacherDocumentsProvider = FutureProvider.family<List<String>, String>((ref, teacherId) async {
  final storageService = ref.watch(storageServiceProvider);
  
  try {
    final documents = await storageService.getTeacherDocuments(teacherId);
    final List<String> downloadUrls = [];
    
    for (final doc in documents) {
      try {
        final url = await doc.getDownloadURL();
        downloadUrls.add(url);
      } catch (e) {
        // Skip files that can't be accessed
        continue;
      }
    }
    
    return downloadUrls;
  } catch (e) {
    throw Exception('Failed to get teacher documents: $e');
  }
});

// File Upload Progress Provider
class FileUploadProgress {
  final String fileName;
  final double progress;
  final bool isCompleted;
  final String? error;

  const FileUploadProgress({
    required this.fileName,
    this.progress = 0.0,
    this.isCompleted = false,
    this.error,
  });

  FileUploadProgress copyWith({
    String? fileName,
    double? progress,
    bool? isCompleted,
    String? error,
  }) {
    return FileUploadProgress(
      fileName: fileName ?? this.fileName,
      progress: progress ?? this.progress,
      isCompleted: isCompleted ?? this.isCompleted,
      error: error,
    );
  }
}

// Multiple File Upload Notifier
class MultipleFileUploadNotifier extends StateNotifier<Map<String, FileUploadProgress>> {
  final StorageService _storageService;

  MultipleFileUploadNotifier(this._storageService) : super({});

  // Upload multiple files with individual progress tracking
  Future<Map<String, String?>> uploadMultipleFilesWithProgress({
    required String teacherId,
    required String documentId,
    required Map<String, File> files, // fileName -> File
  }) async {
    final Map<String, String?> results = {};
    
    // Initialize progress for all files
    for (final fileName in files.keys) {
      state = {
        ...state,
        fileName: FileUploadProgress(fileName: fileName),
      };
    }

    // Upload files one by one
    for (final entry in files.entries) {
      final fileName = entry.key;
      final file = entry.value;

      try {
        // Update progress to show upload started
        state = {
          ...state,
          fileName: state[fileName]!.copyWith(progress: 0.1),
        };

        final downloadUrl = await _storageService.uploadPedagogicalDocument(
          teacherId: teacherId,
          documentId: documentId,
          file: file,
          fileName: fileName,
        );

        // Update progress to completed
        state = {
          ...state,
          fileName: state[fileName]!.copyWith(
            progress: 1.0,
            isCompleted: true,
          ),
        };

        results[fileName] = downloadUrl;
      } catch (e) {
        // Update progress to show error
        state = {
          ...state,
          fileName: state[fileName]!.copyWith(
            error: e.toString(),
          ),
        };

        results[fileName] = null;
      }
    }

    return results;
  }

  // Clear all progress
  void clearProgress() {
    state = {};
  }

  // Remove specific file progress
  void removeFileProgress(String fileName) {
    final newState = Map<String, FileUploadProgress>.from(state);
    newState.remove(fileName);
    state = newState;
  }
}

// Multiple File Upload Provider
final multipleFileUploadProvider = StateNotifierProvider<MultipleFileUploadNotifier, Map<String, FileUploadProgress>>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return MultipleFileUploadNotifier(storageService);
});
