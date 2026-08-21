import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashState {
  // Animation controllers and values
  RxDouble logoScale = 0.0.obs;
  RxDouble logoOpacity = 0.0.obs;
  RxDouble titleOpacity = 0.0.obs;
  RxDouble progressValue = 0.0.obs;
  RxBool showProgress = false.obs;

  // App initialization states
  RxBool isInitializing = true.obs;
  RxString currentStep = 'Initializing...'.obs;
  RxString errorMessage = ''.obs;
  RxBool hasError = false.obs;

  // User authentication state
  RxBool isUserLoggedIn = false.obs;
  RxString userToken = ''.obs;
  RxString userName = ''.obs;

  // App version and build info
  RxString appVersion = '1.0.0'.obs;
  RxString buildNumber = '1'.obs;

  // Initialization steps
  RxList<InitializationStep> initSteps = <InitializationStep>[].obs;
  RxInt currentStepIndex = 0.obs;

  // Theme and preferences
  RxBool isDarkMode = false.obs;
  RxString selectedLanguage = 'en'.obs;

  SplashState() {
    ///Initialize variables
    _initializeSteps();
  }

  void _initializeSteps() {
    initSteps.addAll([
      InitializationStep(
        title: 'Loading application...',
        description: 'Setting up the environment',
        duration: 800,
      ),
      InitializationStep(
        title: 'Checking connectivity...',
        description: 'Verifying network connection',
        duration: 600,
      ),
      InitializationStep(
        title: 'Loading user preferences...',
        description: 'Retrieving saved settings',
        duration: 500,
      ),
      InitializationStep(
        title: 'Checking authentication...',
        description: 'Validating user session',
        duration: 700,
      ),
      InitializationStep(
        title: 'Finalizing setup...',
        description: 'Preparing the interface',
        duration: 400,
      ),
    ]);
  }
}

// Data model for initialization steps
class InitializationStep {
  final String title;
  final String description;
  final int duration; // in milliseconds
  bool isCompleted;
  bool hasError;
  String? errorMessage;

  InitializationStep({
    required this.title,
    required this.description,
    required this.duration,
    this.isCompleted = false,
    this.hasError = false,
    this.errorMessage,
  });
}
