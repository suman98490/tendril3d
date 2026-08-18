import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../data/mock/mock_products.dart';
import '../../../widgets/product_card_widget.dart';

class PopularProductsWidget extends StatelessWidget {
  const PopularProductsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final products = popularProducts;
    final isWide = MediaQuery.of(context).size.width >= 900;
    final isMid = MediaQuery.of(context).size.width >= 600;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Popular Products',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    'Best selling 3D printed products',
                    style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                  ),
                ],
              ),
              OutlinedButton(
                onPressed: () => context.push(
                  AppRoutes.categoryProductListingScreen,
                  extra: 'toys',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('View All', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 6 : (isMid ? 3 : 2),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isWide ? 0.65 : 0.62,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) =>
                ProductCardWidget(product: products[index], isCompact: true),
          ),
        ],
      ),
    );
  }
}
