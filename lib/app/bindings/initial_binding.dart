import 'package:get/get.dart';
import '../data/providers/api_provider.dart';
import '../data/providers/storage_provider.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/menu_repository.dart';
import '../data/repositories/order_repository.dart';
import '../modules/auth/controllers/auth_controller.dart';

/// Initial binding for global dependencies
/// This runs before any other binding
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core providers
    Get.put<StorageProvider>(StorageProvider(), permanent: true);
    Get.put<ApiProvider>(ApiProvider(), permanent: true);

    // Repositories (lazy loaded)
    Get.lazyPut<AuthRepository>(() => AuthRepository());
    Get.lazyPut<MenuRepository>(() => MenuRepository());
    Get.lazyPut<OrderRepository>(() => OrderRepository());

    // Global Controllers (permanent)
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
