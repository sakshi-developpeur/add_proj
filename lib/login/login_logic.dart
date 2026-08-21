import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'login_state.dart';

class LoginLogic extends GetxController {
  final LoginState state = LoginState();

  // API endpoint
  static const String loginApiUrl = 'https://quicktv.store/quick-tv/auth/login-user';

  @override
  void onClose() {
    state.dispose();
    super.onClose();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    state.isPasswordVisible.value = !state.isPasswordVisible.value;
  }

  // Toggle remember me
  void toggleRememberMe(bool? value) {
    state.rememberMe.value = value ?? false;
  }

  // Form validation
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // Clear error message
  void clearError() {
    state.errorMessage.value = '';
  }
  // Add this method to show OTP in snackbar
  void showOtpInSnackbar(int otp) {
    Get.snackbar(
      'OTP Received',
      'Your OTP: $otp',
      backgroundColor: const Color(0xFFDC143C),
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 8), // Show for 8 seconds so user can see OTP
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      icon: const Icon(Icons.security, color: Colors.white),
      shouldIconPulse: true,
      margin: const EdgeInsets.all(10),
      borderRadius: 8,
    );
  }

// Update your existing login function
  Future<void> login() async {
    if (!state.formKey.currentState!.validate()) {
      return;
    }

    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        "email": state.emailController.text.trim(),
        "password": state.passwordController.text,
      };

      // Make API call
      final response = await http.post(
        Uri.parse(loginApiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 && responseData['status'] == 201) {
        // Success - save response data
        state.userCode.value = responseData['result']['userCode'] ?? '';
        state.otp.value = responseData['result']['otp'] ?? 0;
        state.otpMessage.value = responseData['result']['message'] ?? '';

        // Show OTP in snackbar - THIS IS THE NEW LINE
        showOtpInSnackbar(state.otp.value);

        Get.snackbar(
          'Success',
          'OTP sent successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM, // Different position to avoid overlap
          duration: const Duration(seconds: 3),
        );

        // Small delay to show both snackbars
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate to OTP page with user data
        Get.toNamed('/otp', arguments: {
          'email': state.emailController.text.trim(),
          'password': state.passwordController.text,
          'userCode': state.userCode.value,
          'otp': state.otp.value,
          'message': state.otpMessage.value,
        });
      } else {
        // Error from API
        state.errorMessage.value = responseData['message'] ?? 'Login failed';
        Get.snackbar(
          'Error',
          state.errorMessage.value,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      state.errorMessage.value = 'Network error. Please try again.';
      Get.snackbar(
        'Error',
        'Network error. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      state.isLoading.value = false;
    }
  }

  //
  // // Login function
  // Future<void> login() async {
  //   if (!state.formKey.currentState!.validate()) {
  //     return;
  //   }
  //
  //   try {
  //     state.isLoading.value = true;
  //     state.errorMessage.value = '';
  //
  //     // Prepare request body
  //     final Map<String, dynamic> requestBody = {
  //       "email": state.emailController.text.trim(),
  //       "password": state.passwordController.text,
  //     };
  //
  //     // Make API call
  //     final response = await http.post(
  //       Uri.parse(loginApiUrl),
  //       headers: {
  //         'Content-Type': 'application/json',
  //       },
  //       body: jsonEncode(requestBody),
  //     );
  //
  //     final responseData = jsonDecode(response.body);
  //
  //     if (response.statusCode == 201 && responseData['status'] == 201) {
  //       // Success - save response data
  //       state.userCode.value = responseData['result']['userCode'] ?? '';
  //       state.otp.value = responseData['result']['otp'] ?? 0;
  //       state.otpMessage.value = responseData['result']['message'] ?? '';
  //
  //       Get.snackbar(
  //         'Success',
  //         'OTP sent successfully',
  //         backgroundColor: Colors.green,
  //         colorText: Colors.white,
  //         snackPosition: SnackPosition.TOP,
  //       );
  //
  //       // Navigate to OTP page with user data
  //       Get.toNamed('/otp', arguments: {
  //         'email': state.emailController.text.trim(),
  //         'password': state.passwordController.text,
  //         'userCode': state.userCode.value,
  //         'otp': state.otp.value,
  //         'message': state.otpMessage.value,
  //       });
  //     } else {
  //       // Error from API
  //       state.errorMessage.value = responseData['message'] ?? 'Login failed';
  //       Get.snackbar(
  //         'Error',
  //         state.errorMessage.value,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //         snackPosition: SnackPosition.TOP,
  //       );
  //     }
  //   } catch (e) {
  //     state.errorMessage.value = 'Network error. Please try again.';
  //     Get.snackbar(
  //       'Error',
  //       'Network error. Please try again.',
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //       snackPosition: SnackPosition.TOP,
  //     );
  //   } finally {
  //     state.isLoading.value = false;
  //   }
  // }

  // Navigate to signup
  void goToSignup() {
    Get.offNamed('/signup');
  }

  // Navigate to forgot password
  void goToForgotPassword() {
    // Implement forgot password navigation
    Get.snackbar(
      'Info',
      'Forgot password feature coming soon',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }
}
