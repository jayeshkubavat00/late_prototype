import 'package:get/get.dart';

import '../controllers/chat_controller.dart';

class ChatBindings extends Bindings {
  @override
  void dependencies() {
    // Lazy initialization - controller will be created when first accessed
    Get.lazyPut<ChatController>(
      () => ChatController(),
      fenix: true, // Allows recreation if disposed
    );
  }
}
