class ProductVariantModel {
  final int id;
  final int productId;
  final String size; // 'S', 'M', 'L', 'XL'
  final int stock;

  ProductVariantModel({
    required this.id,
    required this.productId,
    required this.size,
    required this.stock,
  });

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      id: int.parse(json['id'].toString()),
      productId: int.parse(json['product_id'].toString()),
      size: (json['size'] ?? '') as String,
      stock: (json['stock'] is num)
          ? (json['stock'] as num).toInt()
          : int.tryParse('${json['stock']}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'size': size,
        'stock': stock,
      };
}
