import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../data/repositories/auth_repository.dart';

/// Auth module dependency binding
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure repository is available
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(() => AuthRepository());
    }

    // Register controller
    Get.lazyPut<AuthController>(() => AuthController());
  }
}
