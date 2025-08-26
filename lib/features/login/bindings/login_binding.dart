import 'package:get/get.dart';
import '../controllers/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy initialization - controller will be created when first accessed
    Get.lazyPut<LoginController>(
      () => LoginController(),
      fenix: true, // Allows recreation if disposed
    );
  }
}
