
// Route configuration
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';

import '../homepage/homepage_binding.dart';
import '../homepage/homepage_view.dart';
import '../login/login_binding.dart';
import '../login/login_view.dart';
import '../otp/otp_binding.dart';
import '../otp/otp_view.dart';
import '../sign_up/sign_up_binding.dart';
import '../sign_up/sign_up_view.dart';
import '../splashscreen/splashscreen_binding.dart';
import '../splashscreen/splashscreen_view.dart';

// Route names
abstract class AppRoutes {
  AppRoutes._();

  static const splash = _Paths.splash;
  static const signup = _Paths.signup;
  static const login = _Paths.login;
  static const otp = _Paths.otp;
  static const home = _Paths.home;
  static const notfound = _Paths.notfound;
}


abstract class _Paths {
  _Paths._();

  static const splash = '/';
  static const signup = '/signup';
  static const login = '/login';
  static const otp = '/otp';
  static const home = '/home';
  static const notfound = '/notfound';
}

class AppPages {
  AppPages._();

  static final routes = [
    // Splash screen route
    GetPage(
      name: _Paths.splash,
      page: () => const SplashWidget(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    // Authentication routes
    GetPage(
      name: _Paths.signup,
      page: () => const SignUpWidget(),
      binding: SignUpBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
      name: _Paths.login,
      page: () => const LoginWidget(),
      binding: LoginBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
      name: _Paths.otp,
      page: () => const OtpWidget(),
      binding: OtpBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    // Home route (dashboard after successful login)
    GetPage(
      name: _Paths.home,
      page: () => const HomeWidget(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
