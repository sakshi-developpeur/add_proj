import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginState {
  // Form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Form key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Reactive variables
  RxBool isLoading = false.obs;
  RxBool isPasswordVisible = false.obs;
  RxBool rememberMe = false.obs;

  // Error handling
  RxString errorMessage = ''.obs;

  // User data from login response
  RxString userCode = ''.obs;
  RxInt otp = 0.obs;
  RxString otpMessage = ''.obs;

  LoginState() {
    ///Initialize variables
  }

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
  }
}
