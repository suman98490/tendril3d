import '../../models/category_model.dart';

final List<Map<String, dynamic>> mockCategoryMaps = [
  {
    'id': 'toys',
    'name': 'Toys',
    'description': 'Fun and creative 3D printed toys for all ages',
    'imageUrl': 'https://images.unsplash.com/photo-1652769924992-db98763c7f33',
    'semanticLabel':
        'Brown 3D printed bear toy with wheels sitting next to colourful building blocks on white background',
    'tagline': 'Fun & Creative',
    'productCount': 8,
  },
  {
    'id': 'home-decor',
    'name': 'Home Decor',
    'description': 'Beautiful 3D printed home decoration pieces',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1c4cfdb5c-1772171081947.png',
    'semanticLabel':
        'White geometric 3D printed vase next to a small succulent plant on minimalist shelf',
    'tagline': 'Decorate Your Space',
    'productCount': 4,
  },
  {
    'id': 'gift-articles',
    'name': 'Gift Articles',
    'description': 'Unique 3D printed gifts for every occasion',
    'imageUrl': 'https://images.unsplash.com/photo-1576246927132-7fa0a0e30dfa',
    'semanticLabel':
        'Cream coloured decorative gift box with gold ribbon bow on wooden surface',
    'tagline': 'Perfect for Gifting',
    'productCount': 3,
  },
  {
    'id': '3d-miniatures',
    'name': '3D Miniatures',
    'description': 'Highly detailed miniatures for collectors and gamers',
    'imageUrl': 'https://images.unsplash.com/photo-1662559688913-9a19c10eacf4',
    'semanticLabel':
        'Detailed grey 3D printed knight warrior miniature figure holding sword on dark background',
    'tagline': 'For Collectors & Gamers',
    'productCount': 3,
  },
];

List<CategoryModel> get allMockCategories =>
    mockCategoryMaps.map(CategoryModel.fromMap).toList();
