class Collection {
  final String id;
  final String name;
  final String subtitle;
  final int productCount;

  const Collection({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.productCount,
  });

  factory Collection.fromApi(Map<String, dynamic> json, {int productCount = 0}) {
    return Collection(
      id: json['id'].toString(),
      name: (json['name'] ?? '') as String,
      subtitle: (json['description'] ?? '') as String,
      productCount: productCount,
    );
  }
}
