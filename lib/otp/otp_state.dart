import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OtpState {
  // OTP controllers (4 digit OTP)
  final List<TextEditingController> otpControllers = List.generate(
      6, (index) => TextEditingController()
  );

  // Focus nodes for OTP fields
  final List<FocusNode> otpFocusNodes = List.generate(
      6, (index) => FocusNode()
  );

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // User login data from previous screen
  RxString email = ''.obs;
  RxString password = ''.obs;
  RxString userCode = ''.obs;
  RxInt originalOtp = 0.obs;
  RxString otpMessage = ''.obs;

  // Current entered OTP
  RxString enteredOtp = ''.obs;

  // Loading and error states
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;

  // Timer for resend OTP
  RxInt resendTimer = 120.obs; // 2 minutes
  RxBool canResend = false.obs;

  OtpState() {
    ///Initialize variables
  }

  void dispose() {
    for (var controller in otpControllers) {
      controller.dispose();
    }
    for (var focusNode in otpFocusNodes) {
      focusNode.dispose();
    }
  }
}
