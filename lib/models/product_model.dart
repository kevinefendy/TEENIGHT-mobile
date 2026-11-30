class ProductModel {
  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.isReadyStock = false,
    this.isPreOrder = false,
  });

  final dynamic id;
  final String name;
  final double price;
  final String? imageUrl;
  final bool isReadyStock;
  final bool isPreOrder;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final orderType = json['order_type']?.toString();
    return ProductModel(
      id: json['id'],
      name: json['name']?.toString() ?? '',
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse('${json['price']}') ?? 0,
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      isReadyStock: json['is_ready_stock'] == true || orderType == 'ready_stock',
      isPreOrder: json['is_pre_order'] == true || orderType == 'pre_order',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'image_url': imageUrl,
        'is_ready_stock': isReadyStock,
        'is_pre_order': isPreOrder,
      };
}
