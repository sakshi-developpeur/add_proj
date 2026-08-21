import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'sign_up_state.dart';

class SignUpLogic extends GetxController {
  final SignUpState state = SignUpState();

  // API endpoint
  static const String signupApiUrl = 'https://quicktv.store/quick-tv/auth/add-user';

  @override
  void onClose() {
    state.dispose();
    super.onClose();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    state.isPasswordVisible.value = !state.isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    state.isConfirmPasswordVisible.value = !state.isConfirmPasswordVisible.value;
  }

  // Toggle terms agreement
  void toggleTermsAgreement(bool? value) {
    state.agreeToTerms.value = value ?? false;
  }

  // Form validation
  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateProfileName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Profile name is required';
    }
    if (value.length < 2) {
      return 'Profile name must be at least 2 characters';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validateMobile(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mobile number is required';
    }
    if (value.length != 10) {
      return 'Mobile number must be 10 digits';
    }
    if (!GetUtils.isPhoneNumber(value)) {
      return 'Please enter a valid mobile number';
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

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm password is required';
    }
    if (value != state.passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Clear error message
  void clearError() {
    state.errorMessage.value = '';
  }

  // Sign up function
  Future<void> signUp() async {
    if (!state.formKey.currentState!.validate()) {
      return;
    }

    if (!state.agreeToTerms.value) {
      state.errorMessage.value = 'Please agree to terms and conditions';
      Get.snackbar(
        'Error',
        'Please agree to terms and conditions',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        "name": state.nameController.text.trim(),
        "profileName": state.profileNameController.text.trim(),
        "email": state.emailController.text.trim(),
        "mobileNumber": state.mobileController.text.trim(),
        "password": state.passwordController.text,
        "role": "user"
      };

      // Make API call
      final response = await http.post(
        Uri.parse(signupApiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 && responseData['status'] == 201) {
        // Success
        Get.snackbar(
          'Success',
          responseData['message'] ?? 'Account created successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );

        // Navigate to login page
        Get.offNamed('/login');
      } else {
        // Error from API
        state.errorMessage.value = responseData['message'] ?? 'Failed to create account';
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

  // Navigate to login
  void goToLogin() {
    Get.offNamed('/login');
  }
}
