import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cashier_controller.dart';
import '../controllers/cart_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../modules/auth/controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';
import 'widgets/menu_grid.dart';
import 'widgets/cart_panel.dart';
import 'widgets/payment_modal.dart';

/// Main cashier view with menu grid and cart panel
class CashierView extends GetView<CashierController> {
  const CashierView({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final isTablet = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Obx(
        () => controller.isLoading.value && controller.menuItems.isEmpty
            ? const LoadingWidget(message: 'Loading menu...')
            : isTablet
                ? _buildTabletLayout(cartController)
                : _buildPhoneLayout(cartController),
      ),
      bottomNavigationBar:
          isTablet ? null : _buildBottomBar(context, cartController),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Cashier',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      actions: [
        // Refresh button
        IconButton(
          icon: const Icon(Icons.refresh_rounded),
          onPressed: controller.refresh,
          tooltip: 'Refresh',
        ),
        // History
        IconButton(
          icon: const Icon(Icons.history_rounded),
          onPressed: () => Get.toNamed(Routes.HISTORY),
          tooltip: 'Order History',
        ),
        // Settings
        IconButton(
          icon: const Icon(Icons.settings_rounded),
          onPressed: () => Get.toNamed(Routes.SETTINGS),
          tooltip: 'Settings',
        ),
        // Logout
        PopupMenuButton<String>(
          icon: const Icon(Icons.account_circle_rounded),
          onSelected: (value) {
            if (value == 'logout') {
              _showLogoutDialog();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Logout'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Tablet layout: side-by-side menu and cart
  Widget _buildTabletLayout(CartController cartController) {
    return Row(
      children: [
        // Menu area (60%)
        Expanded(
          flex: 6,
          child: Column(
            children: [
              _buildCategoryTabs(),
              _buildSearchBar(),
              Expanded(child: MenuGrid(controller: controller)),
            ],
          ),
        ),
        // Divider
        Container(
          width: 1,
          color: AppColors.border,
        ),
        // Cart area (40%)
        Expanded(
          flex: 4,
          child: CartPanel(
            controller: cartController,
            onCheckout: () => _showPaymentModal(cartController),
          ),
        ),
      ],
    );
  }

  /// Phone layout: full screen menu with bottom sheet cart
  Widget _buildPhoneLayout(CartController cartController) {
    return Column(
      children: [
        _buildCategoryTabs(),
        _buildSearchBar(),
        Expanded(child: MenuGrid(controller: controller)),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 56,
      color: AppColors.surface,
      child: Obx(
        () => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: controller.categories.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              // All categories
              return _buildCategoryChip(
                label: 'All',
                isSelected: controller.selectedCategoryId.value == null,
                onTap: () => controller.selectCategory(null),
              );
            }

            final category = controller.categories[index - 1];
            return _buildCategoryChip(
              label: category.name,
              isSelected: controller.selectedCategoryId.value == category.id,
              onTap: () => controller.selectCategory(category.id),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary.withOpacity(0.2),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: AppColors.surface,
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search menu...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: Obx(
            () => controller.searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: controller.clearSearch,
                  )
                : const SizedBox.shrink(),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppColors.surfaceVariant,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    CartController cartController,
  ) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Cart info
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${cartController.itemCount} items',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      cartController.formattedTotal,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // View cart button
              ElevatedButton.icon(
                onPressed: cartController.isEmpty
                    ? null
                    : () => _showCartSheet(context, cartController),
                icon: const Icon(Icons.shopping_cart_rounded),
                label: const Text('View Cart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCartSheet(BuildContext context, CartController cartController) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: CartPanel(
            controller: cartController,
            scrollController: scrollController,
            onCheckout: () {
              Navigator.pop(context);
              _showPaymentModal(cartController);
            },
          ),
        ),
      ),
    );
  }

  void _showPaymentModal(CartController cartController) {
    Get.dialog(
      PaymentModal(controller: cartController),
      barrierDismissible: false,
    );
  }

  void _showLogoutDialog() {
    Get.defaultDialog(
      title: 'Logout',
      middleText: 'Are you sure you want to logout?',
      textConfirm: 'Logout',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        Get.find<AuthController>().logout();
      },
    );
  }
}
