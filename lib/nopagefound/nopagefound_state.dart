import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotFoundState {
  // Animation controllers would be initialized here if needed
  RxDouble animationValue = 0.0.obs;
  RxBool isAnimating = false.obs;

  // Error details
  RxString errorTitle = '404'.obs;
  RxString errorSubtitle = 'Page Not Found'.obs;
  RxString errorDescription = 'The page you are looking for does not exist.'.obs;

  // Navigation suggestions
  RxList<NavigationSuggestion> suggestions = <NavigationSuggestion>[].obs;

  NotFoundState() {
    ///Initialize variables
    _initializeSuggestions();
    _startAnimation();
  }

  void _initializeSuggestions() {
    suggestions.addAll([
      NavigationSuggestion(
        title: 'Go to Home',
        subtitle: 'Return to the main dashboard',
        icon: Icons.home,
        route: '/home',
      ),
      NavigationSuggestion(
        title: 'Sign In',
        subtitle: 'Access your account',
        icon: Icons.login,
        route: '/login',
      ),
      NavigationSuggestion(
        title: 'Create Account',
        subtitle: 'Join QuickTV community',
        icon: Icons.person_add,
        route: '/signup',
      ),
    ]);
  }

  void _startAnimation() {
    isAnimating.value = true;
    animationValue.value = 1.0;
  }
}

// Data model
class NavigationSuggestion {
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;

  NavigationSuggestion({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });
}
