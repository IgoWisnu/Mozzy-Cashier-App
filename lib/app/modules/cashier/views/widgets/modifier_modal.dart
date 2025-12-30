import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/cart_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/models/menu_item_model.dart';
import '../../../../data/models/modifier_model.dart';

class ModifierModal extends StatefulWidget {
  final MenuItemModel item;
  final CartController controller;

  const ModifierModal({
    super.key,
    required this.item,
    required this.controller,
  });

  @override
  State<ModifierModal> createState() => _ModifierModalState();
}

class _ModifierModalState extends State<ModifierModal> {
  late int _quantity;
  late String _notes;
  final Map<int, List<Modifier>> _selectedModifiers =
      {}; // GroupId -> List<Modifier>

  @override
  void initState() {
    super.initState();
    _quantity = 1;
    _notes = '';

    // Initialize required modifiers if implementation requires pre-selection
    // For now we leave it empty unless we want to auto-select default options
  }

  void _toggleModifier(ModifierGroup group, Modifier modifier) {
    setState(() {
      final currentList = _selectedModifiers[group.id] ?? [];

      if (group.selectionType == 'single') {
        // Single selection: replace listing
        _selectedModifiers[group.id] = [modifier];
      } else {
        // Multiple selection
        if (currentList.contains(modifier)) {
          currentList.remove(modifier);
        } else {
          // Check limits if applicable (maxSelection)
          if (group.maxSelection != null &&
              currentList.length >= group.maxSelection!) {
            // Can't add more
            Get.snackbar(
              'Limit Reached',
              'You can only select ${group.maxSelection} items.',
            );
            return;
          }
          currentList.add(modifier);
        }
        _selectedModifiers[group.id] = currentList;
      }
    });
  }

  double _calculateTotal() {
    double modifierTotal = 0;
    _selectedModifiers.values.forEach((modifiers) {
      for (var mod in modifiers) {
        modifierTotal += mod.price;
      }
    });
    return (widget.item.price + modifierTotal) * _quantity;
  }

  bool _isValid() {
    // Check required groups
    if (widget.item.modifierGroups != null) {
      for (var group in widget.item.modifierGroups!) {
        final selectedCount = _selectedModifiers[group.id]?.length ?? 0;
        if (group.minSelection != null && selectedCount < group.minSelection!) {
          return false;
        }
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Modifiers
                    if (widget.item.modifierGroups != null)
                      ...widget.item.modifierGroups!.map(_buildModifierGroup),

                    const SizedBox(height: 20),

                    // Notes
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Add special instructions...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      maxLines: 2,
                      onChanged: (val) => _notes = val,
                    ),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  CurrencyFormatter.format(widget.item.price),
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Get.back(),
          ),
        ],
      ),
    );
  }

  Widget _buildModifierGroup(ModifierGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              group.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            if (group.minSelection != null && group.minSelection! > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Required',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...group.modifiers.map((mod) {
          final isSelected =
              _selectedModifiers[group.id]?.contains(mod) ?? false;
          return InkWell(
            onTap: () => _toggleModifier(group, mod),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  if (group.selectionType == 'single')
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 20,
                    )
                  else
                    Icon(
                      isSelected
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 20,
                    ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(mod.name)),
                  if (mod.price > 0)
                    Text(
                      '+${CurrencyFormatter.format(mod.price)}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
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
      child: Row(
        children: [
          // Quantity
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                ),
                Text(
                  '$_quantity',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => setState(() => _quantity++),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Add Button
          Expanded(
            child: AppButton.primary(
              text: 'Add - ${CurrencyFormatter.format(_calculateTotal())}',
              onPressed: _isValid() ? _addToCart : null,
              icon: Icons.add_shopping_cart_rounded,
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart() {
    final allModifiers = _selectedModifiers.values
        .expand((element) => element)
        .toList();
    widget.controller.addItem(
      widget.item,
      quantity: _quantity,
      notes: _notes,
      selectedModifiers: allModifiers,
    );
    Get.back();
  }
}
