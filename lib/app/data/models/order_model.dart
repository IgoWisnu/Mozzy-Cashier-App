import 'cart_item_model.dart';

/// Order status enumeration
enum OrderStatus { pending, processing, completed, cancelled }

/// Payment method enumeration
enum PaymentMethod { cash, card, qris, transfer }

/// Order model for transactions
class OrderModel {
  final int id;
  final String orderNumber;
  final int? userId;
  final String? customerName;
  final List<CartItemModel> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final double? amountPaid;
  final double? change;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    this.userId,
    this.customerName,
    required this.items,
    required this.subtotal,
    required this.tax,
    this.discount = 0,
    required this.total,
    this.amountPaid,
    this.change,
    required this.paymentMethod,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as int,
      orderNumber: json['order_number'] as String,
      userId: json['user_id'] as int?,
      customerName: json['customer_name'] as String?,
      items:
          (json['items'] as List<dynamic>?)?.map((e) {
            // Manually map or use a compatible helper if CartItemModel structure differs
            // Assuming basic fields provided by API:
            return CartItemModel(
              cartItemId:
                  e['id']?.toString() ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              itemId: e['item_id'] ?? 0,
              name: e['item_name'] ?? 'Unknown Item',
              quantity: e['quantity'] ?? 1,
              basePrice: (e['price'] as num?)?.toDouble() ?? 0.0,
              // Map other fields as necessary from order detail API response
              // This is a simplified mapping to get it compiling
            );
          }).toList() ??
          [],
      subtotal: (json['subtotal'] as num).toDouble(),
      tax: (json['tax'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num?)?.toDouble(),
      change: (json['change'] as num?)?.toDouble(),
      paymentMethod: _parsePaymentMethod(json['payment_method'] as String?),
      status: _parseOrderStatus(json['status'] as String?),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'user_id': userId,
      'customer_name': customerName,
      // Simplify item serialization for order creation payload if needed
      'items': items
          .map(
            (e) => {
              'item_id': e.itemId,
              'quantity': e.quantity,
              'notes': e.notes,
              // Add modifiers etc if needed for payload
            },
          )
          .toList(),
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'total': total,
      'amount_paid': amountPaid,
      'change': change,
      'payment_method': paymentMethod.name,
      'status': status.name,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static PaymentMethod _parsePaymentMethod(String? method) {
    switch (method?.toLowerCase()) {
      case 'cash':
        return PaymentMethod.cash;
      case 'card':
        return PaymentMethod.card;
      case 'qris':
        return PaymentMethod.qris;
      case 'transfer':
        return PaymentMethod.transfer;
      default:
        return PaymentMethod.cash;
    }
  }

  static OrderStatus _parseOrderStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'processing':
        return OrderStatus.processing;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  OrderModel copyWith({
    int? id,
    String? orderNumber,
    int? userId,
    String? customerName,
    List<CartItemModel>? items,
    double? subtotal,
    double? tax,
    double? discount,
    double? total,
    double? amountPaid,
    double? change,
    PaymentMethod? paymentMethod,
    OrderStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      amountPaid: amountPaid ?? this.amountPaid,
      change: change ?? this.change,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'OrderModel(id: $id, orderNumber: $orderNumber, total: $total, status: $status)';
}
