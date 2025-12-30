import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/menu_item_model.dart';
import '../../../data/repositories/menu_repository.dart';

/// Inventory controller for menu management
class InventoryController extends GetxController {
  final MenuRepository _menuRepo = Get.find<MenuRepository>();

  final isLoading = false.obs;
  final menuItems = <MenuItemModel>[].obs;
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadMenuItems();
  }

  Future<void> loadMenuItems() async {
    isLoading.value = true;
    try {
      final result = await _menuRepo.getMenuItems();
      menuItems.value = result;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load inventory: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() async => loadMenuItems();

  List<MenuItemModel> get filteredItems {
    if (searchQuery.isEmpty) return menuItems;
    return menuItems
        .where((item) =>
            item.name.toLowerCase().contains(searchQuery.value.toLowerCase()))
        .toList();
  }
}
