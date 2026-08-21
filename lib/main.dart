import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quick_tv_ads/routes/app_routes.dart';
import 'package:quick_tv_ads/sign_up/sign_up_binding.dart';
import 'package:quick_tv_ads/sign_up/sign_up_view.dart';

// Import your page bindings and views
import 'login/login_binding.dart';
import 'login/login_view.dart';
import 'nopagefound/nopagefound_binding.dart';
import 'nopagefound/nopagefound_view.dart';
import 'otp/otp_binding.dart';
import 'otp/otp_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // App colors
  static const Color primaryRed = Color(0xFFDC143C);
  static const Color primaryBlack = Color(0xFF000000);
  static const Color primaryWhite = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'QuickTV',
      debugShowCheckedModeBanner: false,

      // App theme with your specified colors
      theme: ThemeData(
        primaryColor: primaryRed,
        scaffoldBackgroundColor: primaryWhite,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryRed,
          primary: primaryRed,
          secondary: primaryRed,
          surface: primaryWhite,
          background: primaryWhite,
          onPrimary: primaryWhite,
          onSecondary: primaryWhite,
          onSurface: primaryBlack,
          onBackground: primaryBlack,
        ),

        // AppBar theme
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryWhite,
          foregroundColor: primaryBlack,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: primaryBlack,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: primaryBlack),
        ),

        // Button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryRed,
            foregroundColor: primaryWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 2,
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Input decoration theme
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.grey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryRed, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          labelStyle: const TextStyle(color: primaryBlack),
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIconColor: primaryRed,
        ),

        // Checkbox theme
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith<Color>((states) {
            if (states.contains(MaterialState.selected)) {
              return primaryRed;
            }
            return Colors.transparent;
          }),
          checkColor: MaterialStateProperty.all(primaryWhite),
        ),

        // Text theme
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: primaryBlack,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          headlineMedium: TextStyle(
            color: primaryBlack,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          headlineSmall: TextStyle(
            color: primaryBlack,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          bodyLarge: TextStyle(
            color: primaryBlack,
            fontSize: 16,
          ),
          bodyMedium: TextStyle(
            color: primaryBlack,
            fontSize: 14,
          ),
        ),

        useMaterial3: true,
      ),

      // Initial route
      initialRoute: AppRoutes.splash,

      // Route configuration
      getPages: AppPages.routes,

      // Default transition
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),

      // Locale settings (can be customized)
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),

      // Error handling
      unknownRoute: GetPage(
        name: AppRoutes.notfound,
        page: () => const NotFoundWidget(),
        binding: NotFoundBinding(),
      ),
    );
  }
}
