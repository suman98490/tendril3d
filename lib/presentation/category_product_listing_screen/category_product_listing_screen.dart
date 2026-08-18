import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_export.dart';
import '../../models/cart_item_model.dart';
import '../../state/cart_state.dart';
import '../../data/mock/mock_categories.dart';
import '../../data/mock/mock_products.dart';
import '../../models/product_model.dart';

class CategoryProductListingScreen extends StatefulWidget {
  final String categoryId;

  const CategoryProductListingScreen({super.key, required this.categoryId});

  @override
  State<CategoryProductListingScreen> createState() =>
      _CategoryProductListingScreenState();
}

class _CategoryProductListingScreenState
    extends State<CategoryProductListingScreen> {
// TODO: Replace with Riverpod/Bloc for production
  late String _activeCategoryId;
  String _sortBy = 'Popular';
  final Set<String> _selectedMaterials = {};
  double _maxPrice = 5000;
  int _currentPage = 1;
  static const int _itemsPerPage = 8;
  late final _SmoothWheelScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _activeCategoryId = widget.categoryId;
    _scrollController = _SmoothWheelScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<ProductModel> get _filteredProducts {
    var products = getProductsByCategory(_activeCategoryId);

    if (_selectedMaterials.isNotEmpty) {
      products = products
          .where((p) => _selectedMaterials.contains(p.material))
          .toList();
    }
    products = products.where((p) => p.price <= _maxPrice).toList();

    switch (_sortBy) {
      case 'Price: Low to High':
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Newest':
        products = products.reversed.toList();
        break;
    }
    return products;
  }

  List<ProductModel> get _pagedProducts {
    final all = _filteredProducts;
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = (start + _itemsPerPage).clamp(0, all.length);
    return all.sublist(start, end);
  }

  int get _totalPages =>
      (_filteredProducts.length / _itemsPerPage).ceil().clamp(1, 999);

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    final categories = allMockCategories;
    final activeCategory = categories.firstWhere(
          (c) => c.id == _activeCategoryId,
      orElse: () => categories.first,
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: ScrollConfiguration(
        behavior: const _TendrilScrollBehavior(),
        child: ListView(
          controller: _scrollController,
          primary: false,
          padding: EdgeInsets.zero,
          physics: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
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
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 15,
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
                    style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Categories',
                    style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    activeCategory.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),

// Main content
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: isWide ? 36 : 24,
              ),
              child: isWide
                  ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
// Sidebar
                  SizedBox(
                    width: 240,
                    child: _SidebarFilters(
                      categories: categories.map((c) => c.name).toList(),
                      categoryIds: categories.map((c) => c.id).toList(),
                      activeCategoryId: _activeCategoryId,
                      selectedMaterials: _selectedMaterials,
                      maxPrice: _maxPrice,
                      sortBy: _sortBy,
                      onCategorySelected: (id) => setState(() {
                        _activeCategoryId = id;
                        _currentPage = 1;
                      }),
                      onMaterialToggled: (m) => setState(() {
                        if (_selectedMaterials.contains(m)) {
                          _selectedMaterials.remove(m);
                        } else {
                          _selectedMaterials.add(m);
                        }
                        _currentPage = 1;
                      }),
                      onPriceChanged: (v) => setState(() {
                        _maxPrice = v;
                        _currentPage = 1;
                      }),
                      onSortChanged: (s) => setState(() => _sortBy = s),
                    ),
                  ),
                  const SizedBox(width: 28),
// Product grid
                  Expanded(
                    child: _ProductGrid(
                      activeCategory: activeCategory,
                      filteredCount: _filteredProducts.length,
                      pagedProducts: _pagedProducts,
                      sortBy: _sortBy,
                      currentPage: _currentPage,
                      totalPages: _totalPages,
                      onSortChanged: (s) => setState(() => _sortBy = s),
                      onPageChanged: (p) {
                        setState(() => _currentPage = p);
                        _scrollController.animateTo(
                          0,
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                        );
                      },
                    ),
                  ),
                ],
              )
                  : Column(
                children: [
// Mobile filter bar
                  Row(
                    children: [
                      Expanded(
                        child: _ProductGrid(
                          activeCategory: activeCategory,
                          filteredCount: _filteredProducts.length,
                          pagedProducts: _pagedProducts,
                          sortBy: _sortBy,
                          currentPage: _currentPage,
                          totalPages: _totalPages,
                          onSortChanged: (s) =>
                              setState(() => _sortBy = s),
                          onPageChanged: (p) =>
                              setState(() => _currentPage = p),
                          showMobileFilterButton: true,
                          onFilterTap: () =>
                              _showMobileFilters(context, categories),
                        ),
                      ),
                    ],
                  ),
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
      ),
    );
  }

  void _showMobileFilters(BuildContext context, List categories) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (_, scrollController) => SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppTheme.borderLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Text(
                      'Filters',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Material',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...['PLA', 'ABS', 'PETG', 'Resin'].map(
                          (m) => CheckboxListTile(
                        title: Text(m),
                        value: _selectedMaterials.contains(m),
                        onChanged: (v) {
                          setModalState(() {
                            setState(() {
                              if (v == true) {
                                _selectedMaterials.add(m);
                              } else {
                                _selectedMaterials.remove(m);
                              }
                            });
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


/// Same wheel-scrolling behavior used by the HomeScreen.
/// Mouse/trackpad wheel events are accumulated into one target position,
/// while touch/drag scrolling remains native and free.
class _SmoothWheelScrollController extends ScrollController {
  _SmoothWheelScrollController();

  @override
  ScrollPosition createScrollPosition(
      ScrollPhysics physics,
      ScrollContext context,
      ScrollPosition? oldPosition,
      ) {
    return _SmoothWheelScrollPosition(
      physics: physics,
      context: context,
      oldPosition: oldPosition,
      keepScrollOffset: keepScrollOffset,
      debugLabel: debugLabel,
    );
  }
}

class _SmoothWheelScrollPosition extends ScrollPositionWithSingleContext {
  _SmoothWheelScrollPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    super.keepScrollOffset,
    super.debugLabel,
  });

  double? _wheelTarget;
  Timer? _wheelTimer;

  @override
  void dispose() {
    _wheelTimer?.cancel();
    super.dispose();
  }

  @override
  void pointerScroll(double delta) {
    if (!hasPixels || !haveDimensions || delta == 0) {
      return;
    }

    _wheelTarget ??= pixels;

    _wheelTarget = (_wheelTarget! + delta).clamp(
      minScrollExtent,
      maxScrollExtent,
    );

    final double target = _wheelTarget!;

    _wheelTimer?.cancel();
    _wheelTimer = Timer(const Duration(milliseconds: 8), () {
      if (!hasPixels || !haveDimensions) {
        return;
      }

      animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      ).whenComplete(() {
        if (_wheelTarget == target) {
          _wheelTarget = null;
        }
      });
    });
  }
}

class _TendrilScrollBehavior extends MaterialScrollBehavior {
  const _TendrilScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  @override
  Widget buildOverscrollIndicator(
      BuildContext context,
      Widget child,
      ScrollableDetails details,
      ) {
    return child;
  }
}


class _HomeHeaderFooterTheme {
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
            color: _HomeHeaderFooterTheme.borderColor,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: _HomeHeaderFooterTheme.maxContentWidth,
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
                    active: true,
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
                      color: _HomeHeaderFooterTheme.textPrimary,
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
                color: _HomeHeaderFooterTheme.textPrimary,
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
                color: _HomeHeaderFooterTheme.primaryGreen,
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
                      ? _HomeHeaderFooterTheme.primaryGreen
                      : _HomeHeaderFooterTheme.textPrimary,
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
          color: _HomeHeaderFooterTheme.textPrimary,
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
      builder: (context, _) {
        final count = cart.totalItemCount;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => context.go(AppRoutes.cartScreen),
              icon: const Icon(
                Icons.shopping_cart_outlined,
                size: 22,
                color: _HomeHeaderFooterTheme.textPrimary,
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
                    color: _HomeHeaderFooterTheme.primaryGreen,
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
            maxWidth: _HomeHeaderFooterTheme.maxContentWidth,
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
                color: _HomeHeaderFooterTheme.borderColor,
              ),

              const SizedBox(height: 15),

              Text(
                '© 2025 Tendril 3D Labs. All rights reserved.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _HomeHeaderFooterTheme.textSecondary,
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
            color: _HomeHeaderFooterTheme.textSecondary,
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
        color: _HomeHeaderFooterTheme.textPrimary,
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
            color: _HomeHeaderFooterTheme.textPrimary,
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
                    _HomeHeaderFooterTheme.textSecondary,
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
            color: _HomeHeaderFooterTheme.textPrimary,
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
            color: _HomeHeaderFooterTheme.textSecondary,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                color:
                _HomeHeaderFooterTheme.textSecondary,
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


class _SidebarFilters extends StatelessWidget {
  final List<String> categories;
  final List<String> categoryIds;
  final String activeCategoryId;
  final Set<String> selectedMaterials;
  final double maxPrice;
  final String sortBy;
  final Function(String) onCategorySelected;
  final Function(String) onMaterialToggled;
  final Function(double) onPriceChanged;
  final Function(String) onSortChanged;

  const _SidebarFilters({
    required this.categories,
    required this.categoryIds,
    required this.activeCategoryId,
    required this.selectedMaterials,
    required this.maxPrice,
    required this.sortBy,
    required this.onCategorySelected,
    required this.onMaterialToggled,
    required this.onPriceChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Categories',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(categories.length, (i) {
            final isActive = categoryIds[i] == activeCategoryId;
            return GestureDetector(
              onTap: () => onCategorySelected(categoryIds[i]),
              child: Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: _categoryIcon(categories[i]),
                      color: isActive
                          ? AppTheme.primary
                          : const Color(0xFF666666),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      categories[i],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isActive
                            ? AppTheme.primary
                            : const Color(0xFF444444),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 20),
          const Divider(color: AppTheme.borderLight),
          const SizedBox(height: 16),
          const Text(
            'Filters',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Price Range',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.primary,
              inactiveTrackColor: AppTheme.borderLight,
              thumbColor: AppTheme.primary,
              overlayColor: AppTheme.primary.withAlpha(26),
            ),
            child: Slider(
              value: maxPrice,
              min: 0,
              max: 5000,
              divisions: 50,
              onChanged: onPriceChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '₹0',
                style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
              Text(
                maxPrice >= 5000
                    ? '₹5,000+'
                    : '₹${maxPrice.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Text(
            'Material',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          ...['PLA', 'ABS', 'PETG', 'Resin'].map(
                (m) => Row(
              children: [
                Checkbox(
                  value: selectedMaterials.contains(m),
                  onChanged: (_) => onMaterialToggled(m),
                ),
                Text(
                  m,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF444444),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          const Text(
            'Sort By',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.borderLight),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<String>(
              value: sortBy,
              isExpanded: true,
              underline: const SizedBox(),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF333333),
                fontFamily: 'Plus Jakarta Sans',
              ),
              items: [
                'Popular',
                'Price: Low to High',
                'Price: High to Low',
                'Newest',
              ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) {
                if (v != null) onSortChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }

  String _categoryIcon(String cat) {
    switch (cat) {
      case 'Toys':
        return 'toys';
      case 'Home Decor':
        return 'home';
      case 'Gift Articles':
        return 'card_giftcard';
      case '3D Miniatures':
        return 'sports_esports';
      default:
        return 'category';
    }
  }
}

String _categoryIconForName(String name) {
  switch (name) {
    case 'Toys':
      return 'toys';
    case 'Home Decor':
      return 'home';
    case 'Gift Articles':
      return 'card_giftcard';
    case '3D Miniatures':
      return 'sports_esports';
    default:
      return 'category';
  }
}


class _ProductGrid extends StatelessWidget {
  final dynamic activeCategory;
  final int filteredCount;
  final List<ProductModel> pagedProducts;
  final String sortBy;
  final int currentPage;
  final int totalPages;
  final Function(String) onSortChanged;
  final Function(int) onPageChanged;
  final bool showMobileFilterButton;
  final VoidCallback? onFilterTap;

  const _ProductGrid({
    required this.activeCategory,
    required this.filteredCount,
    required this.pagedProducts,
    required this.sortBy,
    required this.currentPage,
    required this.totalPages,
    required this.onSortChanged,
    required this.onPageChanged,
    this.showMobileFilterButton = false,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 1100;
    final isMid = width >= 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
// Category heading
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            isWide ? 28 : 18,
            isWide ? 26 : 20,
            isWide ? 28 : 18,
            isWide ? 24 : 20,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: isWide ? 62 : 54,
                height: isWide ? 62 : 54,
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: CustomIconWidget(
                  iconName: _categoryIconForName(activeCategory.name),
                  color: AppTheme.primary,
                  size: isWide ? 30 : 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeCategory.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isWide ? 30 : 24,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      activeCategory.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isWide ? 15 : 14,
                        height: 1.45,
                        color: const Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              ),
              if (isWide) ...[
                const SizedBox(width: 20),
                _SortControl(
                  value: sortBy,
                  onChanged: onSortChanged,
                ),
              ],
              if (!isWide && showMobileFilterButton) ...[
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: onFilterTap,
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: const Text('Filters'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: BorderSide(color: AppTheme.borderLight),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(
              child: Text(
                '$filteredCount products',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF444444),
                ),
              ),
            ),
            if (!isWide)
              _SortControl(
                value: sortBy,
                onChanged: onSortChanged,
                compact: true,
              ),
          ],
        ),

        const SizedBox(height: 16),

        if (pagedProducts.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 70),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 58,
                  color: Color(0xFFD0D0D0),
                ),
                SizedBox(height: 14),
                Text(
                  'No products found',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF555555),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Try changing your filters.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF888888),
                  ),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = isWide ? 4 : (isMid ? 3 : 2);
              final gap = isWide ? 18.0 : 12.0;
              final cardWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pagedProducts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: gap,
                  childAspectRatio: cardWidth / (cardWidth * 1.92),
                ),
                itemBuilder: (context, index) {
                  return _ModernProductCard(
                    product: pagedProducts[index],
                  );
                },
              );
            },
          ),

        if (totalPages > 1) ...[
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PaginationBtn(
                icon: Icons.chevron_left_rounded,
                enabled: currentPage > 1,
                onTap: () => onPageChanged(currentPage - 1),
              ),
              const SizedBox(width: 8),
              ...List.generate(
                totalPages,
                    (i) => _PageNumBtn(
                  page: i + 1,
                  isActive: i + 1 == currentPage,
                  onTap: () => onPageChanged(i + 1),
                ),
              ),
              const SizedBox(width: 8),
              _PaginationBtn(
                icon: Icons.chevron_right_rounded,
                enabled: currentPage < totalPages,
                onTap: () => onPageChanged(currentPage + 1),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SortControl extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final bool compact;

  const _SortControl({
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.borderLight),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 19),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
          items: const [
            'Popular',
            'Price: Low to High',
            'Price: High to Low',
            'Newest',
          ].map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    );
  }
}


String _productImageUrl(ProductModel product) {
  try {
    final dynamic value = product;
    final result = value.imageUrl;
    return result?.toString() ?? '';
  } catch (_) {
    return '';
  }
}

String _productName(ProductModel product) {
  try {
    final dynamic value = product;
    final result = value.name;
    return result?.toString() ?? '3D Printed Product';
  } catch (_) {
    return '3D Printed Product';
  }
}

String _productDescription(ProductModel product) {
  try {
    final dynamic value = product;
    final result = value.description;
    if (result != null && result.toString().trim().isNotEmpty) {
      return result.toString();
    }
  } catch (_) {}

  try {
    final dynamic value = product;
    final result = value.material;
    if (result != null && result.toString().trim().isNotEmpty) {
      return 'Premium 3D printed product • ${result.toString()}';
    }
  } catch (_) {}

  return 'Premium 3D printed product made with precision.';
}

String _productCategory(ProductModel product) {
  try {
    final dynamic value = product;
    final result = value.category;
    return result?.toString() ?? '';
  } catch (_) {
    return '';
  }
}

class _ModernProductCard extends StatefulWidget {
  final ProductModel product;

  const _ModernProductCard({
    required this.product,
  });

  @override
  State<_ModernProductCard> createState() => _ModernProductCardState();
}

class _ModernProductCardState extends State<_ModernProductCard> {
  int _quantity = 1;

  void _increaseQuantity() {
    setState(() {
      _quantity++;
    });
  }

  void _decreaseQuantity() {
    if (_quantity <= 1) return;

    setState(() {
      _quantity--;
    });
  }

  void _addToCart() {
    final cart = CartState();

    cart.addProduct(
      widget.product,
      quantity: _quantity,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _quantity == 1
                ? '${_productName(widget.product)} added to cart'
                : '$_quantity × ${_productName(widget.product)} added to cart',
          ),
          duration: const Duration(milliseconds: 1600),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: Colors.white,
            onPressed: () {
              context.go(AppRoutes.cartScreen);
            },
          ),
        ),
      );
  }

  void _buyNow() {
    final cart = CartState();

    cart.addProduct(
      widget.product,
      quantity: _quantity,
    );

    if (!mounted) return;

    context.go(AppRoutes.cartScreen);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Product detail navigation can be connected to the existing
          // ProductDetailScreen route without changing this visual design.
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 43,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: product.imageUrl.isNotEmpty
                      ? Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _ProductImagePlaceholder(
                          category: product.categoryId,
                        ),
                  )
                      : _ProductImagePlaceholder(
                    category: product.categoryId,
                  ),
                ),
              ),

              Expanded(
                flex: 57,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _productName(product),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Expanded(
                        child: Text(
                          _productDescription(product),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: Color(0xFF707070),
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '₹${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF171717),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Quantity selector
                      Container(
                        height: 36,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9F7),
                          border: Border.all(
                            color: AppTheme.borderLight,
                          ),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _QuantityButton(
                              icon: Icons.remove_rounded,
                              onTap: _decreaseQuantity,
                              enabled: _quantity > 1,
                            ),
                            const SizedBox(width: 20),
                            SizedBox(
                              width: 24,
                              child: Center(
                                child: Text(
                                  '$_quantity',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF222222),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            _QuantityButton(
                              icon: Icons.add_rounded,
                              onTap: _increaseQuantity,
                              enabled: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 7),

                      // Add to Cart
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: OutlinedButton.icon(
                          onPressed: _addToCart,
                          icon: const Icon(
                            Icons.shopping_cart_outlined,
                            size: 16,
                          ),
                          label: const Text(
                            'Add to Cart',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primary,
                            backgroundColor: AppTheme.primaryContainer,
                            side: BorderSide(
                              color: AppTheme.primary.withAlpha(80),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Buy Now
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton(
                          onPressed: _buyNow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          child: const Text(
                            'Buy Now',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _QuantityButton({
    required this.icon,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: 30,
        height: 30,
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? const Color(0xFF333333)
              : const Color(0xFFBDBDBD),
        ),
      ),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  final String category;

  const _ProductImagePlaceholder({
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: _categoryIconForName(category),
            color: AppTheme.primary,
            size: 42,
          ),
          const SizedBox(height: 8),
          const Text(
            '3D Print',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF888888),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaginationBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PaginationBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? AppTheme.surfaceLight : const Color(0xFFF5F5F5),
          border: Border.all(color: AppTheme.borderLight),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? const Color(0xFF444444) : const Color(0xFFCCCCCC),
        ),
      ),
    );
  }
}

class _PageNumBtn extends StatelessWidget {
  final int page;
  final bool isActive;
  final VoidCallback onTap;

  const _PageNumBtn({
    required this.page,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary : AppTheme.surfaceLight,
          border: Border.all(
            color: isActive ? AppTheme.primary : AppTheme.borderLight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            '$page',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : const Color(0xFF444444),
            ),
          ),
        ),
      ),
    );
  }
}

