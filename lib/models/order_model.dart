class OrderItemModel {
  final int id;
  final int productVariantId;
  final String productName;
  final String size;
  final String? orderType;
  final int? poDurationDays;
  final int quantity;
  final double priceAtPurchase;
  final double subtotal;

  OrderItemModel({
    required this.id,
    required this.productVariantId,
    required this.productName,
    required this.size,
    this.orderType,
    this.poDurationDays,
    required this.quantity,
    required this.priceAtPurchase,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: int.parse(json['id'].toString()),
      productVariantId: int.parse(json['product_variant_id'].toString()),
      productName: (json['product_name'] ?? '') as String,
      size: (json['size'] ?? '') as String,
      orderType: json['order_type']?.toString(),
      poDurationDays: json['po_duration_days'] != null
          ? int.tryParse(json['po_duration_days'].toString())
          : null,
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : int.tryParse('${json['quantity']}') ?? 0,
      priceAtPurchase: (json['price_at_purchase'] is num)
          ? (json['price_at_purchase'] as num).toDouble()
          : double.tryParse('${json['price_at_purchase']}') ?? 0,
      subtotal: (json['subtotal'] is num)
          ? (json['subtotal'] as num).toDouble()
          : double.tryParse('${json['subtotal']}') ?? 0,
    );
  }
}

class OrderModel {
  final int id;
  final String orderCode;
  final int? userId;
  final String? userName;
  final String? userEmail;
  final double totalPrice;
  final String shippingAddress;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final String? trackingNumber;
  final DateTime? createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderCode,
    this.userId,
    this.userName,
    this.userEmail,
    required this.totalPrice,
    required this.shippingAddress,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    this.trackingNumber,
    this.createdAt,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
            .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
            .toList()
        : <OrderItemModel>[];

    DateTime? createdAt;
    if (json['created_at'] != null) {
      createdAt = DateTime.tryParse(json['created_at'].toString());
    }

    return OrderModel(
      id: int.parse(json['id'].toString()),
      orderCode: (json['order_code'] ?? '') as String,
      userId: json['user_id'] != null
          ? int.tryParse(json['user_id'].toString())
          : null,
      userName: json['name']?.toString(),
      userEmail: json['email']?.toString(),
      totalPrice: (json['total_price'] is num)
          ? (json['total_price'] as num).toDouble()
          : double.tryParse('${json['total_price']}') ?? 0,
      shippingAddress: (json['shipping_address'] ?? '') as String,
      status: (json['status'] ?? 'pending') as String,
      paymentStatus: (json['payment_status'] ?? 'pending') as String,
      paymentMethod: json['payment_method']?.toString(),
      trackingNumber: json['tracking_number']?.toString(),
      createdAt: createdAt,
      items: items,
    );
  }
}
