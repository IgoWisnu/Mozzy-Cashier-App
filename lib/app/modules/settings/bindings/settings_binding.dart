import 'package:get/get.dart';
import '../controllers/settings_controller.dart';

/// Settings module dependency binding
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
