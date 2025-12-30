/// Category model for menu organization
class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final int? parentId;
  final int sortOrder;
  final List<CategoryModel>? subCategories;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.parentId,
    this.sortOrder = 0,
    this.subCategories,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      parentId: json['parent_id'] as int?,
      sortOrder:
          (json['sortOrder'] ?? json['sort_order'] as num?)?.toInt() ?? 0,
      subCategories: json['subCategories'] != null
          ? (json['subCategories'] as List)
                .map((e) => CategoryModel.fromJson(e))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'parent_id': parentId,
      'sortOrder': sortOrder,
      'subCategories': subCategories?.map((e) => e.toJson()).toList(),
    };
  }
}
