import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_utils.dart';
import '../teacher/teacher_dashboard_screen.dart';
import '../inspector/inspector_dashboard_screen.dart';
import '../director/director_dashboard_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final UserRole selectedRole;

  const LoginScreen({
    super.key,
    required this.selectedRole,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _employeeNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _rememberMe = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: AppConstants.animationSlow,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _employeeNumberController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String get _roleTitle {
    switch (widget.selectedRole) {
      case UserRole.teacher:
        return 'فضاء الأستاذ';
      case UserRole.inspector:
        return 'فضاء المفتش';
      case UserRole.director:
        return 'فضاء المدير';
    }
  }

  Color get _roleColor {
    switch (widget.selectedRole) {
      case UserRole.teacher:
        return AppConstants.accentGreen;
      case UserRole.inspector:
        return AppConstants.primaryBlue;
      case UserRole.director:
        return AppConstants.accentRed;
    }
  }

  IconData get _roleIcon {
    switch (widget.selectedRole) {
      case UserRole.teacher:
        return Icons.person;
      case UserRole.inspector:
        return Icons.supervisor_account;
      case UserRole.director:
        return Icons.admin_panel_settings;
    }
  }

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final employeeNumber = _employeeNumberController.text.trim();
    final password = _passwordController.text;

    await ref.read(authProvider.notifier).signIn(employeeNumber, password);
  }

  void _navigateToDashboard(UserRole role) {
    Widget dashboard;
    switch (role) {
      case UserRole.teacher:
        dashboard = const TeacherDashboardScreen();
        break;
      case UserRole.inspector:
        dashboard = const InspectorDashboardScreen();
        break;
      case UserRole.director:
        dashboard = const DirectorDashboardScreen();
        break;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => dashboard),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.error != null) {
        AppUtils.showErrorSnackBar(context, next.error!);
        ref.read(authProvider.notifier).clearError();
      } else if (next.user != null) {
        AppUtils.showSuccessSnackBar(context, AppConstants.successMessages['loginSuccess']!);
        _navigateToDashboard(next.user!.role);
      }
    });

    final authState = ref.watch(authProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppConstants.primaryGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            child: Column(
              children: [
                // Header
                AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          children: [
                            // Back Button
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(
                                    Icons.arrow_back_ios,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: AppConstants.paddingL),
                            
                            // Role Icon and Title
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: _roleColor,
                                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _roleIcon,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                            
                            const SizedBox(height: AppConstants.paddingM),
                            
                            Text(
                              _roleTitle,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            
                            const SizedBox(height: AppConstants.paddingS),
                            
                            const Text(
                              'يرجى تسجيل الدخول للمتابعة',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: AppConstants.paddingXL),
                
                // Login Form
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Card(
                          elevation: AppConstants.elevationL,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppConstants.radiusL),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppConstants.paddingL),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  // Employee Number Field
                                  TextFormField(
                                    controller: _employeeNumberController,
                                    textDirection: TextDirection.ltr,
                                    keyboardType: TextInputType.number,
                                    validator: AppUtils.validateEmployeeNumber,
                                    decoration: InputDecoration(
                                      labelText: 'الرقم الوظيفي',
                                      hintText: '123456',
                                      prefixIcon: const Icon(Icons.badge),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppConstants.radiusM),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppConstants.radiusM),
                                        borderSide: BorderSide(color: _roleColor, width: 2),
                                      ),
                                    ),
                                  ),
                                  
                                  const SizedBox(height: AppConstants.paddingM),
                                  
                                  // Password Field
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    validator: AppUtils.validatePassword,
                                    decoration: InputDecoration(
                                      labelText: 'كلمة السر',
                                      prefixIcon: const Icon(Icons.lock),
                                      suffixIcon: IconButton(
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword = !_obscurePassword;
                                          });
                                        },
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility
                                              : Icons.visibility_off,
                                        ),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppConstants.radiusM),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppConstants.radiusM),
                                        borderSide: BorderSide(color: _roleColor, width: 2),
                                      ),
                                    ),
                                  ),
                                  
                                  const SizedBox(height: AppConstants.paddingM),
                                  
                                  // Remember Me Checkbox
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: (value) {
                                          setState(() {
                                            _rememberMe = value ?? false;
                                          });
                                        },
                                        activeColor: _roleColor,
                                      ),
                                      const Text(
                                        'تذكرني',
                                        style: TextStyle(
                                          color: AppConstants.textSecondary,
                                        ),
                                      ),
                                      const Spacer(),
                                      TextButton(
                                        onPressed: () {
                                          // TODO: Implement forgot password
                                        },
                                        child: Text(
                                          'هل نسيت كلمة المرور؟',
                                          style: TextStyle(color: _roleColor),
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  const SizedBox(height: AppConstants.paddingL),
                                  
                                  // Login Button
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: authState.isLoading ? null : _handleLogin,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _roleColor,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(AppConstants.radiusM),
                                        ),
                                        elevation: AppConstants.elevationM,
                                      ),
                                      child: authState.isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                              ),
                                            )
                                          : const Text(
                                              'تسجيل الدخول',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
