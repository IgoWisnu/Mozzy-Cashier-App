import 'package:get/get.dart';
import '../controllers/history_controller.dart';
import '../../../data/repositories/order_repository.dart';

/// History module dependency binding
class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OrderRepository>()) {
      Get.lazyPut<OrderRepository>(() => OrderRepository());
    }
    Get.lazyPut<HistoryController>(() => HistoryController());
  }
}
