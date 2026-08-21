import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignUpState {
  // Form controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController profileNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // Form key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Reactive variables
  RxBool isLoading = false.obs;
  RxBool isPasswordVisible = false.obs;
  RxBool isConfirmPasswordVisible = false.obs;
  RxBool agreeToTerms = false.obs;

  // Error handling
  RxString errorMessage = ''.obs;

  SignUpState() {
    ///Initialize variables
  }

  void dispose() {
    nameController.dispose();
    profileNameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }
}
