import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'constants/app_constants.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization error: $e');
  }
  
  runApp(
    const ProviderScope(
      child: EasyEducationApp(),
    ),
  );
}

class EasyEducationApp extends StatelessWidget {
  const EasyEducationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      
      // Localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'SA'), // Arabic
        Locale('fr', 'FR'), // French
        Locale('en', 'US'), // English
      ],
      locale: const Locale('ar', 'SA'),
      
      // Theme
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: AppConstants.primaryBlue,
        scaffoldBackgroundColor: AppConstants.backgroundColor,
        fontFamily: 'Cairo', // Arabic font
        
        // AppBar Theme
        appBarTheme: const AppBarTheme(
          backgroundColor: AppConstants.primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        
        // Card Theme
        cardTheme: CardTheme(
          elevation: AppConstants.elevationM,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
          ),
          color: Colors.white,
        ),
        
        // Button Themes
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.primaryBlue,
            foregroundColor: Colors.white,
            elevation: AppConstants.elevationM,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingL,
              vertical: AppConstants.paddingM,
            ),
          ),
        ),
        
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppConstants.primaryBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
          ),
        ),
        
        // Input Decoration Theme
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            borderSide: const BorderSide(color: AppConstants.lightGray),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            borderSide: const BorderSide(color: AppConstants.lightGray),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            borderSide: const BorderSide(color: AppConstants.primaryBlue, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            borderSide: const BorderSide(color: AppConstants.accentRed),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            borderSide: const BorderSide(color: AppConstants.accentRed, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingM,
            vertical: AppConstants.paddingM,
          ),
        ),
        
        // Text Themes
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          displayMedium: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          displaySmall: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          headlineLarge: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          headlineMedium: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          headlineSmall: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          titleLarge: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            color: AppConstants.textPrimary,
          ),
          bodyMedium: TextStyle(
            color: AppConstants.textPrimary,
          ),
          bodySmall: TextStyle(
            color: AppConstants.textSecondary,
          ),
          labelLarge: TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          labelMedium: TextStyle(
            color: AppConstants.textSecondary,
            fontWeight: FontWeight.w500,
          ),
          labelSmall: TextStyle(
            color: AppConstants.textLight,
            fontWeight: FontWeight.w500,
          ),
        ),
        
        // Icon Theme
        iconTheme: const IconThemeData(
          color: AppConstants.textPrimary,
        ),
        
        // Progress Indicator Theme
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppConstants.primaryBlue,
        ),
        
        // Floating Action Button Theme
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppConstants.accentGreen,
          foregroundColor: Colors.white,
          elevation: AppConstants.elevationM,
        ),
        
        // Tab Bar Theme
        tabBarTheme: const TabBarTheme(
          labelColor: AppConstants.primaryBlue,
          unselectedLabelColor: AppConstants.textSecondary,
          indicatorColor: AppConstants.primaryBlue,
          indicatorSize: TabBarIndicatorSize.label,
        ),
        
        // Divider Theme
        dividerTheme: const DividerThemeData(
          color: AppConstants.lightGray,
          thickness: 1,
        ),
        
        // Checkbox Theme
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppConstants.primaryBlue;
            }
            return Colors.transparent;
          }),
          checkColor: WidgetStateProperty.all(Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusXS),
          ),
        ),
        
        // Radio Theme
        radioTheme: RadioThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppConstants.primaryBlue;
            }
            return AppConstants.textSecondary;
          }),
        ),
        
        // Switch Theme
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppConstants.primaryBlue;
            }
            return AppConstants.textSecondary;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppConstants.primaryBlue.withOpacity(0.3);
            }
            return AppConstants.lightGray;
          }),
        ),
      ),
      
      // Home
      home: const SplashScreen(),
    );
  }
}
