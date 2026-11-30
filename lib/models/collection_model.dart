class CollectionModel {
  final int id;
  final String name;
  final String? description;

  CollectionModel({
    required this.id,
    required this.name,
    this.description,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) {
    return CollectionModel(
      id: int.parse(json['id'].toString()),
      name: (json['name'] ?? '') as String,
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
      };
}
