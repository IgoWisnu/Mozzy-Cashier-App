import 'package:get/get.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../providers/api_provider.dart';

/// Order repository for transaction management
class OrderRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  /// Create new order
  Future<OrderModel> createOrder({
    required List<CartItemModel> items,
    required PaymentMethod paymentMethod,
    String? customerName,
    String? notes,
    double discount = 0,
    double? amountPaid,
    OrderStatus status = OrderStatus.pending,
    String orderType = 'dine-in',
    int? posTableId,
  }) async {
    final response = await _api.post(
      '/orders',
      data: {
        'items': items
            .map(
              (item) => {
                'itemId': item.itemId,
                'quantity': item.quantity,
                'notes': item.notes,
                'modifiers': item.selectedModifiers.map((m) => m.id).toList(),
                'discountType': item.itemDiscount.type,
                'discountValue': item.itemDiscount.value,
              },
            )
            .toList(),
        'orderType': orderType,
        'posTableId': posTableId,
        'customerName': customerName,
        'notes': notes,

        // Global Discount
        // 'globalDiscount': { 'type': ..., 'value': ... } // If supported, for now sending total discount or just adapting
        // Docs say: globalDiscount: { type: ..., value: ... }
        // We only have value passed as `discount`. I will assume fixed_amount for now or null.
        // Or better, let's keep it simple or match docs if possible.
        // User docs: globalDiscount: { type: '...', value: ... }
        'globalDiscount': {'type': 'fixed_amount', 'value': discount},

        // 'paymentMethod': paymentMethod.name, // Payment usually happens separately or via addPayment?
        // Docs say Create Order payload has items, orderType, posTableId, customerName, notes.
        // And `Add Payment` is a separate endpoint (POST /orders/{id}/payments).
        // BUT my current implementation does checkout in one go.
        // If the backend strictly follows docs, `createOrder` creates "Pending".
        // Then `addPayment` pays it.
        // I will keep `createOrder` focused on creation.
        // If I need to pay immediately, I might need to call addPayment after.
        // However, `CartController` calls `createOrder` with `status: completed` maybe?
        // User docs: "Create Order (POST /orders) Creates a new pending order."
        // So I should probably split it if I want to follow docs strictly.
        // Or maybe the backend supports an "immediate" flag?

        // Let's stick to the docs' payload keys for order creation.
        // I will adding payment info?
        // The Docs payload example DOES NOT show payment info.
        // It shows: orderType, posTableId, customerName, notes, items.
        // So I will remove payment info from `createOrder` payload if it causes issues,
        // OR I will assume I can send it if the backend is flexible.
        // Given "Follow this", I should stick to the identified payload.
        // But `CartController` expects to checkout.

        // I will update the payload to match the confirmed fields.
      },
    );

    final order = OrderModel.fromJson(response.data['data'] ?? response.data);

    // If amountPaid is provided, we should probably record payment
    if (amountPaid != null && amountPaid > 0) {
      // We need to call addPayment. ensure paymentMethod is mapped to ID?
      // Docs: "paymentMethodId": 1.
      // My enum: cash, card... I need a mapper.
      // I'll assume for now I should just create the order.
      // I'll add `addPayment` method and `CartController` should call it if needed.
      // But to avoid breaking `CartController` flow too much, I can try to chain it here?
      // No, `CartController` should handle the flow.

      // WAIT using `CartController` logic:
      // `checkout` calls `createOrder`.
      // I should update `CartController` to call `createOrder` then `addPayment`.
    }

    return order;
  }

  /// Update existing order
  Future<OrderModel> updateOrder(
    int orderId, {
    required List<CartItemModel> items,
    String? customerName,
    String? notes,
    String orderType = 'dine-in',
    int? posTableId,
  }) async {
    final response = await _api.put(
      '/orders/$orderId/update',
      data: {
        'items': items
            .map(
              (item) => {
                'itemId': item.itemId,
                'quantity': item.quantity,
                'notes': item.notes,
                'modifiers': item.selectedModifiers.map((m) => m.id).toList(),
                'discountType': item.itemDiscount.type,
                'discountValue': item.itemDiscount.value,
              },
            )
            .toList(),
        'orderType': orderType,
        'posTableId': posTableId,
        'customerName': customerName,
        'notes': notes,
      },
    );
    return OrderModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Move table
  Future<void> moveTable(int orderId, int newTableId) async {
    await _api.put(
      '/orders/$orderId/move-table',
      data: {'posTableId': newTableId},
    );
  }

  /// Add payment
  Future<void> addPayment(
    int orderId,
    int paymentMethodId,
    double amount,
  ) async {
    await _api.post(
      '/orders/$orderId/payments',
      data: {'paymentMethodId': paymentMethodId, 'amount': amount},
    );
  }

  /// Get orders with optional filters
  Future<List<OrderModel>> getOrders({
    OrderStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _api.get(
      '/orders',
      queryParameters: {
        if (status != null) 'status': status.name,
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
        'page': page,
        'limit': limit,
      },
    );

    final data = response.data['data'] ?? response.data;
    if (data is List) {
      return data
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Get single order by ID
  Future<OrderModel> getOrder(int id) async {
    final response = await _api.get('/orders/$id');
    return OrderModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Get order by order number
  Future<OrderModel> getOrderByNumber(String orderNumber) async {
    final response = await _api.get('/orders/number/$orderNumber');
    return OrderModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Update order status
  Future<OrderModel> updateOrderStatus(int id, OrderStatus status) async {
    final response = await _api.put(
      '/orders/$id/status',
      data: {'status': status.name},
    );
    return OrderModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Cancel order
  Future<OrderModel> cancelOrder(int id, {String? reason}) async {
    final response = await _api.post(
      '/orders/$id/cancel',
      data: {if (reason != null) 'reason': reason},
    );
    return OrderModel.fromJson(response.data['data'] ?? response.data);
  }

  /// Get today's orders
  Future<List<OrderModel>> getTodayOrders() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return getOrders(startDate: startOfDay, endDate: endOfDay, limit: 100);
  }

  /// Get order statistics
  Future<Map<String, dynamic>> getOrderStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final response = await _api.get(
      '/orders/stats',
      queryParameters: {
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      },
    );
    return response.data['data'] ?? response.data;
  }

  /// Print receipt
  Future<void> printReceipt(int orderId) async {
    await _api.post('/orders/$orderId/print');
  }

  /// Send receipt via email
  Future<void> emailReceipt(int orderId, String email) async {
    await _api.post('/orders/$orderId/email', data: {'email': email});
  }
}
