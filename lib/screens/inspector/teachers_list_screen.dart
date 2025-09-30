import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_constants.dart';
import '../../providers/data_providers.dart';
import '../../utils/app_utils.dart';

class TeachersListScreen extends ConsumerStatefulWidget {
  const TeachersListScreen({super.key});

  @override
  ConsumerState<TeachersListScreen> createState() => _TeachersListScreenState();
}

class _TeachersListScreenState extends ConsumerState<TeachersListScreen> {
  String _searchQuery = '';
  String? _selectedEstablishment;
  String? _selectedSubject;

  @override
  Widget build(BuildContext context) {
    final teachersAsync = ref.watch(inspectorTeachersProvider);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'قائمة الأساتذة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppConstants.accentGreen,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              ref.read(refreshAllDataProvider)();
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filters
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'البحث عن أستاذ...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                  ),
                  textDirection: TextDirection.rtl,
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                // Filters
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedEstablishment,
                        decoration: InputDecoration(
                          labelText: 'المؤسسة',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppConstants.radiusM),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('جميع المؤسسات')),
                          DropdownMenuItem(value: 'school1', child: Text('مدرسة النور')),
                          DropdownMenuItem(value: 'school2', child: Text('مدرسة الأمل')),
                          DropdownMenuItem(value: 'school3', child: Text('مدرسة المستقبل')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedEstablishment = value;
                          });
                        },
                      ),
                    ),
                    
                    const SizedBox(width: AppConstants.paddingM),
                    
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSubject,
                        decoration: InputDecoration(
                          labelText: 'المادة',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppConstants.radiusM),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('جميع المواد')),
                          ...AppConstants.subjects.map((subject) => 
                            DropdownMenuItem(value: subject, child: Text(subject))
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedSubject = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Teachers List
          Expanded(
            child: teachersAsync.when(
              data: (teachers) {
                final filteredTeachers = _filterTeachers(teachers);
                
                if (filteredTeachers.isEmpty) {
                  return _buildEmptyState();
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.read(refreshAllDataProvider)();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.paddingM),
                    itemCount: filteredTeachers.length,
                    itemBuilder: (context, index) {
                      final teacher = filteredTeachers[index];
                      return _buildTeacherCard(teacher);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorState(error.toString()),
            ),
          ),
        ],
      ),
    );
  }

  List<dynamic> _filterTeachers(List<dynamic> teachers) {
    return teachers.where((teacher) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!teacher.fullName.toLowerCase().contains(query) &&
            !teacher.employeeNumber.toLowerCase().contains(query)) {
          return false;
        }
      }
      
      // Establishment filter
      if (_selectedEstablishment != null && 
          teacher.establishmentId != _selectedEstablishment) {
        return false;
      }
      
      // Subject filter
      if (_selectedSubject != null && teacher.subject != _selectedSubject) {
        return false;
      }
      
      return true;
    }).toList();
  }

  Widget _buildTeacherCard(dynamic teacher) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      elevation: AppConstants.elevationM,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: InkWell(
        onTap: () {
          _showTeacherDetails(teacher);
        },
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppConstants.accentGreen,
                    child: Text(
                      teacher.fullName.isNotEmpty ? teacher.fullName[0] : 'أ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: AppConstants.paddingM),
                  
                  // Teacher Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          teacher.fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: AppConstants.paddingXS),
                        Text(
                          teacher.subject,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textSecondary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                  
                  // Status Indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingS,
                      vertical: AppConstants.paddingXS,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(teacher).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                      border: Border.all(
                        color: _getStatusColor(teacher),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _getStatusText(teacher),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusColor(teacher),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppConstants.paddingM),
              
              // Teacher Details
              Row(
                children: [
                  _buildDetailChip(
                    icon: Icons.badge,
                    label: teacher.employeeNumber,
                    color: AppConstants.primaryBlue,
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  _buildDetailChip(
                    icon: Icons.school,
                    label: teacher.establishmentName ?? 'غير محدد',
                    color: AppConstants.darkGray,
                  ),
                ],
              ),
              
              const SizedBox(height: AppConstants.paddingS),
              
              Row(
                children: [
                  _buildDetailChip(
                    icon: Icons.star,
                    label: teacher.grade,
                    color: AppConstants.accentOrange,
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  _buildDetailChip(
                    icon: Icons.category,
                    label: teacher.category,
                    color: AppConstants.accentRed,
                  ),
                ],
              ),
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.people_outline,
              size: 80,
              color: AppConstants.textLight,
            ),
            const SizedBox(height: AppConstants.paddingL),
            const Text(
              'لا توجد أساتذة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textSecondary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingS),
            const Text(
              'لم يتم العثور على أساتذة مطابقين للبحث',
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textLight,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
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
              'خطأ في تحميل البيانات',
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

  Color _getStatusColor(dynamic teacher) {
    // TODO: Implement actual status logic
    return AppConstants.accentGreen; // Active by default
  }

  String _getStatusText(dynamic teacher) {
    // TODO: Implement actual status logic
    return 'نشط'; // Active by default
  }

  void _showTeacherDetails(dynamic teacher) {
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
              
              // Teacher Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppConstants.accentGreen,
                    child: Text(
                      teacher.fullName.isNotEmpty ? teacher.fullName[0] : 'أ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          teacher.fullName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimary,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        Text(
                          teacher.subject,
                          style: const TextStyle(
                            fontSize: 16,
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
              
              // Teacher Details
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildDetailSection('المعلومات الأساسية', [
                      _buildDetailRow('رقم التوظيف', teacher.employeeNumber),
                      _buildDetailRow('الدرجة', teacher.grade),
                      _buildDetailRow('الصنف', teacher.category),
                      _buildDetailRow('المادة', teacher.subject),
                    ]),
                    
                    const SizedBox(height: AppConstants.paddingL),
                    
                    _buildDetailSection('معلومات المؤسسة', [
                      _buildDetailRow('المؤسسة', teacher.establishmentName ?? 'غير محدد'),
                      _buildDetailRow('البلدية', teacher.commune ?? 'غير محدد'),
                    ]),
                    
                    const SizedBox(height: AppConstants.paddingL),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              AppUtils.showSnackBar(context, 'عرض الوثائق - قريباً');
                            },
                            icon: const Icon(Icons.folder),
                            label: const Text('عرض الوثائق'),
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
                              AppUtils.showSnackBar(context, 'إنشاء تقرير - قريباً');
                            },
                            icon: const Icon(Icons.assignment),
                            label: const Text('إنشاء تقرير'),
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
            width: 100,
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
}
