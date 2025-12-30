import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/menu_item_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/modifier_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../core/utils/currency_formatter.dart';

class CartController extends GetxController {
  final OrderRepository _orderRepo = Get.find<OrderRepository>();

  // Use observable list for reactivity
  final cartItems = <CartItemModel>[].obs;

  // Observables for order state
  final orderType = 'dine-in'.obs;
  final posTableId = Rxn<int>();
  final customerName = ''.obs;
  final globalNotes = ''.obs;
  final isLoading = false.obs;
  final createdOrderId = Rxn<int>();

  // Discounts
  final globalDiscountType = Rxn<String>(); // 'percentage' | 'fixed_amount'
  final globalDiscountValue = 0.0.obs;

  // Totals (Calculated)
  final subtotal = 0.0.obs;
  final totalDiscount = 0.0.obs;
  final totalTax = 0.0.obs;
  final totalFees = 0.0.obs;
  final finalAmount = 0.0.obs;

  // Status
  final isCartDirty = false.obs;

  // Default Rates (Fetch from settings/outlet config later)
  final defaultTaxRate = 0.10; // 10%
  final defaultServiceRate = 0.0; // 0%

  @override
  void onInit() {
    super.onInit();
    // Watch for changes in items to recalculate totals
    ever(cartItems, (_) => recalculateTotals());
  }

  /// -----------------------------------------------------------------------
  /// ACTIONS: Helper to Add Item
  /// -----------------------------------------------------------------------
  void addItem(
    MenuItemModel item, {
    List<Modifier> selectedModifiers = const [],
    String notes = '',
    int quantity = 1,
    bool isComplementary = false,
  }) {
    // Generate UUID for cart item
    const uuid = Uuid();
    final newCartItem = CartItemModel(
      cartItemId: uuid.v4(),
      itemId: item.id,
      name: item.name,
      imageUrl: item.image,
      menuItem: item, // Keep reference
      quantity: quantity,
      notes: notes,
      selectedModifiers: selectedModifiers,
      isComplementary: isComplementary,
      basePrice: item.price,
      // Use item specific rates if available, else null (will use default in calc)
      itemTaxRate: item.taxRate,
      itemServiceRate: item.serviceRate,
    );

    cartItems.add(newCartItem);
    isCartDirty.value = true;

    Get.snackbar(
      'Added',
      '${item.name} added to cart',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade900,
    );
  }

  /// -----------------------------------------------------------------------
  /// ACTIONS: Remove Item
  /// -----------------------------------------------------------------------
  void removeItem(String cartItemId) {
    cartItems.removeWhere((item) => item.cartItemId == cartItemId);
    isCartDirty.value = true;
  }

  /// -----------------------------------------------------------------------
  /// ACTIONS: Update Quantity
  /// -----------------------------------------------------------------------
  void increaseQuantity(String cartItemId) {
    final index = cartItems.indexWhere((item) => item.cartItemId == cartItemId);
    if (index != -1) {
      cartItems[index].quantity++;
      cartItems
          .refresh(); // Trigger update manually for object properties in list
      isCartDirty.value = true;
      recalculateTotals();
    }
  }

  void decreaseQuantity(String cartItemId) {
    final index = cartItems.indexWhere((item) => item.cartItemId == cartItemId);
    if (index != -1) {
      if (cartItems[index].quantity > 1) {
        cartItems[index].quantity--;
        cartItems.refresh();
        isCartDirty.value = true;
        recalculateTotals();
      } else {
        removeItem(cartItemId);
      }
    }
  }

  /// -----------------------------------------------------------------------
  /// ACTIONS: Modifiers & Options
  /// -----------------------------------------------------------------------
  void updateItemOptions(
    String cartItemId,
    List<Modifier> newModifiers,
    String newNotes,
  ) {
    final index = cartItems.indexWhere((item) => item.cartItemId == cartItemId);
    if (index != -1) {
      cartItems[index].selectedModifiers = newModifiers;
      cartItems[index].notes = newNotes;
      cartItems.refresh();
      isCartDirty.value = true;
      recalculateTotals();
    }
  }

