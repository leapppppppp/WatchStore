class Watch {
  String id;
  String name;
  String brand;
  double price;
  String description;
  String image;
  int stock;

  Watch({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    this.description = '',
    this.image = '',
    required this.stock,
  });

  factory Watch.fromJson(Map<String, dynamic> json) {
    return Watch(
      id: json["_id"] ?? '',
      name: json["name"] ?? '',
      brand: json["brand"] ?? '',
      price: (json["price"] as num?)?.toDouble() ?? 0.0,
      description: json["description"] ?? '',
      image: json["image"] ?? '',
      stock: json["stock"] ?? 0,
    );
  }
}
