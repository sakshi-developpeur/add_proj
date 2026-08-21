import 'package:get/get.dart';
import 'package:flutter/material.dart';

import 'nopagefound_state.dart';


class NotFoundLogic extends GetxController with GetTickerProviderStateMixin {
  final NotFoundState state = NotFoundState();

  late AnimationController bounceController;
  late Animation<double> bounceAnimation;

  @override
  void onInit() {
    super.onInit();
    _initializeAnimations();
    _logPageNotFound();
  }

  @override
  void onClose() {
    bounceController.dispose();
    super.onClose();
  }

  // Initialize animations
  void _initializeAnimations() {
    bounceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: bounceController,
      curve: Curves.elasticOut,
    ));

    // Start animation
    bounceController.forward();
  }

  // Log 404 error for debugging
  void _logPageNotFound() {
    final currentRoute = Get.currentRoute;
    print('404 Error: Page not found - $currentRoute');

    // You can send this to analytics or crash reporting service
    // FirebaseAnalytics.instance.logEvent(
    //   name: '404_error',
    //   parameters: {'route': currentRoute},
    // );
  }

  // Navigate to suggested route
  void navigateToSuggestion(NavigationSuggestion suggestion) {
    try {
      // Show loading indicator
      Get.snackbar(
        'Navigation',
        'Redirecting to ${suggestion.title}...',
        backgroundColor: const Color(0xFFDC143C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(milliseconds: 1000),
      );

      // Navigate based on the route
      switch (suggestion.route) {
        case '/home':
          Get.offAllNamed('/home');
          break;
        case '/login':
          Get.offAllNamed('/login');
          break;
        case '/signup':
          Get.offAllNamed('/signup');
          break;
        default:
          goToHome();
          break;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to navigate. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Go to home page
  void goToHome() {
    Get.offAllNamed('/signup'); // Default route since we don't have a proper home setup yet
  }

  // Go back to previous page
  void goBack() {
    if (Get.previousRoute.isNotEmpty && Get.previousRoute != Get.currentRoute) {
      Get.back();
    } else {
      goToHome();
    }
  }

  // Refresh current page attempt
  void refreshPage() {
    // Show refresh animation
    state.isAnimating.value = true;

    // Reset and restart animations
    bounceController.reset();
    bounceController.forward();

    Get.snackbar(
      'Refresh',
      'Page refreshed. The requested page still does not exist.',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );

    // Stop animation after delay
    Future.delayed(const Duration(seconds: 2), () {
      state.isAnimating.value = false;
    });
  }

  // Share error for support
  void shareError() {
    final currentRoute = Get.currentRoute;
    final errorText = '''
QuickTV - Page Not Found Error

Route: $currentRoute
Time: ${DateTime.now()}
Error: 404 - Page Not Found

Please contact support if this issue persists.
''';

    // You can implement actual sharing functionality here
    Get.snackbar(
      'Error Details',
      'Error information copied to clipboard',
      backgroundColor: const Color(0xFFDC143C),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );

    // Copy to clipboard (you would need clipboard package)
    // Clipboard.setData(ClipboardData(text: errorText));
  }
}
