import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_export.dart';

import '../../models/cart_item_model.dart';
import '../../state/cart_state.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // TODO: Replace with Riverpod/Bloc for production

  @override
  Widget build(BuildContext context) {
    final cart = CartState();
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: AnimatedBuilder(
        animation: cart,
        builder: (context, _) {
          return SingleChildScrollView(
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    return _Header(
                      isMobile: width < 700,
                      isTablet: width >= 700 && width < 1100,
                      onHomeTap: () => context.go(AppRoutes.homeScreen),
                      onCategoriesTap: () => context.go(AppRoutes.homeScreen),
                    );
                  },
                ),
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
                      const Text(
                        'Home',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: Color(0xFF999999),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Cart / Checkout',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 40 : 16,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      // Cart header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: CustomIconWidget(
                              iconName: 'shopping_cart',
                              color: AppTheme.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Cart',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              Text(
                                'Review your items and proceed to secure payment.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.primary.withAlpha(77),
                              ),
                            ),
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'verified_user',
                                  color: AppTheme.primary,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '100% Secure Checkout',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                    Text(
                                      'Your data is safe with us.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF555555),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      if (cart.items.isEmpty)
                        _EmptyCartWidget()
                      else
                        isWide
                            ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: _CartItemsTable(cart: cart),
                            ),
                            const SizedBox(width: 24),
                            SizedBox(
                              width: 320,
                              child: _OrderSummaryCard(cart: cart),
                            ),
                          ],
                        )
                            : Column(
                          children: [
                            _CartItemsTable(cart: cart),
                            const SizedBox(height: 20),
                            _OrderSummaryCard(cart: cart),
                          ],
                        ),

                      if (!cart.items.isEmpty) ...[
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: () => context.go(AppRoutes.homeScreen),
                            icon: const Icon(Icons.arrow_back, size: 16),
                            label: const Text('Continue Shopping'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF444444),
                              side: const BorderSide(
                                color: AppTheme.borderLight,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    return _Footer(
                      isMobile: width < 700,
                      isTablet: width >= 700 && width < 1100,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}


class _CartHeaderFooterTheme {
  static const Color primaryGreen = Color(0xFF609C11);
  static const Color darkGreen = Color(0xFF4F850D);
  static const Color lightGreen = Color(0xFFF5FAEF);
  static const Color textPrimary = Color(0xFF161616);
  static const Color textSecondary = Color(0xFF666666);
  static const Color borderColor = Color(0xFFE8E8E8);
  static const Color backgroundColor = Colors.white;
  static const double maxContentWidth = 1240;
}

class _Header extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;
  final VoidCallback onHomeTap;
  final VoidCallback onCategoriesTap;

  const _Header({
    required this.isMobile,
    required this.isTablet,
    required this.onHomeTap,
    required this.onCategoriesTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: _CartHeaderFooterTheme.borderColor,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: _CartHeaderFooterTheme.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 28,
              vertical: 12,
            ),
            child: Row(
              children: [
                const _Logo(),

                const Spacer(),

                if (!isMobile) ...[
                  _NavItem(
                    title: 'Home',
                    active: false,
                    onTap: onHomeTap,
                  ),
                  _NavItem(
                    title: 'Categories',
                    hasArrow: true,
                    onTap: onCategoriesTap,
                  ),
                  const _NavItem(
                    title: 'Track Order',
                  ),
                  const _NavItem(
                    title: 'About Us',
                  ),
                  const _NavItem(
                    title: 'Contact',
                  ),

                  const SizedBox(width: 22),

                  const _HeaderIconButton(
                    icon: Icons.search_rounded,
                  ),

                  const SizedBox(width: 8),

                  const _HeaderIconButton(
                    icon: Icons.person_outline_rounded,
                  ),

                  const SizedBox(width: 12),

                  const _CartButton(),
                ] else ...[
                  const _HeaderIconButton(
                    icon: Icons.search_rounded,
                  ),
                  const SizedBox(width: 6),
                  const _CartButton(),
                  const SizedBox(width: 3),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.menu_rounded,
                      size: 25,
                      color: _CartHeaderFooterTheme.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// LOGO
// ============================================================

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/tendril_logo.png',
      width: 112,
      height: 80,
      fit: BoxFit.contain,
      errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
          ) {
        return const SizedBox(
          width: 112,
          height: 72,
          child: Center(
            child: Text(
              'T3D\nTENDRIL',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: _CartHeaderFooterTheme.textPrimary,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// NAVIGATION ITEM
// ============================================================

class _NavItem extends StatelessWidget {
  final String title;
  final bool active;
  final bool hasArrow;
  final VoidCallback? onTap;

  const _NavItem({
    required this.title,
    this.active = false,
    this.hasArrow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 12,
          ),
          decoration: BoxDecoration(
            border: active
                ? const Border(
              bottom: BorderSide(
                color: _CartHeaderFooterTheme.primaryGreen,
                width: 2,
              ),
            )
                : null,
          ),
          child: Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                  active ? FontWeight.w600 : FontWeight.w500,
                  color: active
                      ? _CartHeaderFooterTheme.primaryGreen
                      : _CartHeaderFooterTheme.textPrimary,
                ),
              ),
              if (hasArrow)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 17,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HEADER ICON
// ============================================================

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;

  const _HeaderIconButton({
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(50),
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Icon(
          icon,
          size: 21,
          color: _CartHeaderFooterTheme.textPrimary,
        ),
      ),
    );
  }
}

// ============================================================
// CART BUTTON
// ============================================================

class _CartButton extends StatelessWidget {
  const _CartButton();

  @override
  Widget build(BuildContext context) {
    final cart = CartState();

    return AnimatedBuilder(
      animation: cart,
      builder: (context, child) {
        final int count = cart.totalItemCount;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => context.go(AppRoutes.cartScreen),
              icon: const Icon(
                Icons.shopping_cart_outlined,
                size: 22,
                color: _CartHeaderFooterTheme.textPrimary,
              ),
            ),
            if (count > 0)
              Positioned(
                right: 1,
                top: 1,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: const BoxDecoration(
                    color: _CartHeaderFooterTheme.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ============================================================
// HERO SECTION
// ============================================================


class _Footer extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;

  const _Footer({
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
        isMobile ? 20 : 48,
        38,
        isMobile ? 20 : 48,
        20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: _CartHeaderFooterTheme.maxContentWidth,
          ),
          child: Column(
            children: [
              if (isMobile)
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const _FooterBrand(),
                    const SizedBox(height: 28),
                    const _FooterColumn(
                      title: 'Shop',
                      items: [
                        'All Products',
                        'Toys',
                        'Home Decor',
                        'Gift Articles',
                        '3D Miniatures',
                      ],
                    ),
                    const SizedBox(height: 25),
                    const _FooterColumn(
                      title: 'Customer Service',
                      items: [
                        'Track Order',
                        'Shipping & Delivery',
                        'Returns & Refunds',
                        'FAQ',
                      ],
                    ),
                    const SizedBox(height: 25),
                    const _FooterColumn(
                      title: 'My Account',
                      items: [
                        'Login / Register',
                        'My Orders',
                        'Addresses',
                        'Payment Methods',
                      ],
                    ),
                    const SizedBox(height: 25),
                    const _FooterContact(),
                  ],
                )
              else
                Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      flex: 2,
                      child: _FooterBrand(),
                    ),
                    const Expanded(
                      child: _FooterColumn(
                        title: 'Shop',
                        items: [
                          'All Products',
                          'Toys',
                          'Home Decor',
                          'Gift Articles',
                          '3D Miniatures',
                        ],
                      ),
                    ),
                    const Expanded(
                      child: _FooterColumn(
                        title: 'Customer Service',
                        items: [
                          'Track Order',
                          'Shipping & Delivery',
                          'Returns & Refunds',
                          'FAQ',
                        ],
                      ),
                    ),
                    const Expanded(
                      child: _FooterColumn(
                        title: 'My Account',
                        items: [
                          'Login / Register',
                          'My Orders',
                          'Addresses',
                          'Payment Methods',
                        ],
                      ),
                    ),
                    const Expanded(
                      child: _FooterContact(),
                    ),
                  ],
                ),

              const SizedBox(height: 25),

              const Divider(
                color: _CartHeaderFooterTheme.borderColor,
              ),

              const SizedBox(height: 15),

              Text(
                '© 2025 Tendril 3D Labs. All rights reserved.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _CartHeaderFooterTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// FOOTER BRAND
// ============================================================

class _FooterBrand extends StatelessWidget {
  const _FooterBrand();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/images/tendril_logo.png',
          width: 85,
          height: 55,
          fit: BoxFit.contain,
          errorBuilder: (
              BuildContext context,
              Object error,
              StackTrace? stackTrace,
              ) {
            return const Text(
              'T3D\nTENDRIL',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            );
          },
        ),

        const SizedBox(height: 10),

        const Text(
          'Tendril 3D Labs is your trusted\n'
              'partner for premium 3D printed\n'
              'products. Quality, precision and\n'
              'creativity in every print.',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.7,
            color: _CartHeaderFooterTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 15),

        Row(
          children: [
            _SocialButton(
              icon: Icons.facebook,
            ),
            const SizedBox(width: 7),
            _SocialButton(
              icon: Icons.camera_alt_outlined,
            ),
            const SizedBox(width: 7),
            _SocialButton(
              icon: Icons.play_arrow,
            ),
            const SizedBox(width: 7),
            _SocialButton(
              icon: Icons.business_center_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================
// SOCIAL BUTTON
// ============================================================

class _SocialButton extends StatelessWidget {
  final IconData icon;

  const _SocialButton({
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        color: Color(0xFFF5F5F5),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 15,
        color: _CartHeaderFooterTheme.textPrimary,
      ),
    );
  }
}

// ============================================================
// FOOTER COLUMN
// ============================================================

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<String> items;

  const _FooterColumn({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _CartHeaderFooterTheme.textPrimary,
          ),
        ),

        const SizedBox(height: 12),

        ...items.map(
              (String item) {
            return Padding(
              padding:
              const EdgeInsets.only(
                bottom: 8,
              ),
              child: InkWell(
                onTap: () {},
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 12,
                    color:
                    _CartHeaderFooterTheme.textSecondary,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ============================================================
// FOOTER CONTACT
// ============================================================

class _FooterContact extends StatelessWidget {
  const _FooterContact();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Us',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _CartHeaderFooterTheme.textPrimary,
          ),
        ),

        const SizedBox(height: 12),

        const _ContactRow(
          icon: Icons.phone_outlined,
          text: '+91 98765 43210',
        ),

        const _ContactRow(
          icon: Icons.email_outlined,
          text: 'info@tendril3dlabs.com',
        ),

        const _ContactRow(
          icon: Icons.location_on_outlined,
          text: 'Bengaluru, Karnataka, India',
        ),
      ],
    );
  }
}

// ============================================================
// CONTACT ROW
// ============================================================

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContactRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 15,
            color: _CartHeaderFooterTheme.textSecondary,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                color:
                _CartHeaderFooterTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SECTION CONTAINER
// ============================================================


class _CartItemsTable extends StatelessWidget {
  final CartState cart;

  const _CartItemsTable({required this.cart});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          // Table header
          if (isWide)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceVariantLight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
              ),
              child: const Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      'ITEM',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF888888),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  SizedBox(
                    width: 80,
                    child: Text(
                      'PRICE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF888888),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  SizedBox(
                    width: 120,
                    child: Text(
                      'QUANTITY',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF888888),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  SizedBox(
                    width: 80,
                    child: Text(
                      'TOTAL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF888888),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  SizedBox(width: 40),
                ],
              ),
            ),

          // Items
          ...cart.items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == cart.items.length - 1;

            return Column(
              children: [
                _CartItemRow(item: item, cart: cart, isWide: isWide),
                if (!isLast)
                  const Divider(height: 1, color: AppTheme.borderLight),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  final CartItemModel item;
  final CartState cart;
  final bool isWide;

  const _CartItemRow({
    required this.item,
    required this.cart,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.product.imageUrl,
                width: 72,
                height: 72,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (
                    BuildContext context,
                    Object error,
                    StackTrace? stackTrace,
                    ) {
                  return const Icon(
                    Icons.image_outlined,
                    size: 40,
                    color: Color(0xFFCCCCCC),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.itemName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Item ID: ${item.product.itemId}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF888888),
                    ),
                  ),
                  Text(
                    'Dimensions: ${item.product.dimensions}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF888888),
                    ),
                  ),
                  Text(
                    'Material: ${'3D Printed'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF888888),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),

            // Price
            SizedBox(
              width: 80,
              child: Text(
                '₹${item.product.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Quantity
            SizedBox(
              width: 120,
              child: _QtyRow(
                quantity: item.quantity,
                onDecrement: () =>
                    cart.updateQuantity(item.product.itemId, item.quantity - 1),
                onIncrement: () =>
                    cart.updateQuantity(item.product.itemId, item.quantity + 1),
              ),
            ),
            const SizedBox(width: 16),

            // Total
            SizedBox(
              width: 80,
              child: Text(
                '₹${item.total.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),

            // Delete
            GestureDetector(
              onTap: () => cart.removeItem(item.product.itemId),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFCCCC)),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: Color(0xFFDC2626),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile layout
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomImageWidget(
              imageUrl: item.product.imageUrl,
              width: 72,
              height: 72,
              fit: BoxFit.contain,
              semanticLabel: item.product.itemName,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.product.itemName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => cart.removeItem(item.product.itemId),
                      child: const Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.product.itemId} · ${item.product.dimensions}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF888888),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${item.product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                    _QtyRow(
                      quantity: item.quantity,
                      onDecrement: () => cart.updateQuantity(
                        item.product.itemId,
                        item.quantity - 1,
                      ),
                      onIncrement: () => cart.updateQuantity(
                        item.product.itemId,
                        item.quantity + 1,
                      ),
                    ),
                    Text(
                      '₹${item.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyRow extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QtyRow({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.borderLight),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrement,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              child: const Icon(Icons.remove, size: 14),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          GestureDetector(
            onTap: onIncrement,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              child: const Icon(Icons.add, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final CartState cart;

  const _OrderSummaryCard({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),

          _SummaryRow(
            label: 'Subtotal (${cart.totalItemCount} items)',
            value: '₹${cart.subtotal.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Shipping',
                    style: TextStyle(fontSize: 14, color: Color(0xFF555555)),
                  ),
                  const SizedBox(width: 4),
                  CustomIconWidget(
                    iconName: 'info_outline',
                    color: const Color(0xFF999999),
                    size: 14,
                  ),
                ],
              ),
              Text(
                cart.shippingCost == 0
                    ? 'Free'
                    : '₹${cart.shippingCost.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Packaging Charges',
            value: cart.packagingCost == 0
                ? 'Free'
                : '₹${cart.packagingCost.toStringAsFixed(0)}',
          ),

          if (cart.discountAmount > 0) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Discount (${cart.appliedCoupon})',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '-₹${cart.discountAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),
          const Divider(color: AppTheme.borderLight),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Text(
                '₹${cart.grandTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            '(Inclusive of all taxes)',
            style: TextStyle(fontSize: 12, color: Color(0xFF888888)),
          ),
          const SizedBox(height: 16),

          // Safe & Secure
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariantLight,
              borderRadius: BorderRadius.circular(8),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Safe & Secure Payments',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      Text(
                        'We use Razorpay to process secure payments.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.push(AppRoutes.deliveryAddressScreen),
              icon: CustomIconWidget(
                iconName: 'lock',
                color: Colors.white,
                size: 18,
              ),
              label: const Text(
                'Proceed to Payment',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Payment method logos
          const Text(
            'We accept',
            style: TextStyle(fontSize: 12, color: Color(0xFF888888)),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['VISA', 'MC', 'RuPay', 'UPI', 'Paytm']
                .map(
                  (label) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariantLight,
                  border: Border.all(color: AppTheme.borderLight),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
            )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Color(0xFF555555)),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
        ),
      ],
    );
  }
}

class _EmptyCartWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: Column(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'shopping_cart_outlined',
                color: AppTheme.primary,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Looks like you haven\'t added any products yet.\nStart browsing our collection!',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.homeScreen),
              icon: CustomIconWidget(
                iconName: 'shopping_bag',
                color: Colors.white,
                size: 18,
              ),
              label: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}
