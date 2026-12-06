import '../utils/json_number.dart';

enum ProductType { readyStock, preOrder }

class ProductVariant {
  final String id;
  final String size;
  final int stock;

  const ProductVariant({required this.id, required this.size, required this.stock});

  factory ProductVariant.fromApi(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id']?.toString() ?? '',
      size: (json['size'] ?? '').toString(),
      stock: asInt(json['stock']),
    );
  }
}

class Product {
  final String id;
  final String name;
  final int price;
  final String collectionName;
  final String collectionId;
  final ProductType type;
  final String description;
  final List<String> sizes;
  final List<String> unavailableSizes;
  final int stock;
  final int? poDays;
  final String category;
  final String? imageUrl;
  final List<ProductVariant> variants;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.collectionName,
    required this.collectionId,
    required this.type,
    required this.description,
    required this.sizes,
    this.unavailableSizes = const [],
    this.stock = 0,
    this.poDays,
    required this.category,
    this.imageUrl,
    this.variants = const [],
  });

  bool get isReadyStock => type == ProductType.readyStock;
  bool get isPreOrder => type == ProductType.preOrder;

  factory Product.fromApi(Map<String, dynamic> json, {List<String> sizes = const [], List<String> unavailableSizes = const [], int stock = 0, List<ProductVariant> variants = const []}) {
    final orderType = (json['order_type'] ?? 'ready_stock').toString();
    final type = orderType == 'pre_order' ? ProductType.preOrder : ProductType.readyStock;
    return Product(
      id: json['id'].toString(),
      name: (json['name'] ?? '') as String,
      price: asInt(json['price']),
      collectionName: (json['collection_name'] ?? 'Koleksi').toString(),
      collectionId: json['collection_id']?.toString() ?? '',
      type: type,
      description: (json['description'] ?? '') as String,
      sizes: sizes,
      unavailableSizes: unavailableSizes,
      stock: stock,
      poDays: asNullableInt(json['po_duration_days']),
      category: (json['collection_name'] ?? 'Lainnya').toString(),
      imageUrl: json['image_url'] as String?,
      variants: variants,
    );
  }
}
