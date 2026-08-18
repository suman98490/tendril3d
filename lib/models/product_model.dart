class ProductModel {
  final String itemId;
  final String itemName;
  final String description;
  final String imageUrl;
  final String semanticLabel;
  final String dimensions;
  final String material;
  final double price;
  final String categoryId;
  final String categoryName;
  final bool isAvailable;

  const ProductModel({
    required this.itemId,
    required this.itemName,
    required this.description,
    required this.imageUrl,
    required this.semanticLabel,
    required this.dimensions,
    required this.material,
    required this.price,
    required this.categoryId,
    required this.categoryName,
    this.isAvailable = true,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      itemId: map['itemId'] as String,
      itemName: map['itemName'] as String,
      description: map['description'] as String,
      imageUrl: map['imageUrl'] as String,
      semanticLabel: map['semanticLabel'] as String,
      dimensions: map['dimensions'] as String,
      material: map['material'] as String,
      price: (map['price'] as num).toDouble(),
      categoryId: map['categoryId'] as String,
      categoryName: map['categoryName'] as String,
      isAvailable: map['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'description': description,
      'imageUrl': imageUrl,
      'semanticLabel': semanticLabel,
      'dimensions': dimensions,
      'material': material,
      'price': price,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'isAvailable': isAvailable,
    };
  }
}
