import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/offline_provider.dart';
import '../utils/app_utils.dart';

class SyncStatusWidget extends ConsumerWidget {
  final bool showDetails;
  final VoidCallback? onTap;

  const SyncStatusWidget({
    super.key,
    this.showDetails = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityState = ref.watch(connectivityProvider);
    final syncState = ref.watch(syncProvider);

    return GestureDetector(
      onTap: onTap ?? () => _showSyncDetails(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
        decoration: BoxDecoration(
          color: _getStatusColor(connectivityState.isConnected, syncState).withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(
            color: _getStatusColor(connectivityState.isConnected, syncState),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status Icon
            _buildStatusIcon(connectivityState.isConnected, syncState),
            
            if (showDetails) ...[
              const SizedBox(width: AppConstants.paddingS),
              
              // Status Text
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _getStatusText(connectivityState.isConnected, syncState),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _getStatusColor(connectivityState.isConnected, syncState),
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    
                    if (syncState.pendingOperations > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${syncState.pendingOperations} عملية في الانتظار',
                        style: TextStyle(
                          fontSize: 10,
                          color: _getStatusColor(connectivityState.isConnected, syncState).withOpacity(0.7),
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(bool isConnected, SyncState syncState) {
    if (syncState.isSyncing) {
      return SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            _getStatusColor(isConnected, syncState),
          ),
        ),
      );
    }

    IconData icon;
    if (!isConnected) {
      icon = Icons.cloud_off;
    } else if (syncState.pendingOperations > 0) {
      icon = Icons.cloud_sync;
    } else {
      icon = Icons.cloud_done;
    }

    return Icon(
      icon,
      size: 16,
      color: _getStatusColor(isConnected, syncState),
    );
  }

  Color _getStatusColor(bool isConnected, SyncState syncState) {
    if (syncState.error != null) {
      return AppConstants.accentRed;
    }
    
    if (!isConnected) {
      return AppConstants.accentOrange;
    }
    
    if (syncState.pendingOperations > 0) {
      return AppConstants.primaryBlue;
    }
    
    return AppConstants.accentGreen;
  }

  String _getStatusText(bool isConnected, SyncState syncState) {
    if (syncState.isSyncing) {
      return 'جاري المزامنة...';
    }
    
    if (syncState.error != null) {
      return 'خطأ في المزامنة';
    }
    
    if (!isConnected) {
      return 'غير متصل';
    }
    
    if (syncState.pendingOperations > 0) {
      return 'في انتظار المزامنة';
    }
    
    return 'متزامن';
  }

  void _showSyncDetails(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusL),
        ),
      ),
      builder: (context) => SyncDetailsBottomSheet(),
    );
  }
}

class SyncDetailsBottomSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityState = ref.watch(connectivityProvider);
    final syncState = ref.watch(syncProvider);

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          
          // Title
          const Text(
            'حالة المزامنة',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimary,
            ),
            textDirection: TextDirection.rtl,
          ),
          
          const SizedBox(height: AppConstants.paddingL),
          
          // Connection Status
          _buildStatusRow(
            title: 'حالة الاتصال',
            value: connectivityState.isConnected ? 'متصل' : 'غير متصل',
            icon: connectivityState.isConnected ? Icons.wifi : Icons.wifi_off,
            color: connectivityState.isConnected ? AppConstants.accentGreen : AppConstants.accentRed,
          ),
          
          const SizedBox(height: AppConstants.paddingM),
          
          // Connection Type
          if (connectivityState.isConnected) ...[
            _buildStatusRow(
              title: 'نوع الاتصال',
              value: _getConnectionTypeText(connectivityState.connectionType),
              icon: _getConnectionTypeIcon(connectivityState.connectionType),
              color: AppConstants.primaryBlue,
            ),
            
            const SizedBox(height: AppConstants.paddingM),
          ],
          
          // Pending Operations
          _buildStatusRow(
            title: 'العمليات المعلقة',
            value: '${syncState.pendingOperations}',
            icon: Icons.pending_actions,
            color: syncState.pendingOperations > 0 ? AppConstants.accentOrange : AppConstants.accentGreen,
          ),
          
          const SizedBox(height: AppConstants.paddingM),
          
          // Last Sync Time
          if (syncState.lastSyncTime != null) ...[
            _buildStatusRow(
              title: 'آخر مزامنة',
              value: AppUtils.formatDateTimeArabic(syncState.lastSyncTime!),
              icon: Icons.access_time,
              color: AppConstants.textSecondary,
            ),
            
            const SizedBox(height: AppConstants.paddingM),
          ],
          
