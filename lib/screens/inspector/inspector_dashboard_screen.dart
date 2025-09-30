import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/dashboard_card.dart';
import '../shared/profile_screen.dart';
import '../shared/settings_screen.dart';
import 'teachers_list_screen.dart';
import 'inspection_reports_screen.dart';

class InspectorDashboardScreen extends ConsumerStatefulWidget {
  const InspectorDashboardScreen({super.key});

  @override
  ConsumerState<InspectorDashboardScreen> createState() => _InspectorDashboardScreenState();
}

class _InspectorDashboardScreenState extends ConsumerState<InspectorDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: AppConstants.animationNormal,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleLogout() async {
    final confirmed = await AppUtils.showConfirmDialog(
      context,
      title: 'تسجيل الخروج',
      content: 'هل أنت متأكد من تسجيل الخروج؟',
    );

    if (confirmed == true) {
      await ref.read(authProvider.notifier).signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final inspectorTeachers = ref.watch(inspectorTeachersProvider);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'لوحة تحكم المفتش',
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
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
            icon: const Icon(Icons.person, color: Colors.white),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                  break;
                case 'settings':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                  break;
                case 'logout':
                  _handleLogout();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 8),
                    Text('الملف الشخصي'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('الإعدادات'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: RefreshIndicator(
              onRefresh: () async {
                ref.read(refreshAllDataProvider)();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppConstants.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Header
                    _buildWelcomeHeader(authState.user?.fullName ?? ''),
                    
                    const SizedBox(height: AppConstants.paddingL),
                    
                    // Inspector Stats
                    _buildInspectorStats(inspectorTeachers),
                    
                    const SizedBox(height: AppConstants.paddingL),
                    
                    // Quick Actions
                    _buildQuickActions(),
                    
                    const SizedBox(height: AppConstants.paddingL),
                    
                    // Recent Activities
                    _buildRecentActivities(),
                    
                    const SizedBox(height: AppConstants.paddingL),
                    
                    // Inspector Info
                    _buildInspectorInfo(authState.user),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeHeader(String userName) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      decoration: BoxDecoration(
        gradient: AppConstants.primaryGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryBlue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.supervisor_account,
              size: 35,
              color: AppConstants.primaryBlue,
            ),
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مرحباً أيها المفتش',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                Text(
                  userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                Text(
                  AppUtils.formatDateArabic(DateTime.now()),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectorStats(AsyncValue<List<dynamic>> teachersAsync) {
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
            const Text(
              'إحصائيات المنطقة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingM),
            teachersAsync.when(
              data: (teachers) => Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      title: 'الأساتذة',
                      value: teachers.length.toString(),
                      icon: Icons.people,
                      color: AppConstants.accentGreen,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      title: 'المؤسسات',
                      value: _getUniqueEstablishments(teachers).toString(),
                      icon: Icons.school,
                      color: AppConstants.primaryBlue,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      title: 'التقارير',
                      value: '0', // TODO: Get actual reports count
                      icon: Icons.assignment,
                      color: AppConstants.accentOrange,
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('خطأ في تحميل البيانات'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingXS),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppConstants.textSecondary,
            ),
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الإجراءات السريعة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppConstants.textPrimary,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: AppConstants.paddingM),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: AppConstants.paddingM,
          mainAxisSpacing: AppConstants.paddingM,
          childAspectRatio: 1.2,
          children: [
            DashboardCard(
              title: 'قائمة الأساتذة',
              subtitle: 'عرض ومراقبة الأساتذة',
              icon: Icons.people,
              color: AppConstants.accentGreen,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TeachersListScreen()),
                );
              },
            ),
            DashboardCard(
              title: 'تقارير التفتيش',
              subtitle: 'إنشاء وإدارة التقارير',
              icon: Icons.assignment,
              color: AppConstants.accentOrange,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const InspectionReportsScreen()),
                );
              },
            ),
            DashboardCard(
              title: 'الإحصائيات',
              subtitle: 'تحليل الأداء',
              icon: Icons.analytics,
              color: AppConstants.primaryBlue,
              onTap: () {
                AppUtils.showSnackBar(context, 'الإحصائيات - قريباً');
              },
            ),
            DashboardCard(
              title: 'الجدولة',
              subtitle: 'جدولة الزيارات',
              icon: Icons.schedule,
              color: AppConstants.accentRed,
              onTap: () {
                AppUtils.showSnackBar(context, 'الجدولة - قريباً');
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentActivities() {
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
                  'الأنشطة الحديثة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                TextButton(
                  onPressed: () {
                    AppUtils.showSnackBar(context, 'عرض جميع الأنشطة - قريباً');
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
            _buildActivityItem(
              title: 'تم إنشاء تقرير تفتيش جديد',
              subtitle: 'للأستاذ أحمد محمد - مدرسة النور',
              time: 'منذ ساعتين',
              icon: Icons.assignment_turned_in,
              color: AppConstants.accentGreen,
            ),
            _buildActivityItem(
              title: 'زيارة مجدولة',
              subtitle: 'مدرسة الأمل - غداً الساعة 10:00',
              time: 'منذ 4 ساعات',
              icon: Icons.schedule,
              color: AppConstants.accentOrange,
            ),
            _buildActivityItem(
              title: 'تحديث بيانات أستاذ',
              subtitle: 'فاطمة علي - تحديث المعلومات الشخصية',
              time: 'أمس',
              icon: Icons.person,
              color: AppConstants.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.lightGray.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppConstants.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 11,
              color: AppConstants.textLight,
            ),
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Widget _buildInspectorInfo(user) {
    if (user == null) return const SizedBox.shrink();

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
            const Text(
              'معلومات المفتش',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingM),
            _buildInfoRow('الاسم الكامل', user.fullName),
            _buildInfoRow('رقم التوظيف', user.employeeNumber),
            if (user.communes != null && user.communes!.isNotEmpty)
              _buildInfoRow('البلديات المكلف بها', user.communes!.join(', ')),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingXS),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppConstants.textSecondary,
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

  int _getUniqueEstablishments(List<dynamic> teachers) {
    final establishments = <String>{};
    for (final teacher in teachers) {
      if (teacher.establishmentId != null) {
        establishments.add(teacher.establishmentId!);
      }
    }
    return establishments.length;
  }
}
