import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/data_providers.dart';

class QuickStatsWidget extends ConsumerWidget {
  const QuickStatsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(currentTeacherDocumentsProvider);
    final attendanceAsync = ref.watch(currentTeacherAttendanceProvider);
    final gradesAsync = ref.watch(currentTeacherGradesProvider);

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
              'إحصائيات سريعة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    title: 'الوثائق',
                    value: documentsAsync.when(
                      data: (docs) => docs.length.toString(),
                      loading: () => '...',
                      error: (_, __) => '0',
                    ),
                    icon: Icons.folder,
                    color: AppConstants.accentGreen,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    title: 'الحضور',
                    value: attendanceAsync.when(
                      data: (attendance) => attendance.length.toString(),
                      loading: () => '...',
                      error: (_, __) => '0',
                    ),
                    icon: Icons.how_to_reg,
                    color: AppConstants.accentOrange,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    title: 'النقاط',
                    value: gradesAsync.when(
                      data: (grades) => grades.length.toString(),
                      loading: () => '...',
                      error: (_, __) => '0',
                    ),
                    icon: Icons.grade,
                    color: AppConstants.primaryBlue,
                  ),
                ),
              ],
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
}
