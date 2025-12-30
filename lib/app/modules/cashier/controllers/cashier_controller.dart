import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/menu_item_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/repositories/menu_repository.dart';

/// Cashier controller for menu and category management
class CashierController extends GetxController {
  final MenuRepository _menuRepo = Get.find<MenuRepository>();

  // Observables
  final isLoading = false.obs;
  final menuItems = <MenuItemModel>[].obs;
  final categories = <CategoryModel>[].obs;
  final selectedCategoryId = Rxn<int>();
  final searchQuery = ''.obs;

  // Search controller
  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadData();

    // Debounce search
    debounce(
      searchQuery,
      (_) => _filterMenuItems(),
      time: const Duration(milliseconds: 300),
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Load initial data
  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      await Future.wait([_loadCategories(), _loadMenuItems()]);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load menu: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Load categories
  Future<void> _loadCategories() async {
    final result = await _menuRepo.getCategories();
    categories.value = result;
  }

  /// Load menu items
  Future<void> _loadMenuItems() async {
    final result = await _menuRepo.getMenuItems(
      categoryId: selectedCategoryId.value,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
    );
    menuItems.value = result;
  }

  /// Filter menu items by search or category
  Future<void> _filterMenuItems() async {
    isLoading.value = true;
    try {
      await _loadMenuItems();
    } finally {
      isLoading.value = false;
    }
  }

  /// Select category
  void selectCategory(int? categoryId) {
    if (selectedCategoryId.value == categoryId) {
      selectedCategoryId.value = null; // Deselect
    } else {
      selectedCategoryId.value = categoryId;
    }
    _filterMenuItems();
  }

  /// Update search query
  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  /// Clear search
  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  /// Refresh data
  Future<void> refresh() async {
    await _loadData();
  }

  /// Get filtered menu items (for local filtering if needed)
  List<MenuItemModel> get filteredMenuItems {
    if (searchQuery.isEmpty && selectedCategoryId.value == null) {
      return menuItems;
    }

    return menuItems.where((item) {
      // Category filter
      if (selectedCategoryId.value != null &&
          item.categoryId != selectedCategoryId.value) {
        return false;
      }

      // Search filter
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        return item.name.toLowerCase().contains(query) ||
            (item.description?.toLowerCase().contains(query) ?? false);
      }

      return true;
    }).toList();
  }
}
