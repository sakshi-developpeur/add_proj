import 'package:get/get.dart';
import 'nopagefound_logic.dart';


class NotFoundBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NotFoundLogic());
  }
}