  void toggleItemComplementary(String cartItemId, bool status) {
    final index = cartItems.indexWhere((item) => item.cartItemId == cartItemId);
    if (index != -1) {
      cartItems[index].isComplementary = status;
      // If free, remove manual discounts to avoid confusion
      if (status) {
        cartItems[index].itemDiscount = ItemDiscount();
      }
      cartItems.refresh();
      isCartDirty.value = true;
      recalculateTotals();
    }
  }

  /// -----------------------------------------------------------------------
  /// CALCULATION ENGINE
  /// -----------------------------------------------------------------------
  void recalculateTotals() {
    double runningSubtotal = 0;
    double runningTotalDiscount = 0;
    double runningTotalTax = 0;
    double runningTotalFees = 0;

    for (var item in cartItems) {
      // 1. Calculate Base Price
      item.modifiersPrice = item.selectedModifiers.fold(
        0,
        (sum, mod) => sum + mod.price,
      );
      item.priceWithModifiers = item.basePrice + item.modifiersPrice;

      // 2. Check Complementary Status
      if (item.isComplementary) {
        // Free item: 100% discount, no tax/service
        item.discountAmount = item.priceWithModifiers;
        item.priceAfterDiscount = 0;
        item.taxAmount = 0;
        item.serviceAmount = 0;
      } else {
        // Paid item
        double itemDiscount = 0;
        if (item.itemDiscount.type == 'percentage') {
          itemDiscount =
              item.priceWithModifiers * (item.itemDiscount.value / 100);
        } else if (item.itemDiscount.type == 'fixed_amount') {
          itemDiscount = item.itemDiscount.value;
        }

        item.discountAmount = itemDiscount;
        item.priceAfterDiscount = item.priceWithModifiers - item.discountAmount;

        // Apply Rates (Item override or default)
        final taxRateToApply = item.itemTaxRate ?? defaultTaxRate;
        final serviceRateToApply = item.itemServiceRate ?? defaultServiceRate;

        item.taxAmount = item.priceAfterDiscount * taxRateToApply;
        item.serviceAmount = item.priceAfterDiscount * serviceRateToApply;
      }

      // 3. Line Totals
      final qty = item.quantity;
      item.totalPrice =
          (item.priceAfterDiscount * qty) +
          (item.taxAmount * qty) +
          (item.serviceAmount * qty);

      // Accumulate
      runningSubtotal += item.priceWithModifiers * qty;
      runningTotalDiscount += item.discountAmount * qty;
      runningTotalTax += item.taxAmount * qty;
      runningTotalFees += item.serviceAmount * qty;
    }

    // Assign to observables
    subtotal.value = runningSubtotal;
    totalDiscount.value = runningTotalDiscount;
    totalTax.value = runningTotalTax;
    totalFees.value = runningTotalFees;

    // Final Amount
    finalAmount.value =
        (subtotal.value - totalDiscount.value) +
        totalTax.value +
        totalFees.value;
  }

