import 'package:get/get.dart';
import '../../../data/providers/storage_provider.dart';
import '../../../core/theme/app_theme.dart';

/// Settings controller
class SettingsController extends GetxController {
  final StorageProvider _storage = Get.find<StorageProvider>();

  final themeMode = 'system'.obs;
  final taxRate = 10.0.obs;

  @override
  void onInit() {
    super.onInit();
    themeMode.value = _storage.getThemeMode();
  }

  void setThemeMode(String mode) {
    themeMode.value = mode;
    _storage.saveThemeMode(mode);

    switch (mode) {
      case 'light':
        Get.changeTheme(AppTheme.light);
        break;
      case 'dark':
        Get.changeTheme(AppTheme.dark);
        break;
      default:
        Get.changeTheme(
          Get.isPlatformDarkMode ? AppTheme.dark : AppTheme.light,
        );
    }
  }

  void setTaxRate(double rate) {
    taxRate.value = rate;
    _storage.write('tax_rate', rate);
  }
}
