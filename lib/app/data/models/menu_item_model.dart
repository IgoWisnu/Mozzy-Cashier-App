import 'modifier_model.dart';
import 'inventory_model.dart';

/// Menu item/product model
class MenuItemModel {
  final int id;
  final String name;
  final String? description;
  final double price;
  final double costPrice;
  final int categoryId;
  final String? categoryName;
  final String? image;
  final bool isAvailable;
  final int stock;
  final double lowStockThreshold;
  final String? sku;
  final int? unitId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ModifierGroup>? modifierGroups;
  final double? taxRate;
  final double? serviceRate;
  final String? defaultDiscountType;
  final double? defaultDiscountValue;
  final bool isStockTracked;
  final int sortOrder;
  final bool isComplimentary;
  final bool hasInventoryLink;
  final List<ItemInventory>? inventories;

  MenuItemModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.costPrice = 0,
    required this.categoryId,
    this.categoryName,
    this.image,
    this.isAvailable = true,
    this.stock = 0,
    this.lowStockThreshold = 0,
    this.sku,
    this.unitId,
    this.createdAt,
    this.updatedAt,
    this.modifierGroups,
    this.taxRate,
    this.serviceRate,
    this.defaultDiscountType,
    this.defaultDiscountValue,
    this.isStockTracked = true,
    this.sortOrder = 0,
    this.isComplimentary = false,
    this.hasInventoryLink = false,
    this.inventories,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    // Helper to parse value that could be String or num to double
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    // Helper to parse value that could be String or num to int
    int parseInt(dynamic value, [int defaultValue = 0]) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) {
        return int.tryParse(value) ??
            double.tryParse(value)?.toInt() ??
            defaultValue;
      }
      return defaultValue;
    }

    // Helper to parse bool
    bool parseBool(dynamic value, [bool defaultValue = false]) {
      if (value == null) return defaultValue;
      if (value is bool) return value;
      if (value is int) return value == 1;
      if (value is String) return value.toLowerCase() == 'true' || value == '1';
      return defaultValue;
    }

    return MenuItemModel(
      id: parseInt(json['id']),
      name: json['name'] as String,
      description: json['description'] as String?,
      // Map sellingPrice to price, fallback to price
      price: parseDouble(json['sellingPrice'] ?? json['price']) ?? 0.0,
      costPrice: parseDouble(json['costPrice'] ?? json['cost_price']) ?? 0.0,
      categoryId: parseInt(json['categoryId'] ?? json['category_id']),
      categoryName:
          json['Category']?['name'] as String? ??
          json['category_name'] as String?,
      // Map imageUrl to image, fallback to image
      image: json['imageUrl'] as String? ?? json['image'] as String?,
      isAvailable: parseBool(json['isAvailable'] ?? json['is_available'], true),
      stock: parseInt(json['stock']),
      lowStockThreshold:
          parseDouble(
            json['lowStockThreshold'] ?? json['low_stock_threshold'],
          ) ??
          0.0,
      sku: json['sku'] as String?,
      unitId: json['unitId'] as int? ?? json['unit_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      modifierGroups: json['ModifierGroups'] != null
          ? (json['ModifierGroups'] as List)
                .map((e) => ModifierGroup.fromJson(e))
                .toList()
          : null,
      taxRate: parseDouble(json['taxRate'] ?? json['tax_rate']),
      serviceRate: parseDouble(json['serviceRate'] ?? json['service_rate']),
      defaultDiscountType:
          json['defaultDiscountType'] as String? ??
          json['default_discount_type'] as String?,
      defaultDiscountValue: parseDouble(
        json['defaultDiscountValue'] ?? json['default_discount_value'],
      ),
      isStockTracked: parseBool(
        json['isStockTracked'] ?? json['is_stock_tracked'],
        true,
      ),
      sortOrder: parseInt(json['sortOrder'] ?? json['sort_order']),
      isComplimentary: parseBool(
        json['isComplimentary'] ?? json['is_complimentary'],
      ),
      hasInventoryLink: parseBool(
        json['hasInventoryLink'] ?? json['has_inventory_link'],
      ),
      inventories: json['Inventories'] != null
          ? (json['Inventories'] as List)
                .map((e) => ItemInventory.fromJson(e))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sellingPrice': price,
      'costPrice': costPrice,
      'categoryId': categoryId,
      'category_name': categoryName,
      'imageUrl': image,
      'isAvailable': isAvailable,
      'stock': stock,
      'lowStockThreshold': lowStockThreshold,
      'sku': sku,
      'unitId': unitId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'ModifierGroups': modifierGroups?.map((e) => e.toJson()).toList(),
      'taxRate': taxRate,
      'serviceRate': serviceRate,
      'defaultDiscountType': defaultDiscountType,
      'defaultDiscountValue': defaultDiscountValue,
      'isStockTracked': isStockTracked,
      'sortOrder': sortOrder,
      'isComplimentary': isComplimentary,
      'hasInventoryLink': hasInventoryLink,
      'Inventories': inventories?.map((e) => e.toJson()).toList(),
    };
  }

  MenuItemModel copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    double? costPrice,
    int? categoryId,
    String? categoryName,
    String? image,
    bool? isAvailable,
    int? stock,
    double? lowStockThreshold,
    String? sku,
    int? unitId,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ModifierGroup>? modifierGroups,
    double? taxRate,
    double? serviceRate,
    String? defaultDiscountType,
    double? defaultDiscountValue,
    bool? isStockTracked,
    int? sortOrder,
    bool? isComplimentary,
    bool? hasInventoryLink,
    List<ItemInventory>? inventories,
  }) {
    return MenuItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      image: image ?? this.image,
      isAvailable: isAvailable ?? this.isAvailable,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      sku: sku ?? this.sku,
      unitId: unitId ?? this.unitId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      modifierGroups: modifierGroups ?? this.modifierGroups,
      taxRate: taxRate ?? this.taxRate,
      serviceRate: serviceRate ?? this.serviceRate,
      defaultDiscountType: defaultDiscountType ?? this.defaultDiscountType,
      defaultDiscountValue: defaultDiscountValue ?? this.defaultDiscountValue,
      isStockTracked: isStockTracked ?? this.isStockTracked,
      sortOrder: sortOrder ?? this.sortOrder,
      isComplimentary: isComplimentary ?? this.isComplimentary,
      hasInventoryLink: hasInventoryLink ?? this.hasInventoryLink,
      inventories: inventories ?? this.inventories,
    );
  }

  @override
  String toString() => 'MenuItemModel(id: $id, name: $name, price: $price)';
}