          // Error Display
          if (syncState.error != null) ...[
            Container(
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
                    size: 20,
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  Expanded(
                    child: Text(
                      syncState.error!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppConstants.accentRed,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppConstants.paddingM),
          ],
          
          // Sync Progress
          if (syncState.isSyncing) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تقدم المزامنة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppConstants.textPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: AppConstants.paddingS),
                LinearProgressIndicator(
                  value: syncState.progress,
                  backgroundColor: AppConstants.lightGray,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.primaryBlue),
                ),
                const SizedBox(height: AppConstants.paddingS),
                Text(
                  '${(syncState.progress * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondary,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.paddingM),
          ],
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: connectivityState.isConnected && !syncState.isSyncing
                      ? () {
                          ref.read(syncProvider.notifier).syncNow();
                        }
                      : null,
                  icon: const Icon(Icons.sync),
                  label: const Text('مزامنة الآن'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              
              const SizedBox(width: AppConstants.paddingM),
              
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(connectivityProvider.notifier).checkConnectivity();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('تحديث الحالة'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppConstants.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppConstants.paddingM),
        ],
      ),
    );
  }

  Widget _buildStatusRow({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: color,
        ),
        const SizedBox(width: AppConstants.paddingS),
        Text(
          '$title: ',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppConstants.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textDirection: TextDirection.rtl,
          ),
        ),
      ],
    );
  }

  String _getConnectionTypeText(connectivityResult) {
    switch (connectivityResult.toString()) {
      case 'ConnectivityResult.wifi':
        return 'واي فاي';
      case 'ConnectivityResult.mobile':
        return 'بيانات الجوال';
      case 'ConnectivityResult.ethernet':
        return 'إيثرنت';
      default:
        return 'غير معروف';
    }
  }

  IconData _getConnectionTypeIcon(connectivityResult) {
    switch (connectivityResult.toString()) {
      case 'ConnectivityResult.wifi':
        return Icons.wifi;
      case 'ConnectivityResult.mobile':
        return Icons.signal_cellular_4_bar;
      case 'ConnectivityResult.ethernet':
        return Icons.ethernet;
      default:
        return Icons.device_unknown;
    }
  }
}

// Compact Sync Status Widget for App Bar
class CompactSyncStatusWidget extends ConsumerWidget {
  const CompactSyncStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityState = ref.watch(connectivityProvider);
    final syncState = ref.watch(syncProvider);

    if (syncState.isSyncing) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    IconData icon;
    Color color = Colors.white;

    if (!connectivityState.isConnected) {
      icon = Icons.cloud_off;
      color = AppConstants.accentOrange;
    } else if (syncState.pendingOperations > 0) {
      icon = Icons.cloud_sync;
      color = AppConstants.primaryBlue;
    } else {
      icon = Icons.cloud_done;
      color = AppConstants.accentGreen;
    }

    return Stack(
      children: [
        Icon(
          icon,
          size: 24,
          color: Colors.white,
        ),
        if (syncState.pendingOperations > 0)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppConstants.accentRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

// Sync Banner Widget
class SyncBannerWidget extends ConsumerWidget {
  const SyncBannerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityState = ref.watch(connectivityProvider);
    final syncState = ref.watch(syncProvider);

    // Only show banner when there are issues or pending operations
    if (connectivityState.isConnected && syncState.pendingOperations == 0 && syncState.error == null) {
      return const SizedBox.shrink();
    }

    Color backgroundColor;
    IconData icon;
    String message;

    if (syncState.error != null) {
      backgroundColor = AppConstants.accentRed;
      icon = Icons.error;
      message = 'خطأ في المزامنة - اضغط للمحاولة مرة أخرى';
    } else if (!connectivityState.isConnected) {
      backgroundColor = AppConstants.accentOrange;
      icon = Icons.cloud_off;
      message = 'غير متصل بالإنترنت - سيتم حفظ البيانات محلياً';
    } else if (syncState.pendingOperations > 0) {
      backgroundColor = AppConstants.primaryBlue;
      icon = Icons.cloud_sync;
      message = '${syncState.pendingOperations} عملية في انتظار المزامنة';
    } else {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        if (syncState.error != null || syncState.pendingOperations > 0) {
          ref.read(syncProvider.notifier).syncNow();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
        color: backgroundColor,
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: AppConstants.paddingS),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
            if (syncState.error != null || syncState.pendingOperations > 0)
              const Icon(
                Icons.touch_app,
                size: 16,
                color: Colors.white70,
              ),
          ],
        ),
      ),
    );
  }
}
