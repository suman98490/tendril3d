import '../../models/product_model.dart';

final List<Map<String, dynamic>> mockProductMaps = [
  // TOYS
  {
    'itemId': 'TYS001',
    'itemName': 'Articulated Dragon',
    'description':
        'Flexible dragon toy with poseable joints. Each segment moves independently for realistic dragon poses. Perfect for kids and collectors alike.',
    'imageUrl': 'https://images.unsplash.com/photo-1733483363627-fcbd13ae1ebd',
    'semanticLabel':
        'Black articulated 3D printed dragon toy with detailed scales and poseable joints on white background',
    'dimensions': '12.5 x 6.8 x 6 cm',
    'material': 'PLA',
    'price': 1299.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  {
    'itemId': 'TYS002',
    'itemName': 'Flexi Octopus',
    'description':
        'Cute and flexible octopus toy for endless fun. Bendable tentacles and smooth texture. A favourite among children.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_19b93243e-1784015943591.png',
    'semanticLabel':
        'Blue 3D printed flexible octopus toy with round eyes and eight bendable tentacles',
    'dimensions': '10 x 10 x 6 cm',
    'material': 'PLA',
    'price': 699.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  {
    'itemId': 'TYS003',
    'itemName': 'Spinning Top',
    'description':
        'Classic spinning top toy with smooth balance. Precision-crafted for a long, stable spin. Great for all ages.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_10a4055a0-1767886111372.png',
    'semanticLabel':
        'Brown and gold 3D printed spinning top toy with metallic tip on white surface',
    'dimensions': '5.5 x 5.5 cm',
    'material': 'PLA',
    'price': 249.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  {
    'itemId': 'TYS004',
    'itemName': 'Push & Go Car',
    'description':
        'Durable push and go car for exciting races. Smooth wheels and sturdy body for rough play.',
    'imageUrl': 'https://images.unsplash.com/photo-1728029008022-6819db4a8bd2',
    'semanticLabel':
        'Dark blue 3D printed push and go toy car with realistic wheel details',
    'dimensions': '8 x 6 x 6 cm',
    'material': 'ABS',
    'price': 299.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  {
    'itemId': 'TYS005',
    'itemName': 'Puzzle Cube',
    'description':
        'Brain teasing puzzle cube to challenge your mind. Smooth rotation and vibrant colours.',
    'imageUrl': 'https://images.unsplash.com/photo-1540835486288-70a48acc5526',
    'semanticLabel':
        'Colourful 3D printed puzzle cube with red, blue, yellow, and green faces',
    'dimensions': '5.5 x 5.5 x 5.5 cm',
    'material': 'PLA',
    'price': 399.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  {
    'itemId': 'TYS006',
    'itemName': 'Dino Figure',
    'description':
        'Awesome dinosaur figure for play and display. Detailed texture and realistic proportions.',
    'imageUrl': 'https://images.unsplash.com/photo-1544123825-c2256c074135',
    'semanticLabel':
        'Green 3D printed tyrannosaurus rex dinosaur figure with detailed scales and open jaw',
    'dimensions': '15 x 6 x 8 cm',
    'material': 'PLA',
    'price': 499.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  {
    'itemId': 'TYS007',
    'itemName': 'Rocket Toy',
    'description':
        'Fun rocket toy for imaginative play. Bright colours and smooth finish.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1da84441e-1772093385407.png',
    'semanticLabel':
        'Red and white 3D printed rocket toy with blue window detail and yellow fins',
    'dimensions': '8 x 8 x 15 cm',
    'material': 'PLA',
    'price': 349.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  {
    'itemId': 'TYS008',
    'itemName': 'Fidget Spinner',
    'description':
        'High-quality spinner for relaxation and focus. Smooth bearing for long spin time.',
    'imageUrl': 'https://images.unsplash.com/photo-1625842543470-8a49454e6e7d',
    'semanticLabel':
        'Dark grey 3D printed three-blade fidget spinner with smooth circular bearing in centre',
    'dimensions': '7 x 7 x 1.5 cm',
    'material': 'ABS',
    'price': 199.0,
    'categoryId': 'toys',
    'categoryName': 'Toys',
    'isAvailable': true,
  },
  // HOME DECOR
  {
    'itemId': 'HD001',
    'itemName': 'Geometric Vase',
    'description':
        'Modern geometric vase with intricate lattice design. Perfect centrepiece for any room.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_148f63a43-1772171082500.png',
    'semanticLabel':
        'Black 3D printed geometric vase with diamond lattice pattern on white background',
    'dimensions': '12 x 12 x 25 cm',
    'material': 'PLA',
    'price': 899.0,
    'categoryId': 'home-decor',
    'categoryName': 'Home Decor',
    'isAvailable': true,
  },
  {
    'itemId': 'HD002',
    'itemName': 'Geometric Planter',
    'description':
        'Stylish geometric planter for succulents and small plants. Drainage hole included.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1f3b2c44b-1772335850672.png',
    'semanticLabel':
        'White geometric 3D printed planter pot with faceted diamond shape holding a green succulent plant',
    'dimensions': '10 x 10 x 9 cm',
    'material': 'PLA',
    'price': 599.0,
    'categoryId': 'home-decor',
    'categoryName': 'Home Decor',
    'isAvailable': true,
  },
  {
    'itemId': 'HD003',
    'itemName': 'Wall Art Panel',
    'description':
        'Decorative wall art panel with Mandala design. Lightweight and easy to mount.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_102846919-1772171083319.png',
    'semanticLabel':
        'White 3D printed circular mandala wall art panel with intricate geometric floral patterns',
    'dimensions': '30 x 30 x 0.5 cm',
    'material': 'PLA',
    'price': 1299.0,
    'categoryId': 'home-decor',
    'categoryName': 'Home Decor',
    'isAvailable': true,
  },
  {
    'itemId': 'HD004',
    'itemName': 'Desk Organiser',
    'description':
        'Modular desk organiser with compartments for pens, cards, and accessories.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1d1f9b3ce-1764893132209.png',
    'semanticLabel':
        'Grey 3D printed modular desk organiser with multiple compartments for stationery',
    'dimensions': '20 x 12 x 8 cm',
    'material': 'PETG',
    'price': 749.0,
    'categoryId': 'home-decor',
    'categoryName': 'Home Decor',
    'isAvailable': true,
  },
  // GIFT ARTICLES
  {
    'itemId': 'GA001',
    'itemName': 'Spiral Fidget Toy',
    'description':
        'Elegant spiral fidget toy in vibrant purple and blue. A unique gift for all ages.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_13b47e185-1786971875752.png',
    'semanticLabel':
        'Purple and blue 3D printed spiral fidget toy with smooth layered coil design',
    'dimensions': '6 x 6 x 6 cm',
    'material': 'PLA',
    'price': 399.0,
    'categoryId': 'gift-articles',
    'categoryName': 'Gift Articles',
    'isAvailable': true,
  },
  {
    'itemId': 'GA002',
    'itemName': 'Personalised Keychain',
    'description':
        'Custom 3D printed keychain with your name or message. Durable and lightweight.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1dc59e3db-1772093317345.png',
    'semanticLabel':
        'Silver 3D printed personalised keychain with embossed name lettering on metal ring',
    'dimensions': '5 x 2 x 0.5 cm',
    'material': 'PLA',
    'price': 149.0,
    'categoryId': 'gift-articles',
    'categoryName': 'Gift Articles',
    'isAvailable': true,
  },
  {
    'itemId': 'GA003',
    'itemName': 'Gift Box Set',
    'description':
        'Premium 3D printed gift box with geometric lid. Perfect for small gifts and jewellery.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1c89978f3-1772730445877.png',
    'semanticLabel':
        'Cream coloured 3D printed decorative gift box with geometric patterned lid and golden bow',
    'dimensions': '10 x 10 x 6 cm',
    'material': 'PLA',
    'price': 549.0,
    'categoryId': 'gift-articles',
    'categoryName': 'Gift Articles',
    'isAvailable': true,
  },
  // 3D MINIATURES
  {
    'itemId': 'MIN001',
    'itemName': 'Knight Warrior',
    'description':
        'Detailed knight warrior miniature for tabletop gaming and display. Highly detailed armour and sword.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1ca1f7673-1772849554053.png',
    'semanticLabel':
        'Grey 3D printed knight warrior miniature figure in full armour holding sword and shield on circular base',
    'dimensions': '3 x 3 x 7 cm',
    'material': 'Resin',
    'price': 349.0,
    'categoryId': '3d-miniatures',
    'categoryName': '3D Miniatures',
    'isAvailable': true,
  },
  {
    'itemId': 'MIN002',
    'itemName': 'Dragon Miniature',
    'description':
        'Epic dragon miniature with wingspan detail. For tabletop RPG and collectors.',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_16f3bbc03-1772132599828.png',
    'semanticLabel':
        'Dark grey 3D printed dragon miniature with spread wings and detailed scale texture on rocky base',
    'dimensions': '8 x 6 x 5 cm',
    'material': 'Resin',
    'price': 599.0,
    'categoryId': '3d-miniatures',
    'categoryName': '3D Miniatures',
    'isAvailable': true,
  },
  {
    'itemId': 'MIN003',
    'itemName': 'Wizard Figure',
    'description':
        'Mystical wizard miniature with staff and robes. Perfect for D&D campaigns.',
    'imageUrl': 'https://images.unsplash.com/photo-1591118731288-dcd2430881fb',
    'semanticLabel':
        'White 3D printed wizard miniature figure in flowing robes holding a tall magical staff',
    'dimensions': '2.5 x 2.5 x 7.5 cm',
    'material': 'Resin',
    'price': 299.0,
    'categoryId': '3d-miniatures',
    'categoryName': '3D Miniatures',
    'isAvailable': true,
  },
];

List<ProductModel> get allMockProducts =>
    mockProductMaps.map(ProductModel.fromMap).toList();

List<ProductModel> getProductsByCategory(String categoryId) =>
    allMockProducts.where((p) => p.categoryId == categoryId).toList();

ProductModel? getProductById(String itemId) {
  try {
    return allMockProducts.firstWhere((p) => p.itemId == itemId);
  } catch (_) {
    return null;
  }
}

List<ProductModel> get popularProducts => allMockProducts.take(6).toList();
