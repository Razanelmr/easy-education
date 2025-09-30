import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../utils/app_utils.dart';

class InspectionReportsScreen extends StatefulWidget {
  const InspectionReportsScreen({super.key});

  @override
  State<InspectionReportsScreen> createState() => _InspectionReportsScreenState();
}

class _InspectionReportsScreenState extends State<InspectionReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'تقارير التفتيش',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppConstants.accentOrange,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'جميع التقارير'),
            Tab(text: 'قيد الإنجاز'),
            Tab(text: 'مكتملة'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              _showCreateReportDialog();
            },
            icon: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildReportsList('all'),
          _buildReportsList('pending'),
          _buildReportsList('completed'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showCreateReportDialog();
        },
        backgroundColor: AppConstants.accentOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'تقرير جديد',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildReportsList(String filter) {
    // Mock data for demonstration
    final reports = _getMockReports().where((report) {
      switch (filter) {
        case 'pending':
          return report['status'] == 'pending';
        case 'completed':
          return report['status'] == 'completed';
        default:
          return true;
      }
    }).toList();

    if (reports.isEmpty) {
      return _buildEmptyState(filter);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        return _buildReportCard(report);
      },
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      elevation: AppConstants.elevationM,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: InkWell(
        onTap: () {
          _showReportDetails(report);
        },
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Report Type Icon
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _getReportTypeColor(report['type']),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                    child: Icon(
                      _getReportTypeIcon(report['type']),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  
                  const SizedBox(width: AppConstants.paddingM),
                  
                  // Report Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report['title'],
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
                          'الأستاذ: ${report['teacherName']}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textSecondary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                  
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingS,
                      vertical: AppConstants.paddingXS,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(report['status']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                      border: Border.all(
                        color: _getStatusColor(report['status']),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _getStatusText(report['status']),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusColor(report['status']),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppConstants.paddingM),
              
              // Report Details
              Row(
                children: [
                  _buildDetailChip(
                    icon: Icons.school,
                    label: report['establishment'],
                    color: AppConstants.primaryBlue,
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  _buildDetailChip(
                    icon: Icons.calendar_today,
                    label: report['date'],
                    color: AppConstants.darkGray,
                  ),
                ],
              ),
              
              if (report['notes'] != null && report['notes'].isNotEmpty) ...[
                const SizedBox(height: AppConstants.paddingM),
                Text(
                  report['notes'],
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailChip({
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

  Widget _buildEmptyState(String filter) {
    String message;
    switch (filter) {
      case 'pending':
        message = 'لا توجد تقارير قيد الإنجاز';
        break;
      case 'completed':
        message = 'لا توجد تقارير مكتملة';
        break;
      default:
        message = 'لا توجد تقارير';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.assignment_outlined,
              size: 80,
              color: AppConstants.textLight,
            ),
            const SizedBox(height: AppConstants.paddingL),
            Text(
              message,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textSecondary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingS),
            const Text(
              'ابدأ بإنشاء تقرير تفتيش جديد',
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textLight,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingL),
            ElevatedButton.icon(
              onPressed: () {
                _showCreateReportDialog();
              },
              icon: const Icon(Icons.add),
              label: const Text('إنشاء تقرير جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.accentOrange,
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

  Color _getReportTypeColor(String type) {
    switch (type) {
      case 'pedagogical':
        return AppConstants.accentGreen;
      case 'administrative':
        return AppConstants.primaryBlue;
      case 'disciplinary':
        return AppConstants.accentRed;
      default:
        return AppConstants.darkGray;
    }
  }

  IconData _getReportTypeIcon(String type) {
    switch (type) {
      case 'pedagogical':
        return Icons.school;
      case 'administrative':
        return Icons.admin_panel_settings;
      case 'disciplinary':
        return Icons.gavel;
      default:
        return Icons.assignment;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return AppConstants.accentGreen;
      case 'pending':
        return AppConstants.accentOrange;
      case 'draft':
        return AppConstants.darkGray;
      default:
        return AppConstants.textSecondary;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'completed':
        return 'مكتمل';
      case 'pending':
        return 'قيد الإنجاز';
      case 'draft':
        return 'مسودة';
      default:
        return 'غير محدد';
    }
  }

  List<Map<String, dynamic>> _getMockReports() {
    return [
      {
        'id': '1',
        'title': 'تقرير تفتيش بيداغوجي - الثلاثي الأول',
        'teacherName': 'أحمد محمد علي',
        'establishment': 'مدرسة النور الابتدائية',
        'type': 'pedagogical',
        'status': 'completed',
        'date': '15/03/2024',
        'notes': 'تقرير شامل حول الأداء البيداغوجي للأستاذ خلال الثلاثي الأول',
      },
      {
        'id': '2',
        'title': 'تقرير متابعة إدارية',
        'teacherName': 'فاطمة الزهراء',
        'establishment': 'مدرسة الأمل',
        'type': 'administrative',
        'status': 'pending',
        'date': '20/03/2024',
        'notes': 'متابعة الوثائق الإدارية والبيداغوجية',
      },
      {
        'id': '3',
        'title': 'تقرير زيارة صفية',
        'teacherName': 'محمد الأمين',
        'establishment': 'مدرسة المستقبل',
        'type': 'pedagogical',
        'status': 'draft',
        'date': '25/03/2024',
        'notes': '',
      },
    ];
  }

  void _showCreateReportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'إنشاء تقرير جديد',
          textDirection: TextDirection.rtl,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'هذه الميزة قيد التطوير وستكون متاحة قريباً',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  void _showReportDetails(Map<String, dynamic> report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusL),
        ),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppConstants.lightGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              
              const SizedBox(height: AppConstants.paddingL),
              
              // Report Header
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _getReportTypeColor(report['type']),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                    child: Icon(
                      _getReportTypeIcon(report['type']),
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report['title'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        Text(
                          'الأستاذ: ${report['teacherName']}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textSecondary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppConstants.paddingL),
              
              // Report Details
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildDetailSection('معلومات التقرير', [
                      _buildDetailRow('المؤسسة', report['establishment']),
                      _buildDetailRow('التاريخ', report['date']),
                      _buildDetailRow('الحالة', _getStatusText(report['status'])),
                      _buildDetailRow('النوع', _getReportTypeText(report['type'])),
                    ]),
                    
                    if (report['notes'] != null && report['notes'].isNotEmpty) ...[
                      const SizedBox(height: AppConstants.paddingL),
                      _buildDetailSection('ملاحظات', [
                        Text(
                          report['notes'],
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textPrimary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ]),
                    ],
                    
                    const SizedBox(height: AppConstants.paddingL),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              AppUtils.showSnackBar(context, 'تعديل التقرير - قريباً');
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('تعديل'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.primaryBlue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppConstants.paddingM),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              AppUtils.showSnackBar(context, 'تصدير التقرير - قريباً');
                            },
                            icon: const Icon(Icons.download),
                            label: const Text('تصدير'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.accentGreen,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppConstants.textPrimary,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: AppConstants.paddingM),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingXS),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppConstants.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppConstants.textPrimary,
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  String _getReportTypeText(String type) {
    switch (type) {
      case 'pedagogical':
        return 'بيداغوجي';
      case 'administrative':
        return 'إداري';
      case 'disciplinary':
        return 'تأديبي';
      default:
        return 'عام';
    }
  }
}
