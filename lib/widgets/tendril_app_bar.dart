import 'package:flutter/material.dart';

import '../core/app_export.dart';
import '../state/cart_state.dart';

class TendrilAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String activeRoute;
  const TendrilAppBar({super.key, this.activeRoute = '/home-screen'});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  State<TendrilAppBar> createState() => _TendrilAppBarState();
}

class _TendrilAppBarState extends State<TendrilAppBar> {
  // TODO: Replace with Riverpod/Bloc for production

  @override
  Widget build(BuildContext context) {
    final cart = CartState();
    final isWide = MediaQuery.of(context).size.width >= 900;

    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) {
        return Container(
          height: 64,
          decoration: const BoxDecoration(
            color: AppTheme.surfaceLight,
            border: Border(
              bottom: BorderSide(color: AppTheme.borderLight, width: 1),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 16),
            child: Row(
              children: [
                // Logo
                GestureDetector(
                  onTap: () => context.go(AppRoutes.homeScreen),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Center(
                          child: Text(
                            'T3D',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isWide)
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TENDRIL',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              '3D LABS',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),

                // Nav links (wide only)
                if (isWide) ...[
                  _NavItem(
                    label: 'Home',
                    route: AppRoutes.homeScreen,
                    isActive: widget.activeRoute == AppRoutes.homeScreen,
                  ),
                  _NavItem(
                    label: 'Categories',
                    route: AppRoutes.categoryProductListingScreen,
                    isActive:
                        widget.activeRoute ==
                        AppRoutes.categoryProductListingScreen,
                    hasDropdown: true,
                  ),
                  _NavItem(
                    label: 'Track Order',
                    route: AppRoutes.orderConfirmationScreen,
                    isActive: false,
                  ),
                  const _NavItem(
                    label: 'About Us',
                    route: null,
                    isActive: false,
                  ),
                  const _NavItem(
                    label: 'Contact',
                    route: null,
                    isActive: false,
                  ),
                ],

                const Spacer(),

                // Actions
                if (isWide) ...[
                  _ActionButton(icon: 'search', label: 'Search', onTap: () {}),
                  const SizedBox(width: 8),
                  _ActionButton(
                    icon: 'person_outline',
                    label: 'Login',
                    onTap: () {},
                  ),
                  const SizedBox(width: 8),
                ],

                // Cart
                GestureDetector(
                  onTap: () => context.push(AppRoutes.cartScreen),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CustomIconWidget(
                          iconName: 'shopping_cart_outlined',
                          color: const Color(0xFF1A1A1A),
                          size: 24,
                        ),
                        if (cart.totalItemCount > 0)
                          Positioned(
                            right: -6,
                            top: -6,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  cart.totalItemCount > 9
                                      ? '9+'
                                      : '${cart.totalItemCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                if (!isWide) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _showMobileMenu(context),
                    child: CustomIconWidget(
                      iconName: 'menu',
                      color: const Color(0xFF1A1A1A),
                      size: 24,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppTheme.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _MobileNavItem(
              label: 'Home',
              onTap: () {
                Navigator.pop(context);
                context.go(AppRoutes.homeScreen);
              },
            ),
            _MobileNavItem(
              label: 'Categories',
              onTap: () {
                Navigator.pop(context);
                context.push(
                  AppRoutes.categoryProductListingScreen,
                  extra: 'toys',
                );
              },
            ),
            _MobileNavItem(
              label: 'Track Order',
              onTap: () {
                Navigator.pop(context);
              },
            ),
            _MobileNavItem(
              label: 'About Us',
              onTap: () {
                Navigator.pop(context);
              },
            ),
            _MobileNavItem(
              label: 'Contact',
              onTap: () {
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Login'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final String? route;
  final bool isActive;
  final bool hasDropdown;

  const _NavItem({
    required this.label,
    required this.route,
    required this.isActive,
    this.hasDropdown = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: route != null
          ? () => context.push(
              route!,
              extra: route == AppRoutes.categoryProductListingScreen
                  ? 'toys'
                  : null,
            )
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: isActive
            ? const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.primary, width: 2),
                ),
              )
            : null,
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppTheme.primary : const Color(0xFF444444),
              ),
            ),
            if (hasDropdown) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: Color(0xFF444444),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          CustomIconWidget(
            iconName: icon,
            color: const Color(0xFF444444),
            size: 20,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF444444),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MobileNavItem({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}
