import 'package:get/get.dart';
import '../controllers/signup_controller.dart';

class SignUpBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy initialization - controller will be created when first accessed
    Get.lazyPut<SignupController>(
      () => SignupController(),
      fenix: true, // Allows recreation if disposed
    );
  }
}
