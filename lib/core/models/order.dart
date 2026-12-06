import '../utils/json_number.dart';
import '../widgets/status_badge.dart';

class OrderItem {
  final String productId;
  final String name;
  final String size;
  final int qty;
  final int price;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.size,
    required this.qty,
    required this.price,
  });

  int get total => price * qty;

  factory OrderItem.fromApi(Map<String, dynamic> json) {
    final qty = asInt(json['quantity']);
    final price = asInt(json['price_at_purchase'] ?? json['price']);
    return OrderItem(
      productId: json['product_variant_id']?.toString() ?? '',
      name: (json['product_name'] ?? '') as String,
      size: (json['size'] ?? '-') as String,
      qty: qty,
      price: price,
    );
  }
}

class Order {
  final String id;
  final String orderCode;
  final String date;
  final BadgeType status;
  final String rawStatus;
  final String paymentStatus;
  final List<OrderItem> items;
  final int shippingCost;
  final int discount;
  final String paymentMethod;
  final String address;
  final String? trackingNumber;
  final int? totalOverride;

  const Order({
    required this.id,
    required this.date,
    required this.status,
    required this.items,
    required this.shippingCost,
    required this.discount,
    required this.paymentMethod,
    required this.address,
    this.orderCode = '',
    this.rawStatus = '',
    this.paymentStatus = '',
    this.trackingNumber,
    this.totalOverride,
  });

  int get subtotal => items.fold(0, (s, i) => s + i.total);
  int get total => totalOverride ?? (subtotal + shippingCost - discount);
  int get itemCount => items.fold(0, (s, i) => s + i.qty);

  factory Order.fromApi(Map<String, dynamic> json) {
    final status = (json['status'] ?? '').toString();
    final paymentStatus = (json['payment_status'] ?? '').toString();
    final badge = _mapStatus(status, paymentStatus);
    final createdAt = json['created_at']?.toString();
    final date = _formatDate(createdAt);
    final itemsRaw = json['items'];
    final items = itemsRaw is List ? itemsRaw.whereType<Map<String, dynamic>>().map(OrderItem.fromApi).toList() : const <OrderItem>[];
    final total = asInt(json['total_price']);
    return Order(
      id: json['id']?.toString() ?? '',
      orderCode: (json['order_code'] ?? json['id']?.toString() ?? '') as String,
      date: date,
      status: badge,
      rawStatus: status,
      paymentStatus: paymentStatus,
      items: items,
      shippingCost: 0,
      discount: 0,
      paymentMethod: (json['payment_method'] ?? '-').toString(),
      address: (json['shipping_address'] ?? '-').toString(),
      trackingNumber: json['tracking_number']?.toString(),
      totalOverride: total,
    );
  }

  static BadgeType _mapStatus(String status, String paymentStatus) {
    if (status == 'cancelled' || paymentStatus == 'expired' || paymentStatus == 'failed' || paymentStatus == 'cancelled') {
      return BadgeType.dibatalkan;
    }
    if (status == 'completed') return BadgeType.selesai;
    if (status == 'shipped') return BadgeType.dikirim;
    if (status == 'paid' || paymentStatus == 'paid') return BadgeType.dibayar;
    return BadgeType.menungguBayar;
  }

  static String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    const months = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    final local = dt.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }
}
