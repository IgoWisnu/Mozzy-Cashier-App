import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inventory_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/loading_widget.dart';

/// Inventory view placeholder
class InventoryView extends GetView<InventoryController> {
  const InventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.refresh,
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () {
              // TODO: Navigate to add menu item
            },
          ),
        ],
      ),
      body: Obx(
        () => controller.isLoading.value
            ? const LoadingWidget()
            : controller.menuItems.isEmpty
                ? _buildEmptyState()
                : _buildItemList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_rounded,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'No items in inventory',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.menuItems.length,
      itemBuilder: (context, index) {
        final item = controller.menuItems[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(item.name),
            subtitle: Text('Stock: ${item.stock}'),
            trailing: Switch(
              value: item.isAvailable,
              onChanged: (value) {
                // TODO: Toggle availability
              },
            ),
          ),
        );
      },
    );
  }
}
