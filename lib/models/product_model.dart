class ProductModel {
  final int id;
  final int? collectionId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final String orderType; // 'ready_stock' | 'pre_order'
  final int? poDurationDays;
  final String? collectionName;

  ProductModel({
    required this.id,
    this.collectionId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    required this.orderType,
    this.poDurationDays,
    this.collectionName,
  });

  bool get isReadyStock => orderType == 'ready_stock';
  bool get isPreOrder => orderType == 'pre_order';

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: int.parse(json['id'].toString()),
      collectionId: json['collection_id'] != null
          ? int.parse(json['collection_id'].toString())
          : null,
      name: (json['name'] ?? '') as String,
      description: json['description']?.toString(),
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse('${json['price']}') ?? 0,
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      orderType: (json['order_type'] ?? 'ready_stock') as String,
      poDurationDays: json['po_duration_days'] != null
          ? int.parse(json['po_duration_days'].toString())
          : null,
      collectionName: json['collection_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'collection_id': collectionId,
        'name': name,
        'description': description,
        'price': price,
        'image_url': imageUrl,
        'order_type': orderType,
        'po_duration_days': poDurationDays,
        'collection_name': collectionName,
      };
}
