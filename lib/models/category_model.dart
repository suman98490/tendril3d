class CategoryModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String semanticLabel;
  final String tagline;
  final int productCount;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.semanticLabel,
    required this.tagline,
    required this.productCount,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      imageUrl: map['imageUrl'] as String,
      semanticLabel: map['semanticLabel'] as String,
      tagline: map['tagline'] as String,
      productCount: map['productCount'] as int,
    );
  }
}
