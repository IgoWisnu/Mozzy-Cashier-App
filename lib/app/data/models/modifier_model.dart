/// Modifier group model
class ModifierGroup {
  final int id;
  final String name;
  final String selectionType; // 'single' or 'multiple'
  final int? minSelection;
  final int? maxSelection;
  final List<Modifier> modifiers;

  ModifierGroup({
    required this.id,
    required this.name,
    required this.selectionType,
    this.minSelection,
    this.maxSelection,
    required this.modifiers,
  });

  factory ModifierGroup.fromJson(Map<String, dynamic> json) {
    return ModifierGroup(
      id: json['id'] as int,
      name: json['name'] as String,
      selectionType: json['selectionType'] as String,
      minSelection: json['minSelection'] as int?,
      maxSelection: json['maxSelection'] as int?,
      modifiers: (json['Modifiers'] as List<dynamic>)
          .map((e) => Modifier.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'selectionType': selectionType,
      'Modifiers': modifiers.map((e) => e.toJson()).toList(),
    };
  }
}

/// Modifier option model
class Modifier {
  final int id;
  final String name;
  final double price;

  Modifier({required this.id, required this.name, required this.price});

  factory Modifier.fromJson(Map<String, dynamic> json) {
    return Modifier(
      id: json['id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'price': price};
  }
}
