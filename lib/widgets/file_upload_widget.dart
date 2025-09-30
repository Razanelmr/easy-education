import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../constants/app_constants.dart';
import '../providers/storage_provider.dart';
import '../utils/app_utils.dart';

class FileUploadWidget extends ConsumerStatefulWidget {
  final String teacherId;
  final String documentId;
  final Function(List<String> downloadUrls)? onUploadComplete;
  final Function(String error)? onUploadError;
  final bool allowMultiple;
  final List<String>? allowedExtensions;
  final String? helpText;

  const FileUploadWidget({
    super.key,
    required this.teacherId,
    required this.documentId,
    this.onUploadComplete,
    this.onUploadError,
    this.allowMultiple = true,
    this.allowedExtensions,
    this.helpText,
  });

  @override
  ConsumerState<FileUploadWidget> createState() => _FileUploadWidgetState();
}

class _FileUploadWidgetState extends ConsumerState<FileUploadWidget> {
  List<PlatformFile> _selectedFiles = [];
  bool _isDragOver = false;

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(uploadProvider);
    final multipleUploadState = ref.watch(multipleFileUploadProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // File Selection Area
        _buildFileSelectionArea(uploadState.isUploading),
        
        if (widget.helpText != null) ...[
          const SizedBox(height: AppConstants.paddingS),
          Text(
            widget.helpText!,
            style: const TextStyle(
              fontSize: 12,
              color: AppConstants.textSecondary,
            ),
            textDirection: TextDirection.rtl,
          ),
        ],
        
        // Selected Files List
        if (_selectedFiles.isNotEmpty) ...[
          const SizedBox(height: AppConstants.paddingM),
          _buildSelectedFilesList(),
        ],
        
        // Upload Progress
        if (uploadState.isUploading || multipleUploadState.isNotEmpty) ...[
          const SizedBox(height: AppConstants.paddingM),
          _buildUploadProgress(uploadState, multipleUploadState),
        ],
        
        // Error Display
        if (uploadState.error != null) ...[
          const SizedBox(height: AppConstants.paddingM),
          _buildErrorDisplay(uploadState.error!),
        ],
        
        // Upload Button
        if (_selectedFiles.isNotEmpty && !uploadState.isUploading) ...[
          const SizedBox(height: AppConstants.paddingM),
          _buildUploadButton(),
        ],
      ],
    );
  }

  Widget _buildFileSelectionArea(bool isUploading) {
    return GestureDetector(
      onTap: isUploading ? null : _selectFiles,
      child: DragTarget<List<File>>(
        onWillAccept: (data) => !isUploading,
        onAccept: (files) {
          _handleDroppedFiles(files);
        },
        onMove: (details) {
          setState(() {
            _isDragOver = true;
          });
        },
        onLeave: (data) {
          setState(() {
            _isDragOver = false;
          });
        },
        builder: (context, candidateData, rejectedData) {
          return AnimatedContainer(
            duration: AppConstants.animationFast,
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: _isDragOver 
                  ? AppConstants.primaryBlue.withOpacity(0.1)
                  : AppConstants.lightGray.withOpacity(0.5),
              border: Border.all(
                color: _isDragOver 
                    ? AppConstants.primaryBlue
                    : AppConstants.lightGray,
                width: 2,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isDragOver ? Icons.cloud_upload : Icons.cloud_upload_outlined,
                  size: 40,
                  color: _isDragOver 
                      ? AppConstants.primaryBlue
                      : AppConstants.textSecondary,
                ),
                const SizedBox(height: AppConstants.paddingS),
                Text(
                  _isDragOver 
                      ? 'اسحب الملفات هنا'
                      : 'اضغط لاختيار الملفات أو اسحبها هنا',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: _isDragOver 
                        ? AppConstants.primaryBlue
                        : AppConstants.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Text(
                  'الحد الأقصى: ${AppUtils.formatFileSize(AppConstants.maxFileSize)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppConstants.textLight,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSelectedFilesList() {
    return Card(
      elevation: AppConstants.elevationS,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الملفات المحددة (${_selectedFiles.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedFiles.clear();
                    });
                  },
                  child: const Text(
                    'مسح الكل',
                    style: TextStyle(color: AppConstants.accentRed),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingS),
            ...List.generate(_selectedFiles.length, (index) {
              final file = _selectedFiles[index];
              return _buildFileItem(file, index);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFileItem(PlatformFile file, int index) {
    final fileSize = file.size;
    final isValidSize = fileSize <= AppConstants.maxFileSize;
    final isValidType = widget.allowedExtensions?.contains(
      AppUtils.getFileExtension(file.name)
    ) ?? AppUtils.isValidFileType(file.name);

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: (!isValidSize || !isValidType) 
            ? AppConstants.accentRed.withOpacity(0.1)
            : AppConstants.lightGray.withOpacity(0.3),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        border: Border.all(
          color: (!isValidSize || !isValidType) 
              ? AppConstants.accentRed
              : AppConstants.lightGray,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // File Icon
          Icon(
            AppUtils.getFileIcon(file.name),
            size: 24,
            color: (!isValidSize || !isValidType) 
                ? AppConstants.accentRed
                : AppConstants.primaryBlue,
          ),
          
          const SizedBox(width: AppConstants.paddingM),
          
          // File Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: (!isValidSize || !isValidType) 
                        ? AppConstants.accentRed
                        : AppConstants.textPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Row(
                  children: [
                    Text(
                      AppUtils.formatFileSize(fileSize),
                      style: TextStyle(
                        fontSize: 12,
                        color: (!isValidSize || !isValidType) 
                            ? AppConstants.accentRed
                            : AppConstants.textSecondary,
                      ),
                    ),
                    if (!isValidSize) ...[
                      const SizedBox(width: AppConstants.paddingS),
                      const Text(
                        '• حجم كبير جداً',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppConstants.accentRed,
                        ),
                      ),
                    ],
                    if (!isValidType) ...[
                      const SizedBox(width: AppConstants.paddingS),
                      const Text(
                        '• نوع غير مدعوم',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppConstants.accentRed,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          
          // Remove Button
          IconButton(
            onPressed: () {
              setState(() {
                _selectedFiles.removeAt(index);
              });
            },
            icon: const Icon(
              Icons.close,
              color: AppConstants.accentRed,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadProgress(UploadState uploadState, Map<String, FileUploadProgress> multipleUploadState) {
    if (multipleUploadState.isNotEmpty) {
      return Card(
        elevation: AppConstants.elevationS,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تقدم الرفع',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimary,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: AppConstants.paddingM),
              ...multipleUploadState.entries.map((entry) {
                final fileName = entry.key;
                final progress = entry.value;
                return _buildFileProgressItem(fileName, progress);
              }),
            ],
          ),
        ),
      );
    }

    if (uploadState.isUploading) {
      return Card(
        elevation: AppConstants.elevationS,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            children: [
              const Text(
                'جاري رفع الملفات...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimary,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: AppConstants.paddingM),
              LinearProgressIndicator(
                value: uploadState.progress,
                backgroundColor: AppConstants.lightGray,
                valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.primaryBlue),
              ),
              const SizedBox(height: AppConstants.paddingS),
              Text(
                '${(uploadState.progress * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppConstants.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildFileProgressItem(String fileName, FileUploadProgress progress) {
    Color statusColor;
    IconData statusIcon;
    
    if (progress.error != null) {
      statusColor = AppConstants.accentRed;
      statusIcon = Icons.error;
    } else if (progress.isCompleted) {
      statusColor = AppConstants.accentGreen;
      statusIcon = Icons.check_circle;
    } else {
      statusColor = AppConstants.primaryBlue;
      statusIcon = Icons.upload;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      padding: const EdgeInsets.all(AppConstants.paddingS),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: Row(
        children: [
          Icon(
            statusIcon,
            size: 20,
            color: statusColor,
          ),
          const SizedBox(width: AppConstants.paddingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: statusColor,
                  ),
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!progress.isCompleted && progress.error == null) ...[
                  const SizedBox(height: AppConstants.paddingXS),
                  LinearProgressIndicator(
                    value: progress.progress,
                    backgroundColor: AppConstants.lightGray,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ],
                if (progress.error != null) ...[
                  const SizedBox(height: AppConstants.paddingXS),
                  Text(
                    progress.error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppConstants.accentRed,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorDisplay(String error) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.accentRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: AppConstants.accentRed,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error,
            color: AppConstants.accentRed,
            size: 24,
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.accentRed,
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
          IconButton(
            onPressed: () {
              ref.read(uploadProvider.notifier).clearError();
            },
            icon: const Icon(
              Icons.close,
              color: AppConstants.accentRed,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    final validFiles = _selectedFiles.where((file) {
      final isValidSize = file.size <= AppConstants.maxFileSize;
      final isValidType = widget.allowedExtensions?.contains(
        AppUtils.getFileExtension(file.name)
      ) ?? AppUtils.isValidFileType(file.name);
      return isValidSize && isValidType;
    }).toList();

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: validFiles.isEmpty ? null : _uploadFiles,
        icon: const Icon(Icons.cloud_upload),
        label: Text(
          'رفع ${validFiles.length} ملف${validFiles.length > 1 ? 'ات' : ''}',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
        ),
      ),
    );
  }

  Future<void> _selectFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: widget.allowMultiple,
        type: FileType.custom,
        allowedExtensions: widget.allowedExtensions ?? AppConstants.allowedFileTypes,
      );

      if (result != null) {
        setState(() {
          if (widget.allowMultiple) {
            _selectedFiles.addAll(result.files);
          } else {
            _selectedFiles = result.files;
          }
        });
      }
    } catch (e) {
      if (widget.onUploadError != null) {
        widget.onUploadError!('فشل في اختيار الملفات: $e');
      }
    }
  }

  void _handleDroppedFiles(List<File> files) {
    final platformFiles = files.map((file) {
      return PlatformFile(
        name: AppUtils.getFileName(file.path),
        size: file.lengthSync(),
        path: file.path,
      );
    }).toList();

    setState(() {
      if (widget.allowMultiple) {
        _selectedFiles.addAll(platformFiles);
      } else {
        _selectedFiles = platformFiles;
      }
    });
  }

  Future<void> _uploadFiles() async {
    final validFiles = _selectedFiles.where((file) {
      final isValidSize = file.size <= AppConstants.maxFileSize;
      final isValidType = widget.allowedExtensions?.contains(
        AppUtils.getFileExtension(file.name)
      ) ?? AppUtils.isValidFileType(file.name);
      return isValidSize && isValidType;
    }).toList();

    if (validFiles.isEmpty) return;

    try {
      if (validFiles.length == 1) {
        // Single file upload
        final file = validFiles.first;
        final downloadUrl = await ref.read(uploadProvider.notifier).uploadPedagogicalDocument(
          teacherId: widget.teacherId,
          documentId: widget.documentId,
          file: File(file.path!),
          fileName: file.name,
        );

        if (downloadUrl != null && widget.onUploadComplete != null) {
          widget.onUploadComplete!([downloadUrl]);
        }
      } else {
        // Multiple files upload
        final files = validFiles.map((f) => File(f.path!)).toList();
        final fileNames = validFiles.map((f) => f.name).toList();
        
        final downloadUrls = await ref.read(uploadProvider.notifier).uploadMultipleFiles(
          teacherId: widget.teacherId,
          documentId: widget.documentId,
          files: files,
          fileNames: fileNames,
        );

        if (downloadUrls != null && widget.onUploadComplete != null) {
          widget.onUploadComplete!(downloadUrls);
        }
      }

      // Clear selected files on successful upload
      setState(() {
        _selectedFiles.clear();
      });
    } catch (e) {
      if (widget.onUploadError != null) {
        widget.onUploadError!('فشل في رفع الملفات: $e');
      }
    }
  }
}
