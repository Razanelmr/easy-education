import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';

class EstablishmentReportsScreen extends StatelessWidget {
  const EstablishmentReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'تقارير المؤسسة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppConstants.accentOrange,
        elevation: 0,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.assignment,
                size: 80,
                color: AppConstants.accentOrange,
              ),
              SizedBox(height: AppConstants.paddingL),
              Text(
                'تقارير وإحصائيات المؤسسة',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimary,
                ),
                textDirection: TextDirection.rtl,
              ),
              SizedBox(height: AppConstants.paddingM),
              Text(
                'هذه الميزة قيد التطوير وستكون متاحة قريباً',
                style: TextStyle(
                  fontSize: 16,
                  color: AppConstants.textSecondary,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
