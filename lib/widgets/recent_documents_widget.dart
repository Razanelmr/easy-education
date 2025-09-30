import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/data_providers.dart';
import '../utils/app_utils.dart';
import '../models/pedagogical_document_model.dart';

class RecentDocumentsWidget extends ConsumerWidget {
  const RecentDocumentsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(currentTeacherDocumentsProvider);

    return Card(
      elevation: AppConstants.elevationM,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الوثائق الحديثة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Navigate to all documents
                  },
                  child: const Text(
                    'عرض الكل',
                    style: TextStyle(
                      color: AppConstants.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),
            documentsAsync.when(
              data: (documents) {
                if (documents.isEmpty) {
                  return _buildEmptyState();
                }
                
                // Show only the 3 most recent documents
                final recentDocs = documents.take(3).toList();
                
                return Column(
                  children: recentDocs.map((doc) => _buildDocumentItem(doc)).toList(),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppConstants.paddingL),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stack) => _buildErrorState(error.toString()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem(PedagogicalDocumentModel document) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.lightGray.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: AppConstants.lightGray,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Document Type Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getDocumentTypeColor(document.type),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Icon(
              _getDocumentTypeIcon(document.type),
              color: Colors.white,
              size: 20,
            ),
          ),
          
          const SizedBox(width: AppConstants.paddingM),
          
          // Document Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Text(
                  AppUtils.getDocumentTypeArabic(document.type.toString().split('.').last),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppConstants.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          
          // Date and Files Count
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppUtils.formatDate(document.createdAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppConstants.textLight,
                ),
              ),
              const SizedBox(height: AppConstants.paddingXS),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingS,
                  vertical: AppConstants.paddingXS,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: Text(
                  '${document.files.length} ملف',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppConstants.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: const Column(
        children: [
          Icon(
            Icons.folder_open,
            size: 48,
            color: AppConstants.textLight,
          ),
          SizedBox(height: AppConstants.paddingM),
          Text(
            'لا توجد وثائق حتى الآن',
            style: TextStyle(
              fontSize: 16,
              color: AppConstants.textSecondary,
            ),
            textDirection: TextDirection.rtl,
          ),
          SizedBox(height: AppConstants.paddingS),
          Text(
            'ابدأ بإضافة وثائقك البيداغوجية',
            style: TextStyle(
              fontSize: 14,
              color: AppConstants.textLight,
            ),
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 48,
            color: AppConstants.accentRed,
          ),
          const SizedBox(height: AppConstants.paddingM),
          const Text(
            'خطأ في تحميل الوثائق',
            style: TextStyle(
              fontSize: 16,
              color: AppConstants.textSecondary,
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            error,
            style: const TextStyle(
              fontSize: 12,
              color: AppConstants.textLight,
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Color _getDocumentTypeColor(DocumentType type) {
    switch (type) {
      case DocumentType.cahierJournal:
        return AppConstants.accentGreen;
      case DocumentType.cahierPedagogique:
        return AppConstants.primaryBlue;
      case DocumentType.carnetSuiviAbsences:
        return AppConstants.accentOrange;
      case DocumentType.carnetNotes:
        return AppConstants.accentRed;
      case DocumentType.cahierFormation:
        return AppConstants.darkBlue;
      case DocumentType.other:
        return AppConstants.darkGray;
    }
  }

  IconData _getDocumentTypeIcon(DocumentType type) {
    switch (type) {
      case DocumentType.cahierJournal:
        return Icons.book;
      case DocumentType.cahierPedagogique:
        return Icons.school;
      case DocumentType.carnetSuiviAbsences:
        return Icons.how_to_reg;
      case DocumentType.carnetNotes:
        return Icons.grade;
      case DocumentType.cahierFormation:
        return Icons.psychology;
      case DocumentType.other:
        return Icons.description;
    }
  }
}
