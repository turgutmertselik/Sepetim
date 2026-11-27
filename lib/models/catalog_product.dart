class CatalogProduct {
  final int id;
  final String name;
  final String category;
  final String unit;
  final double price;
  final String updatedAt;

  CatalogProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.price,
    required this.updatedAt,
  });

  factory CatalogProduct.fromJson(Map<String, dynamic> json, String updatedAt) {
    return CatalogProduct(
      id: json['id'] as int,
      name: json['name'] as String,
      category: json['category'] as String,
      unit: json['unit'] as String,
      price: (json['price'] as num).toDouble(),
      updatedAt: updatedAt,
    );
  }

  factory CatalogProduct.fromMap(Map<String, dynamic> map) {
    return CatalogProduct(
      id: map['id'] as int,
      name: map['name'] as String,
      category: map['category'] as String,
      unit: map['unit'] as String,
      price: (map['price'] as num).toDouble(),
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'price': price,
      'updated_at': updatedAt,
    };
  }
}