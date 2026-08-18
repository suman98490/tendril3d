import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../data/mock/mock_products.dart';
import '../../models/product_model.dart';
import '../../state/cart_state.dart';
import '../../widgets/product_card_widget.dart';
import '../../widgets/tendril_app_bar.dart';
import '../../widgets/tendril_footer.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // TODO: Replace with Riverpod/Bloc for production
  int _quantity = 1;
  bool _isFavourite = false;
  final int _selectedImageIndex = 0;

  ProductModel? get _product => getProductById(widget.productId);

  @override
  Widget build(BuildContext context) {
    final product = _product;
    if (product == null) {
      return Scaffold(
        appBar: const TendrilAppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    final isWide = MediaQuery.of(context).size.width >= 900;
    final related = getProductsByCategory(
      product.categoryId,
    ).where((p) => p.itemId != product.itemId).take(4).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: const TendrilAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Breadcrumb
            Container(
              color: AppTheme.surfaceLight,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.homeScreen),
                    child: CustomIconWidget(
                      iconName: 'home',
                      color: const Color(0xFF666666),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => context.push(
                      AppRoutes.categoryProductListingScreen,
                      extra: product.categoryId,
                    ),
                    child: Text(
                      product.categoryName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    product.itemName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),

            // Main product detail
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 24,
              ),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _ProductImageSection(product: product),
                        ),
                        const SizedBox(width: 40),
                        Expanded(
                          flex: 5,
                          child: _ProductInfoSection(
                            product: product,
                            quantity: _quantity,
                            isFavourite: _isFavourite,
                            onQuantityDecrement: () => setState(() {
                              if (_quantity > 1) _quantity--;
                            }),
                            onQuantityIncrement: () =>
                                setState(() => _quantity++),
                            onFavouriteToggle: () =>
                                setState(() => _isFavourite = !_isFavourite),
                            onAddToCart: _addToCart,
                            onBuyNow: _buyNow,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _ProductImageSection(product: product),
                        const SizedBox(height: 20),
                        _ProductInfoSection(
                          product: product,
                          quantity: _quantity,
                          isFavourite: _isFavourite,
                          onQuantityDecrement: () => setState(() {
                            if (_quantity > 1) _quantity--;
                          }),
                          onQuantityIncrement: () =>
                              setState(() => _quantity++),
                          onFavouriteToggle: () =>
                              setState(() => _isFavourite = !_isFavourite),
                          onAddToCart: _addToCart,
                          onBuyNow: _buyNow,
                        ),
                      ],
                    ),
            ),

            // Related products
            if (related.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Related Products',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 4 : 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.62,
                      ),
                      itemCount: related.length,
                      itemBuilder: (context, index) =>
                          ProductCardWidget(product: related[index]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],

            const TendrilFooter(),
          ],
        ),
      ),
    );
  }

  void _addToCart() {
    final product = _product;
    if (product == null) return;
    CartState().addProduct(product, quantity: _quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.itemName} added to cart'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'View Cart',
          textColor: Colors.white,
          onPressed: () => context.push(AppRoutes.cartScreen),
        ),
      ),
    );
  }

  void _buyNow() {
    final product = _product;
    if (product == null) return;
    CartState().addProduct(product, quantity: _quantity);
    context.push(AppRoutes.cartScreen);
  }
}

class _ProductImageSection extends StatefulWidget {
  final ProductModel product;
  const _ProductImageSection({required this.product});

  @override
  State<_ProductImageSection> createState() => _ProductImageSectionState();
}

class _ProductImageSectionState extends State<_ProductImageSection> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight),
          ),
          padding: const EdgeInsets.all(24),
          child: AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomImageWidget(
                imageUrl: widget.product.imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                semanticLabel: widget.product.semanticLabel,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Thumbnail row
        Row(
          children: List.generate(
            3,
            (i) => GestureDetector(
              onTap: () => setState(() => _selectedIndex = i),
              child: Container(
                width: 72,
                height: 72,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedIndex == i
                        ? AppTheme.primary
                        : AppTheme.borderLight,
                    width: _selectedIndex == i ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: CustomImageWidget(
                    imageUrl: widget.product.imageUrl,
                    width: 72,
                    height: 72,
                    fit: BoxFit.contain,
                    semanticLabel: widget.product.semanticLabel,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductInfoSection extends StatelessWidget {
  final ProductModel product;
  final int quantity;
  final bool isFavourite;
  final VoidCallback onQuantityDecrement;
  final VoidCallback onQuantityIncrement;
  final VoidCallback onFavouriteToggle;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const _ProductInfoSection({
    required this.product,
    required this.quantity,
    required this.isFavourite,
    required this.onQuantityDecrement,
    required this.onQuantityIncrement,
    required this.onFavouriteToggle,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category + ID
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                product.categoryName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              product.itemId,
              style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          product.itemName,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A1A),
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),

        // Availability
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: product.isAvailable ? AppTheme.primary : AppTheme.error,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              product.isAvailable ? 'In Stock' : 'Out of Stock',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: product.isAvailable ? AppTheme.primary : AppTheme.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Text(
          product.description,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF555555),
            height: 1.6,
          ),
        ),
        const SizedBox(height: 20),

        // Specs table
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariantLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Column(
            children: [
              _SpecRow(label: 'Dimensions', value: product.dimensions),
              const Divider(height: 1, color: AppTheme.borderLight),
              _SpecRow(label: 'Material', value: product.material),
              const Divider(height: 1, color: AppTheme.borderLight),
              _SpecRow(label: 'Category', value: product.categoryName),
              const Divider(height: 1, color: AppTheme.borderLight),
              _SpecRow(label: 'Item ID', value: product.itemId),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Price
        Text(
          '₹${product.price.toStringAsFixed(0)}',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppTheme.primary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Inclusive of all taxes',
          style: TextStyle(fontSize: 12, color: Color(0xFF888888)),
        ),
        const SizedBox(height: 20),

        // Quantity + Actions
        Row(
          children: [
            const Text(
              'Quantity:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderLight),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onQuantityDecrement,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.remove,
                        size: 16,
                        color: Color(0xFF444444),
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Text(
                      '$quantity',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onQuantityIncrement,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add,
                        size: 16,
                        color: Color(0xFF444444),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onFavouriteToggle,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderLight),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isFavourite ? Icons.favorite : Icons.favorite_border,
                  size: 18,
                  color: isFavourite ? Colors.red : const Color(0xFF888888),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // CTA Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onAddToCart,
                icon: CustomIconWidget(
                  iconName: 'shopping_cart',
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text('Add to Cart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onBuyNow,
                icon: CustomIconWidget(
                  iconName: 'flash_on',
                  color: AppTheme.primary,
                  size: 18,
                ),
                label: const Text('Buy Now'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Trust badges
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariantLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: 'verified_user',
                color: AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Safe & Secure Payments. We use Razorpay to process secure payments.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF555555)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