  /// -----------------------------------------------------------------------
  /// ORDER MANAGEMENT (Pending)
  /// -----------------------------------------------------------------------
  Future<void> createPendingOrder() async {
    if (cartItems.isEmpty) {
      Get.snackbar('Error', 'Cart is empty');
      return;
    }

    isLoading.value = true;
    try {
      // NOTE: This assumes your API creates an order in 'pending' state
      // You will need to align this with your OrderRepository
      final order = await _orderRepo.createOrder(
        items: cartItems.toList(),
        paymentMethod: selectedPaymentMethod
            .value, // Use selected method or default to cash
        customerName: customerName.value.isEmpty ? null : customerName.value,
        notes: globalNotes.value.isEmpty ? null : globalNotes.value,
        status: OrderStatus.pending, // Ensure this exists in OrderStatus
      );

      createdOrderId.value = order.id;
      isCartDirty.value = false;

      Get.snackbar(
        'Success',
        'Order created successfully. Prepare for payment.',
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to create order: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Computed Getters for UI Compatibility
  bool get isEmpty => cartItems.isEmpty;
  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get total => finalAmount.value;
  double get discount => totalDiscount.value; // Total discount amount
  double get change => amountPaid.value - finalAmount.value;
  bool get isValidForCheckout =>
      finalAmount.value > 0 && amountPaid.value >= finalAmount.value;
  String get notes => globalNotes.value; // Alias for payment modal

  // Payment State
  final Rx<PaymentMethod> selectedPaymentMethod = PaymentMethod.cash.obs;
  final RxDouble amountPaid = 0.0.obs;

  String get formattedSubtotal => CurrencyFormatter.format(subtotal.value);
  String get formattedTotal => CurrencyFormatter.format(finalAmount.value);
  String get formattedTax => CurrencyFormatter.format(totalTax.value);
  String get formattedDiscount => CurrencyFormatter.format(totalDiscount.value);
  String get formattedChange =>
      CurrencyFormatter.format(change > 0 ? change : 0);

  // -- Aliases for View Compatibility --
  void incrementQuantity(String cartItemId) => increaseQuantity(cartItemId);
  void decrementQuantity(String cartItemId) => decreaseQuantity(cartItemId);

  // -- Payment Actions --
  void setPaymentMethod(PaymentMethod method) {
    selectedPaymentMethod.value = method;
  }

  void setAmountPaid(double amount) {
    amountPaid.value = amount;
  }

  Future<OrderModel?> checkout() async {
    if (!isValidForCheckout) {
      Get.snackbar('Error', 'Invalid payment amount');
      return null;
    }

    isLoading.value = true;
    try {
      // 1. Create Pending Order
      final order = await _orderRepo.createOrder(
        items: cartItems,
        paymentMethod:
            selectedPaymentMethod.value, // Used for local logic usually
        customerName: customerName.value.isNotEmpty ? customerName.value : null,
        notes: globalNotes.value.isNotEmpty ? globalNotes.value : null,
        discount: totalDiscount.value,
        amountPaid: amountPaid
            .value, // Ignored by updated createOrder payload but kept for signature
        orderType: orderType.value,
        posTableId: posTableId.value,
      );

      // 2. Add Payment immediately
      // Map PaymentMethod enum to ID (Assuming: cash=1, card=2, qris=3, transfer=4)
      int paymentMethodId = 1;
      switch (selectedPaymentMethod.value) {
        case PaymentMethod.cash:
          paymentMethodId = 1;
          break;
        case PaymentMethod.card:
          paymentMethodId = 2;
          break;
        case PaymentMethod.qris:
          paymentMethodId = 3;
          break;
        case PaymentMethod.transfer:
          paymentMethodId = 4;
          break;
      }

      await _orderRepo.addPayment(order.id, paymentMethodId, amountPaid.value);

      // Refresh order to get updated status/totals if needed, or just return order
      // Ideally backend returns completed status after payment if full amount.
      // But we can just use the created order object for the receipt if details are enough.

      Get.snackbar(
        'Success',
        'Order #${order.orderNumber} completed successfully',
      );
      clearCart();
      return order;
    } catch (e) {
      Get.snackbar('Error', 'Checkout failed: $e');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePendingOrder() async {
    // Implement update logic here
    Get.snackbar('Info', 'Update order logic to be implemented');
    isCartDirty.value = false;
  }

  void revertChanges() {
    // Logic to reload order from backend
    Get.snackbar('Info', 'Revert changes logic to be implemented');
    isCartDirty.value = false;
  }

  void clearCart() {
    cartItems.clear();
    customerName.value = '';
    globalNotes.value = '';
    createdOrderId.value = null;
    totalDiscount.value = 0.0; // Reset observables
    isCartDirty.value = false;
    recalculateTotals();
  }
}
