import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import '../constants/app_constants.dart';
import '../utils/app_utils.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload pedagogical document file
  Future<String> uploadPedagogicalDocument({
    required String teacherId,
    required String documentId,
    required File file,
    required String fileName,
  }) async {
    try {
      // Validate file
      _validateFile(file, fileName);

      // Create storage path
      final storagePath = AppUtils.getDocumentStoragePath(teacherId, documentId, fileName);
      
      // Upload file
      final ref = _storage.ref().child(storagePath);
      final uploadTask = ref.putFile(file);
      
      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        print('Upload progress: ${(progress * 100).toStringAsFixed(2)}%');
      });

      // Wait for completion
      final snapshot = await uploadTask;
      
      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload document: ${e.toString()}');
    }
  }

  // Upload multiple files
  Future<List<String>> uploadMultipleFiles({
    required String teacherId,
    required String documentId,
    required List<File> files,
    required List<String> fileNames,
  }) async {
    if (files.length != fileNames.length) {
      throw StorageException('Files and file names count mismatch');
    }

    final List<String> downloadUrls = [];
    
    for (int i = 0; i < files.length; i++) {
      try {
        final url = await uploadPedagogicalDocument(
          teacherId: teacherId,
          documentId: documentId,
          file: files[i],
          fileName: fileNames[i],
        );
        downloadUrls.add(url);
      } catch (e) {
        // If one file fails, clean up already uploaded files
        await _cleanupUploadedFiles(downloadUrls);
        throw StorageException('Failed to upload file ${fileNames[i]}: ${e.toString()}');
      }
    }
    
    return downloadUrls;
  }

  // Upload from bytes (for web compatibility)
  Future<String> uploadFromBytes({
    required String teacherId,
    required String documentId,
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) async {
    try {
      // Validate file size
      if (bytes.length > AppConstants.maxFileSize) {
        throw StorageException('File size exceeds maximum allowed size');
      }

      // Validate file type
      if (!AppUtils.isValidFileType(fileName)) {
        throw StorageException('File type not supported');
      }

      // Create storage path
      final storagePath = AppUtils.getDocumentStoragePath(teacherId, documentId, fileName);
      
      // Upload bytes
      final ref = _storage.ref().child(storagePath);
      final metadata = SettableMetadata(
        contentType: mimeType,
        customMetadata: {
          'uploadedBy': teacherId,
          'documentId': documentId,
          'originalName': fileName,
        },
      );
      
      final uploadTask = ref.putData(bytes, metadata);
      final snapshot = await uploadTask;
      
      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload file: ${e.toString()}');
    }
  }

  // Upload profile image
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      // Validate image file
      final extension = AppUtils.getFileExtension(imageFile.path);
      if (!['jpg', 'jpeg', 'png'].contains(extension)) {
        throw StorageException('Only JPG, JPEG, and PNG images are allowed');
      }

      // Check file size (max 5MB for profile images)
      final fileSize = await imageFile.length();
      if (fileSize > 5 * 1024 * 1024) {
        throw StorageException('Image size must be less than 5MB');
      }

      // Create storage path
      final storagePath = AppUtils.getProfileImagePath(userId);
      
      // Upload image
      final ref = _storage.ref().child(storagePath);
      final metadata = SettableMetadata(
        contentType: 'image/$extension',
        customMetadata: {
          'uploadedBy': userId,
          'type': 'profile_image',
        },
      );
      
      final uploadTask = ref.putFile(imageFile, metadata);
      final snapshot = await uploadTask;
      
      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload profile image: ${e.toString()}');
    }
  }

  // Download file
  Future<Uint8List?> downloadFile(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      final bytes = await ref.getData();
      return bytes;
    } catch (e) {
      throw StorageException('Failed to download file: ${e.toString()}');
    }
  }

  // Delete file
  Future<void> deleteFile(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
    } catch (e) {
      throw StorageException('Failed to delete file: ${e.toString()}');
    }
  }

  // Delete multiple files
  Future<void> deleteMultipleFiles(List<String> downloadUrls) async {
    final List<String> failedDeletions = [];
    
    for (final url in downloadUrls) {
      try {
        await deleteFile(url);
      } catch (e) {
        failedDeletions.add(url);
      }
    }
    
    if (failedDeletions.isNotEmpty) {
      throw StorageException('Failed to delete ${failedDeletions.length} files');
    }
  }

  // Get file metadata
  Future<FullMetadata> getFileMetadata(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      return await ref.getMetadata();
    } catch (e) {
      throw StorageException('Failed to get file metadata: ${e.toString()}');
    }
  }

  // List files in a directory
  Future<ListResult> listFiles(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.listAll();
    } catch (e) {
      throw StorageException('Failed to list files: ${e.toString()}');
    }
  }

  // Get teacher's documents folder
  Future<List<Reference>> getTeacherDocuments(String teacherId) async {
    try {
      final path = 'pedagogical_documents/$teacherId';
      final result = await listFiles(path);
      return result.items;
    } catch (e) {
      throw StorageException('Failed to get teacher documents: ${e.toString()}');
    }
  }

  // Calculate storage usage for a teacher
  Future<int> calculateTeacherStorageUsage(String teacherId) async {
    try {
      final documents = await getTeacherDocuments(teacherId);
      int totalSize = 0;
      
      for (final doc in documents) {
        try {
          final metadata = await doc.getMetadata();
          totalSize += metadata.size ?? 0;
        } catch (e) {
          // Skip files that can't be accessed
          continue;
        }
      }
      
      return totalSize;
    } catch (e) {
      throw StorageException('Failed to calculate storage usage: ${e.toString()}');
    }
  }

  // Validate file before upload
  void _validateFile(File file, String fileName) {
    // Check if file exists
    if (!file.existsSync()) {
      throw StorageException('File does not exist');
    }

    // Check file size
    final fileSize = file.lengthSync();
    if (fileSize > AppConstants.maxFileSize) {
      throw StorageException('File size exceeds maximum allowed size (${AppUtils.formatFileSize(AppConstants.maxFileSize)})');
    }

    // Check file type
    if (!AppUtils.isValidFileType(fileName)) {
      throw StorageException('File type not supported. Allowed types: ${AppConstants.allowedFileTypes.join(', ')}');
    }

    // Check file name
    if (fileName.isEmpty || fileName.length > 255) {
      throw StorageException('Invalid file name');
    }
  }

  // Clean up uploaded files in case of partial failure
  Future<void> _cleanupUploadedFiles(List<String> downloadUrls) async {
    for (final url in downloadUrls) {
      try {
        await deleteFile(url);
      } catch (e) {
        // Log error but don't throw - this is cleanup
        print('Failed to cleanup file $url: $e');
      }
    }
  }

  // Create a compressed version of an image
  Future<String> uploadCompressedImage({
    required String userId,
    required File imageFile,
    int quality = 85,
  }) async {
    try {
      // TODO: Implement image compression using image package
      // For now, just upload the original image
      return await uploadProfileImage(userId: userId, imageFile: imageFile);
    } catch (e) {
      throw StorageException('Failed to upload compressed image: ${e.toString()}');
    }
  }

  // Generate a unique file name
  String generateUniqueFileName(String originalName) {
    final extension = path.extension(originalName);
    final nameWithoutExtension = path.basenameWithoutExtension(originalName);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${nameWithoutExtension}_$timestamp$extension';
  }

  // Get file size from URL
  Future<int?> getFileSize(String downloadUrl) async {
    try {
      final metadata = await getFileMetadata(downloadUrl);
      return metadata.size;
    } catch (e) {
      return null;
    }
  }

  // Check if file exists
  Future<bool> fileExists(String downloadUrl) async {
    try {
      await getFileMetadata(downloadUrl);
      return true;
    } catch (e) {
      return false;
    }
  }
}

// Custom exception for storage operations
class StorageException implements Exception {
  final String message;
  
  const StorageException(this.message);
  
  @override
  String toString() => 'StorageException: $message';
}
