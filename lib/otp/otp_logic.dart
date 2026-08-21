import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

import 'otp_state.dart';

class OtpLogic extends GetxController {
  final OtpState state = OtpState();

  // API endpoints
  static const String loginApiUrl = 'https://quicktv.store/quick-tv/auth/login-user';
  static const String verifyOtpApiUrl = 'https://quicktv.store/quick-tv/auth/login-with-otp/for-accesstoken';

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();

    // Get data from previous screen
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      state.email.value = arguments['email'] ?? '';
      state.password.value = arguments['password'] ?? '';
      state.userCode.value = arguments['userCode'] ?? '';
      state.originalOtp.value = arguments['otp'] ?? 0;
      state.otpMessage.value = arguments['message'] ?? '';
    }

    // Start countdown timer
    startResendTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    state.dispose();
    super.onClose();
  }

  // Start countdown timer for resend OTP
  void startResendTimer() {
    state.canResend.value = false;
    state.resendTimer.value = 120; // 2 minutes

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.resendTimer.value > 0) {
        state.resendTimer.value--;
      } else {
        state.canResend.value = true;
        timer.cancel();
      }
    });
  }

  // Handle OTP input
  void onOtpChanged(String value, int index) {
    // Update the entered OTP string
    updateEnteredOtp();

    // Auto-focus next field
    if (value.isNotEmpty && index < state.otpControllers.length - 1) {
      state.otpFocusNodes[index + 1].requestFocus();
    }

    // Auto-verify when all fields are filled
    if (index == state.otpControllers.length - 1 && value.isNotEmpty) {
      String fullOtp = getEnteredOtp();
      if (fullOtp.length == 6) {
        verifyOtp();
      }
    }
  }

  // Handle backspace in OTP fields
  void onOtpBackspace(int index) {
    if (state.otpControllers[index].text.isEmpty && index > 0) {
      state.otpFocusNodes[index - 1].requestFocus();
      state.otpControllers[index - 1].clear();
    }
    updateEnteredOtp();
  }

  // Update entered OTP string
  void updateEnteredOtp() {
    String otp = '';
    for (var controller in state.otpControllers) {
      otp += controller.text;
    }
    state.enteredOtp.value = otp;
  }

  // Get complete entered OTP
  String getEnteredOtp() {
    String otp = '';
    for (var controller in state.otpControllers) {
      otp += controller.text;
    }
    return otp;
  }

  // Clear all OTP fields
  void clearOtp() {
    for (var controller in state.otpControllers) {
      controller.clear();
    }
    state.enteredOtp.value = '';
    state.otpFocusNodes[0].requestFocus();
  }

  // Verify OTP
  Future<void> verifyOtp() async {
    String enteredOtp = getEnteredOtp();

    if (enteredOtp.length != 6) {
      state.errorMessage.value = 'Please enter complete 6-digit OTP';
      Get.snackbar(
        'Error',
        'Please enter complete 6-digit OTP',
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
        "email": state.email.value,
        "password": state.password.value,
        "otp": int.parse(enteredOtp),
      };

      // Make API call
      final response = await http.post(
        Uri.parse(verifyOtpApiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 && responseData['status'] == 201) {
        // Success - save token and user data
        String token = responseData['result']['token'] ?? '';
        String userCode = responseData['result']['userCode'] ?? '';
        String profileName = responseData['result']['profileName'] ?? '';
        String name = responseData['result']['name'] ?? '';

        // Save token to local storage (you can use SharedPreferences)
        // await SharedPreferences.getInstance().then((prefs) {
        //   prefs.setString('token', token);
        //   prefs.setString('userCode', userCode);
        //   prefs.setString('profileName', profileName);
        //   prefs.setString('name', name);
        // });

        Get.snackbar(
          'Success',
          responseData['message'] ?? 'Login successful',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );

        // Navigate to home/dashboard
        Get.offAllNamed('/home', arguments: {
          'token': token,
          'userCode': userCode,
          'profileName': profileName,
          'name': name,
        });
      } else {
        // Error from API
        state.errorMessage.value = responseData['message'] ?? 'Invalid OTP';
        Get.snackbar(
          'Error',
          state.errorMessage.value,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        clearOtp();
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
      clearOtp();
    } finally {
      state.isLoading.value = false;
    }
  }

  // Resend OTP
  Future<void> resendOtp() async {
    if (!state.canResend.value) return;

    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        "email": state.email.value,
        "password": state.password.value,
      };

      // Make API call to get new OTP
      final response = await http.post(
        Uri.parse(loginApiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 && responseData['status'] == 201) {
        // Success - update OTP data
        state.originalOtp.value = responseData['result']['otp'] ?? 0;
        state.otpMessage.value = responseData['result']['message'] ?? '';

        Get.snackbar(
          'Success',
          'New OTP sent successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );

        // Clear current OTP and restart timer
        clearOtp();
        startResendTimer();
      } else {
        state.errorMessage.value = responseData['message'] ?? 'Failed to resend OTP';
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

  // Format timer display
  String getFormattedTime() {
    int minutes = state.resendTimer.value ~/ 60;
    int seconds = state.resendTimer.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Go back to login
  void goBackToLogin() {
    Get.back();
  }
}
