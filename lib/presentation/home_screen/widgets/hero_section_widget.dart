import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class HeroSectionWidget extends StatelessWidget {
  const HeroSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    final isMid = MediaQuery.of(context).size.width >= 600;

    return Container(
      color: AppTheme.surfaceLight,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 40 : 16,
        vertical: isWide ? 48 : 32,
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(flex: 5, child: _HeroText()),
                Expanded(
                  flex: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CustomImageWidget(
                      imageUrl:
                          'https://images.unsplash.com/photo-1612196808214-b8e1d6145a8c?w=600&q=80',
                      width: double.infinity,
                      height: 380,
                      fit: BoxFit.contain,
                      semanticLabel:
                          'Black 3D printed geometric diamond lattice vase with two white ceramic vases on grey background',
                    ),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                _HeroText(),
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CustomImageWidget(
                    imageUrl:
                        'https://images.unsplash.com/photo-1612196808214-b8e1d6145a8c?w=500&q=80',
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.contain,
                    semanticLabel:
                        'Black 3D printed geometric diamond lattice vase with white ceramic vases',
                  ),
                ),
              ],
            ),
    );
  }
}

class _HeroText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Padding(
      padding: EdgeInsets.only(right: isWide ? 40 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BRING YOUR IDEAS TO LIFE',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: isWide ? 40 : 28,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1A1A),
                height: 1.2,
                fontFamily: 'Plus Jakarta Sans',
              ),
              children: [
                const TextSpan(text: 'Premium 3D Printed\nProducts, '),
                TextSpan(
                  text: 'Made for You',
                  style: TextStyle(color: AppTheme.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'High quality 3D printed products with\nprecision and perfection.',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF555555),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => context.push(
                  AppRoutes.categoryProductListingScreen,
                  extra: 'toys',
                ),
                icon: CustomIconWidget(
                  iconName: 'shopping_bag',
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text('Shop Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton(
                onPressed: () => context.push(
                  AppRoutes.categoryProductListingScreen,
                  extra: 'toys',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary, width: 1.5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Explore Categories'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 20,
            runSpacing: 12,
            children: [
              _HeroBenefit(
                icon: 'verified',
                label: 'High Quality',
                sub: 'Precision Prints',
              ),
              _HeroBenefit(
                icon: 'security',
                label: 'Secure Payments',
                sub: '100% Safe & Secure',
              ),
              _HeroBenefit(
                icon: 'local_shipping',
                label: 'Fast Delivery',
                sub: 'On-time, Every Time',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroBenefit extends StatelessWidget {
  final String icon;
  final String label;
  final String sub;

  const _HeroBenefit({
    required this.icon,
    required this.label,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: icon,
            color: AppTheme.primary,
            size: 18,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            Text(
              sub,
              style: const TextStyle(fontSize: 11, color: Color(0xFF666666)),
            ),
          ],
        ),
      ],
    );
  }
}
