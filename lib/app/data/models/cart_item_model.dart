import 'modifier_model.dart';
import 'menu_item_model.dart';

/// Item discount model
class ItemDiscount {
  final String? type; // 'percentage' or 'fixed_amount'
  final double value;

  ItemDiscount({this.type, this.value = 0});

  factory ItemDiscount.fromJson(Map<String, dynamic> json) {
    return ItemDiscount(
      type: json['type'] as String?,
      value: (json['value'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'type': type, 'value': value};
}

/// Cart item model with advanced pricing and logic
class CartItemModel {
  final String cartItemId; // UUID for tracking in cart
  final int itemId;
  final int? orderDetailId; // For items loaded from backend
  final String name;
  final String? imageUrl;
  final MenuItemModel? menuItem; // Optional reference to original item

  int quantity;
  String? notes;

  // Options
  List<Modifier> selectedModifiers;
  bool isComplementary;
  ItemDiscount itemDiscount;

  // Pricing
  final double basePrice;

  // Rates (optional override)
  final double? itemTaxRate;
  final double? itemServiceRate;

  // Calculated properties (cached)
  double modifiersPrice;
  double priceWithModifiers;
  double discountAmount;
  double priceAfterDiscount;
  double taxAmount;
  double serviceAmount;
  double totalPrice;

  final bool isLoadedFromBackend;

  CartItemModel({
    required this.cartItemId,
    required this.itemId,
    this.orderDetailId,
    required this.name,
    this.imageUrl,
    this.menuItem,
    required this.quantity,
    this.notes,
    this.selectedModifiers = const [],
    this.isComplementary = false,
    ItemDiscount? itemDiscount,
    required this.basePrice,
    this.itemTaxRate,
    this.itemServiceRate,

    this.modifiersPrice = 0,
    this.priceWithModifiers = 0,
    this.discountAmount = 0,
    this.priceAfterDiscount = 0,
    this.taxAmount = 0,
    this.serviceAmount = 0,
    this.totalPrice = 0,
    this.isLoadedFromBackend = false,
  }) : itemDiscount = itemDiscount ?? ItemDiscount();

  /// Create from menu item
  factory CartItemModel.fromMenuItem(
    MenuItemModel item, {
    String? cartItemId,
    int quantity = 1,
    String? notes,
    List<Modifier> modifiers = const [],
    bool isComplementary = false,
  }) {
    return CartItemModel(
      cartItemId:
          cartItemId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      itemId: item.id,
      name: item.name,
      imageUrl: item.image,
      menuItem: item,
      quantity: quantity,
      notes: notes,
      selectedModifiers: modifiers,
      isComplementary: isComplementary,
      basePrice: item.price,
      itemTaxRate: item.taxRate,
      itemServiceRate: item.serviceRate,
    );
  }
}
