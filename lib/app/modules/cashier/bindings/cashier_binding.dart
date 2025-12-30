import 'package:get/get.dart';
import '../controllers/cashier_controller.dart';
import '../controllers/cart_controller.dart';
import '../../../data/repositories/menu_repository.dart';
import '../../../data/repositories/order_repository.dart';

/// Cashier module dependency binding
class CashierBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure repositories are available
    if (!Get.isRegistered<MenuRepository>()) {
      Get.lazyPut<MenuRepository>(() => MenuRepository());
    }
    if (!Get.isRegistered<OrderRepository>()) {
      Get.lazyPut<OrderRepository>(() => OrderRepository());
    }

    // Register controllers
    Get.lazyPut<CashierController>(() => CashierController());
    Get.lazyPut<CartController>(() => CartController());
  }
}
