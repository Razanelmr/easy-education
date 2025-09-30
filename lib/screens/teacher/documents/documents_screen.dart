import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_constants.dart';
import '../../../models/pedagogical_document_model.dart';
import '../../../providers/data_providers.dart';
import '../../../utils/app_utils.dart';
import '../../../widgets/dashboard_card.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DocumentType? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final documentsAsync = ref.watch(currentTeacherDocumentsProvider);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'الوثائق البيداغوجية',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppConstants.primaryBlue,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              ref.read(refreshAllDataProvider)();
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'الكل'),
            Tab(text: 'دفتر اليومية'),
            Tab(text: 'الدفتر البيداغوجي'),
            Tab(text: 'متابعة الغيابات'),
            Tab(text: 'دفتر النقاط'),
            Tab(text: 'دفتر التكوين'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDocumentsList(documentsAsync, null),
          _buildDocumentsList(documentsAsync, DocumentType.cahierJournal),
          _buildDocumentsList(documentsAsync, DocumentType.cahierPedagogique),
          _buildDocumentsList(documentsAsync, DocumentType.carnetSuiviAbsences),
          _buildDocumentsList(documentsAsync, DocumentType.carnetNotes),
          _buildDocumentsList(documentsAsync, DocumentType.cahierFormation),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddDocumentDialog();
        },
        backgroundColor: AppConstants.accentGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'إضافة وثيقة',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildDocumentsList(AsyncValue<List<PedagogicalDocumentModel>> documentsAsync, DocumentType? filter) {
    return documentsAsync.when(
      data: (documents) {
        final filteredDocs = filter != null 
            ? documents.where((doc) => doc.type == filter).toList()
            : documents;

        if (filteredDocs.isEmpty) {
          return _buildEmptyState(filter);
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.read(refreshAllDataProvider)();
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              final document = filteredDocs[index];
              return _buildDocumentCard(document);
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildDocumentCard(PedagogicalDocumentModel document) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      elevation: AppConstants.elevationM,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: InkWell(
        onTap: () {
          _showDocumentDetails(document);
        },
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Document Type Icon
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _getDocumentTypeColor(document.type),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                    child: Icon(
                      _getDocumentTypeIcon(document.type),
                      color: Colors.white,
                      size: 24,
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
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimary,
                          ),
                          textDirection: TextDirection.rtl,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppConstants.paddingXS),
                        Text(
                          AppUtils.getDocumentTypeArabic(document.type.toString().split('.').last),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textSecondary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                  
                  // More Options
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'view':
                          _showDocumentDetails(document);
                          break;
                        case 'edit':
                          _editDocument(document);
                          break;
                        case 'delete':
                          _deleteDocument(document);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.visibility),
                            SizedBox(width: 8),
                            Text('عرض'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('تعديل'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('حذف', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              if (document.description.isNotEmpty) ...[
                const SizedBox(height: AppConstants.paddingM),
                Text(
                  document.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              
              const SizedBox(height: AppConstants.paddingM),
              
              // Document Stats
              Row(
                children: [
                  _buildStatChip(
                    icon: Icons.attach_file,
                    label: '${document.files.length} ملف',
                    color: AppConstants.primaryBlue,
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  _buildStatChip(
                    icon: Icons.calendar_today,
                    label: AppUtils.formatDate(document.createdAt),
                    color: AppConstants.darkGray,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingS,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: AppConstants.paddingXS),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(DocumentType? filter) {
    final filterName = filter != null 
        ? AppUtils.getDocumentTypeArabic(filter.toString().split('.').last)
        : 'الوثائق';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_open,
              size: 80,
              color: AppConstants.textLight,
            ),
            const SizedBox(height: AppConstants.paddingL),
            Text(
              'لا توجد $filterName',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textSecondary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingS),
            const Text(
              'ابدأ بإضافة وثائقك البيداغوجية',
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textLight,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingL),
            ElevatedButton.icon(
              onPressed: () {
                _showAddDocumentDialog();
              },
              icon: const Icon(Icons.add),
              label: const Text('إضافة وثيقة جديدة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.accentGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: AppConstants.accentRed,
            ),
            const SizedBox(height: AppConstants.paddingL),
            const Text(
              'خطأ في تحميل الوثائق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textSecondary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              error,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textLight,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingL),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(refreshAllDataProvider)();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
            ),
          ],
        ),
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

  void _showAddDocumentDialog() {
    // TODO: Implement add document dialog
    AppUtils.showSnackBar(context, 'إضافة وثيقة جديدة - قريباً');
  }

  void _showDocumentDetails(PedagogicalDocumentModel document) {
    // TODO: Implement document details screen
    AppUtils.showSnackBar(context, 'عرض تفاصيل الوثيقة - قريباً');
  }

  void _editDocument(PedagogicalDocumentModel document) {
    // TODO: Implement edit document
    AppUtils.showSnackBar(context, 'تعديل الوثيقة - قريباً');
  }

  void _deleteDocument(PedagogicalDocumentModel document) async {
    final confirmed = await AppUtils.showConfirmDialog(
      context,
      title: 'حذف الوثيقة',
      content: 'هل أنت متأكد من حذف هذه الوثيقة؟ لا يمكن التراجع عن هذا الإجراء.',
    );

    if (confirmed == true) {
      // TODO: Implement delete document
      AppUtils.showSnackBar(context, 'حذف الوثيقة - قريباً');
    }
  }
}
