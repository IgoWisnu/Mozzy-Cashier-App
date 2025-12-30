/// Unit model for inventory items
class InventoryUnit {
  final String name;
  final String abbreviation;

  InventoryUnit({required this.name, required this.abbreviation});

  factory InventoryUnit.fromJson(Map<String, dynamic> json) {
    return InventoryUnit(
      name: json['name'] as String? ?? '',
      abbreviation: json['abbreviation'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'abbreviation': abbreviation};
  }
}

/// Inventory item linked to a menu item (ingredient)
class ItemInventory {
  final int id;
  final String name;
  final double stock;
  final double costPerUnit;
  final double minStockAlert;
  final double quantityNeeded;
  final InventoryUnit? unit;

  ItemInventory({
    required this.id,
    required this.name,
    required this.stock,
    required this.costPerUnit,
    required this.minStockAlert,
    required this.quantityNeeded,
    this.unit,
  });

  factory ItemInventory.fromJson(Map<String, dynamic> json) {
    // Helper to parse value that could be String or num to double
    double parseDouble(dynamic value, [double defaultValue = 0.0]) {
      if (value == null) return defaultValue;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    return ItemInventory(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      stock: parseDouble(json['stock']),
      costPerUnit: parseDouble(json['costPerUnit'] ?? json['cost_per_unit']),
      minStockAlert: parseDouble(
        json['minStockAlert'] ?? json['min_stock_alert'],
      ),
      quantityNeeded: parseDouble(
        json['ItemIngredient']?['quantityNeeded'] ??
            json['ItemIngredient']?['quantity_needed'] ??
            json['quantityNeeded'] ??
            0,
      ),
      unit: json['Unit'] != null ? InventoryUnit.fromJson(json['Unit']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stock': stock,
      'costPerUnit': costPerUnit,
      'minStockAlert': minStockAlert,
      'quantityNeeded': quantityNeeded,
      'Unit': unit?.toJson(),
    };
  }
}
