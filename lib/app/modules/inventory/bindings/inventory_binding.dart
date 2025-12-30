import 'package:get/get.dart';
import '../controllers/inventory_controller.dart';
import '../../../data/repositories/menu_repository.dart';

/// Inventory module dependency binding
class InventoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MenuRepository>()) {
      Get.lazyPut<MenuRepository>(() => MenuRepository());
    }
    Get.lazyPut<InventoryController>(() => InventoryController());
  }
}
