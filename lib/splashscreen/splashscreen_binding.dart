import 'package:get/get.dart';
import 'package:quick_tv_ads/splashscreen/splashscreen_logic.dart';


class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SplashLogic());
  }
}
