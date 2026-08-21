import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:quick_tv_ads/splashscreen/splashscreen_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:convert';
import 'dart:async';


class SplashLogic extends GetxController with GetTickerProviderStateMixin {
  final SplashState state = SplashState();

  // Animation controllers
  late AnimationController logoScaleController;
  late AnimationController logoOpacityController;
  late AnimationController titleFadeController;
  late AnimationController progressController;

  // Animations
  late Animation<double> logoScaleAnimation;
  late Animation<double> logoOpacityAnimation;
  late Animation<double> titleFadeAnimation;
  late Animation<double> progressAnimation;

  // Timers
  Timer? _initializationTimer;
  Timer? _stepTimer;

  @override
  void onInit() {
    super.onInit();
    _initializeAnimations();
    _startSplashSequence();
  }

  @override
  void onClose() {
    logoScaleController.dispose();
    logoOpacityController.dispose();
    titleFadeController.dispose();
    progressController.dispose();
    _initializationTimer?.cancel();
    _stepTimer?.cancel();
    super.onClose();
  }

  // Initialize all animations
  void _initializeAnimations() {
    // Logo scale animation
    logoScaleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    logoScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: logoScaleController,
      curve: Curves.elasticOut,
    ));

    // Logo opacity animation
    logoOpacityController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    logoOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: logoOpacityController,
      curve: Curves.easeIn,
    ));

    // Title fade animation
    titleFadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    titleFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: titleFadeController,
      curve: Curves.easeInOut,
    ));

    // Progress animation
    progressController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: progressController,
      curve: Curves.easeInOut,
    ));

    // Listen to animation changes
    logoScaleAnimation.addListener(() {
      state.logoScale.value = logoScaleAnimation.value;
    });

    logoOpacityAnimation.addListener(() {
      state.logoOpacity.value = logoOpacityAnimation.value;
    });

    titleFadeAnimation.addListener(() {
      state.titleOpacity.value = titleFadeAnimation.value;
    });

    progressAnimation.addListener(() {
      state.progressValue.value = progressAnimation.value;
    });
  }

  // Start the complete splash sequence
  void _startSplashSequence() async {
    try {
      // Load app info first
      await _loadAppInfo();

      // Start logo animations
      logoOpacityController.forward();
      await Future.delayed(const Duration(milliseconds: 300));
      logoScaleController.forward();

      // Start title animation after logo
      await Future.delayed(const Duration(milliseconds: 600));
      titleFadeController.forward();

      // Show progress and start initialization
      await Future.delayed(const Duration(milliseconds: 800));
      state.showProgress.value = true;
      progressController.forward();

      // Start step-by-step initialization
      await _performInitialization();

      // Navigate to appropriate screen
      await _navigateToNextScreen();

    } catch (e) {
      _handleInitializationError(e.toString());
    }
  }

  // Load app information
  Future<void> _loadAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      state.appVersion.value = packageInfo.version;
      state.buildNumber.value = packageInfo.buildNumber;
    } catch (e) {
      print('Error loading app info: $e');
      // Set default values if package info fails
      state.appVersion.value = '1.0.0';
      state.buildNumber.value = '1';
    }
  }

  // Perform step-by-step initialization
  Future<void> _performInitialization() async {
    for (int i = 0; i < state.initSteps.length; i++) {
      state.currentStepIndex.value = i;
      final step = state.initSteps[i];
      state.currentStep.value = step.title;

      try {
        switch (i) {
          case 0:
            await _initializeApp();
            break;
          case 1:
            await _checkConnectivity();
            break;
          case 2:
            await _loadUserPreferences();
            break;
          case 3:
            await _checkAuthentication();
            break;
          case 4:
            await _finalizeSetup();
            break;
        }

        // Mark step as completed
        step.isCompleted = true;
        state.initSteps.refresh();

        // Wait for the step duration
        await Future.delayed(Duration(milliseconds: step.duration));

      } catch (e) {
        step.hasError = true;
        step.errorMessage = e.toString();
        state.initSteps.refresh();

        // For non-critical errors, continue initialization
        if (!_isCriticalStep(i)) {
          await Future.delayed(Duration(milliseconds: step.duration ~/ 2));
          continue;
        } else {
          throw e; // Re-throw critical errors
        }
      }
    }
  }

  // Initialize basic app components
  Future<void> _initializeApp() async {
    // Simulate app initialization
    await Future.delayed(const Duration(milliseconds: 300));

    // Initialize any required services here
    // Example: Firebase, Analytics, Crash reporting, etc.

    print('App initialization completed');
  }

  // Check network connectivity
  Future<void> _checkConnectivity() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();

      if (connectivityResult == ConnectivityResult.none) {
        print('No internet connection detected');
        // Don't throw error for offline mode, just log it
      } else {
        print('Internet connection: ${connectivityResult.toString()}');
      }
    } catch (e) {
      print('Connectivity check failed: $e');
      // Non-critical error, don't stop initialization
    }
  }

  // Load user preferences and settings
  Future<void> _loadUserPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load theme preference
      state.isDarkMode.value = prefs.getBool('is_dark_mode') ?? false;

      // Load language preference
      state.selectedLanguage.value = prefs.getString('selected_language') ?? 'en';

      print('User preferences loaded');
    } catch (e) {
      print('Failed to load user preferences: $e');
      // Use default preferences
    }
  }

  // Check user authentication status
  Future<void> _checkAuthentication() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      final userDataJson = prefs.getString('user_data');

      if (isLoggedIn && userDataJson != null) {
        final userData = jsonDecode(userDataJson) as Map<String, dynamic>;
        state.isUserLoggedIn.value = true;
        state.userToken.value = userData['token'] ?? '';
        state.userName.value = userData['name'] ?? '';

        // Validate token if needed
        if (state.userToken.value.isNotEmpty) {
          // TODO: Add token validation logic here
          print('User is logged in: ${state.userName.value}');
        }
      } else {
        state.isUserLoggedIn.value = false;
        print('No active user session found');
      }
    } catch (e) {
      print('Authentication check failed: $e');
      state.isUserLoggedIn.value = false;
    }
  }

  // Finalize app setup
  Future<void> _finalizeSetup() async {
    // Any final setup steps
    await Future.delayed(const Duration(milliseconds: 200));

    // Prepare navigation
    print('App setup finalized');
  }

  // Navigate to the appropriate next screen
  Future<void> _navigateToNextScreen() async {
    // Wait for animations to complete
    await Future.delayed(const Duration(milliseconds: 500));

    // Determine navigation destination
    if (state.hasError.value) {
      _showErrorDialog();
      return;
    }

    if (state.isUserLoggedIn.value && state.userToken.value.isNotEmpty) {
      // User is logged in, go to home
      Get.offAllNamed('/home', arguments: {
        'token': state.userToken.value,
        'name': state.userName.value,
        'userCode': '', // You might want to store this as well
        'profileName': state.userName.value,
      });
    } else {
      // User not logged in, go to signup/login flow
      Get.offAllNamed('/signup');
    }
  }

  // Check if a step is critical for app functioning
  bool _isCriticalStep(int stepIndex) {
    // Steps 0 (app initialization) is critical
    // Others can fail without breaking the app
    return stepIndex == 0;
  }

  // Handle initialization errors
  void _handleInitializationError(String error) {
    state.hasError.value = true;
    state.errorMessage.value = error;
    state.currentStep.value = 'Initialization failed';

    print('Splash initialization error: $error');
  }

  // Show error dialog with retry option
  void _showErrorDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text(
          'Initialization Error',
          style: TextStyle(
            color: Color(0xFF000000),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Failed to initialize the app: ${state.errorMessage.value}',
          style: const TextStyle(color: Color(0xFF000000)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _exitApp();
            },
            child: const Text(
              'Exit',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _retryInitialization();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC143C),
            ),
            child: const Text(
              'Retry',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // Retry the initialization process
  void _retryInitialization() {
    // Reset state
    state.hasError.value = false;
    state.errorMessage.value = '';
    state.isInitializing.value = true;
    state.currentStepIndex.value = 0;
    state.progressValue.value = 0.0;

    // Reset steps
    for (var step in state.initSteps) {
      step.isCompleted = false;
      step.hasError = false;
      step.errorMessage = null;
    }
    state.initSteps.refresh();

    // Reset animations
    logoScaleController.reset();
    logoOpacityController.reset();
    titleFadeController.reset();
    progressController.reset();

    // Restart splash sequence
    _startSplashSequence();
  }

  // Exit the application
  void _exitApp() {
    // You can implement app exit logic here
    // For now, navigate to a safe screen
    Get.offAllNamed('/signup');
  }

  // Manual navigation override (for testing or emergency)
  void navigateToLogin() {
    Get.offAllNamed('/login');
  }

  void navigateToSignup() {
    Get.offAllNamed('/signup');
  }

  void navigateToHome() {
    Get.offAllNamed('/home');
  }

  // Get current progress percentage
  double getCurrentProgress() {
    if (state.initSteps.isEmpty) return 0.0;

    int completedSteps = state.initSteps.where((step) => step.isCompleted).length;
    return completedSteps / state.initSteps.length;
  }

  // Get current step description
  String getCurrentStepDescription() {
    if (state.currentStepIndex.value < state.initSteps.length) {
      return state.initSteps[state.currentStepIndex.value].description;
    }
    return 'Finalizing...';
  }
}
