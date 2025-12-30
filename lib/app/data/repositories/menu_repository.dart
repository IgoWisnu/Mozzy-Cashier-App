import 'package:get/get.dart';
import '../models/menu_item_model.dart';
import '../models/category_model.dart';
import '../providers/api_provider.dart';

/// Menu repository for products and categories
class MenuRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  /// Get all menu items
  Future<List<MenuItemModel>> getMenuItems({
    int? categoryId,
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _api.get(
      '/items',
      queryParameters: {
        if (categoryId != null) 'categoryId': categoryId,
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
      },
    );

    final data = response.data['data'] ?? response.data;
    if (data is List) {
      return data
          .map((item) => MenuItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Get single menu item
  Future<MenuItemModel> getMenuItem(int id) async {
    final response = await _api.get('/items/$id');
    return MenuItemModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Get all categories
  Future<List<CategoryModel>> getCategories({
    bool withSubcategories = false,
  }) async {
    final response = await _api.get(
      '/categories',
      queryParameters: {if (withSubcategories) 'with_subcategories': true},
    );

    final data = response.data['data'] ?? response.data;
    if (data is List) {
      return data
          .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Get menu items by category
  Future<List<MenuItemModel>> getMenuItemsByCategory(int categoryId) async {
    return getMenuItems(categoryId: categoryId);
  }

  /// Search menu items
  Future<List<MenuItemModel>> searchMenuItems(String query) async {
    return getMenuItems(search: query);
  }

  /// Create menu item (admin)
  Future<MenuItemModel> createMenuItem({
    required String name,
    required double price,
    required int categoryId,
    String? description,
    String? image,
    String? sku,
    int stock = 0,
    bool isAvailable = true,
  }) async {
    final response = await _api.post(
      '/items',
      data: {
        'name': name,
        'price': price,
        'category_id': categoryId,
        if (description != null) 'description': description,
        if (image != null) 'image': image,
        if (sku != null) 'sku': sku,
        'stock': stock,
        'is_available': isAvailable,
      },
    );

    return MenuItemModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Update menu item (admin)
  Future<MenuItemModel> updateMenuItem(
    int id, {
    String? name,
    double? price,
    int? categoryId,
    String? description,
    String? image,
    String? sku,
    int? stock,
    bool? isAvailable,
  }) async {
    final response = await _api.put(
      '/items/$id',
      data: {
        if (name != null) 'name': name,
        if (price != null) 'price': price,
        if (categoryId != null) 'category_id': categoryId,
        if (description != null) 'description': description,
        if (image != null) 'image': image,
        if (sku != null) 'sku': sku,
        if (stock != null) 'stock': stock,
        if (isAvailable != null) 'is_available': isAvailable,
      },
    );

    return MenuItemModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Delete menu item (admin)
  Future<void> deleteMenuItem(int id) async {
    await _api.delete('/items/$id');
  }
}
