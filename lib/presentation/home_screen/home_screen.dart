import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_export.dart';
import '../../models/product_model.dart';
import '../../state/cart_state.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color primaryGreen = Color(0xFF609C11);
  static const Color darkGreen = Color(0xFF4F850D);
  static const Color lightGreen = Color(0xFFF5FAEF);
  static const Color textPrimary = Color(0xFF161616);
  static const Color textSecondary = Color(0xFF666666);
  static const Color borderColor = Color(0xFFE8E8E8);
  static const Color backgroundColor = Colors.white;
  static const double maxContentWidth = 1240;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _SmoothWheelScrollController _scrollController;
  final GlobalKey _categorySectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController = _SmoothWheelScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollToCategories() async {
    final BuildContext? targetContext = _categorySectionKey.currentContext;
    if (targetContext == null) return;

    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
      alignment: 0.04,
    );
  }

  void _openCategory(String categoryName) {
    String categoryId;

    switch (categoryName) {
      case 'Toys':
        categoryId = 'toys';
        break;

      case 'Home Decor':
        categoryId = 'home_decor';
        break;

      case 'Gift Articles':
        categoryId = 'gift_articles';
        break;

      case '3D Miniatures':
        categoryId = '3d_miniatures';
        break;

      default:
        categoryId = 'toys';
    }

    context.push(
      AppRoutes.categoryProductListingScreen,
      extra: categoryId,
    );
  }

  Future<void> _scrollToTop() async {
    if (!_scrollController.hasClients) return;

    await _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.backgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final bool isMobile = width < 700;
          final bool isTablet = width >= 700 && width < 1100;

          return DefaultTextStyle(
            style: GoogleFonts.inter(
              fontSize: 15,
              color: HomeScreen.textPrimary,
            ),
            child: ScrollConfiguration(
              behavior: const _TendrilScrollBehavior(),
              child: ListView(
                controller: _scrollController,
                primary: false,
                padding: EdgeInsets.zero,
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  _Header(
                    isMobile: isMobile,
                    isTablet: isTablet,
                    onHomeTap: _scrollToTop,
                    onCategoriesTap: _scrollToCategories,
                  ),
                  _HeroSection(
                    isMobile: isMobile,
                    isTablet: isTablet,
                    onShopNow: _scrollToCategories,
                  ),
                  _FeaturesStrip(isMobile: isMobile),
                  _CategorySection(
                    key: _categorySectionKey,
                    isMobile: isMobile,
                    isTablet: isTablet,
                    onCategorySelected: _openCategory,
                  ),
                  _PopularProductsSection(
                    isMobile: isMobile,
                    isTablet: isTablet,
                  ),
                  _WhyChooseSection(
                    isMobile: isMobile,
                    isTablet: isTablet,
                  ),
                  _Footer(
                    isMobile: isMobile,
                    isTablet: isTablet,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


/// Smooths only mouse-wheel scrolling on Flutter Web.
///
/// The previous implementation animated each wheel event from the current
/// position. Rapid wheel events therefore kept cancelling one another.
/// This version accumulates wheel deltas into one target position and
/// continuously moves toward that target. Touch/drag scrolling is untouched.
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

// Start from the current target when the user is already scrolling.
    _wheelTarget ??= pixels;

// Accumulate wheel movement instead of starting a new animation
// from pixels for every event.
    _wheelTarget = (_wheelTarget! + delta).clamp(
      minScrollExtent,
      maxScrollExtent,
    );

    final double target = _wheelTarget!;

    _wheelTimer?.cancel();

// A short delay groups very rapid wheel events into a single movement,
// while still responding immediately enough for normal wheel scrolling.
    _wheelTimer = Timer(const Duration(milliseconds: 8), () {
      if (!hasPixels || !haveDimensions) {
        return;
      }

      animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      ).whenComplete(() {
// Only clear the target if no newer wheel event has changed it.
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
// Keep the clean Tendril design. No Android-style glow.
    return child;
  }
}

// ============================================================
// HEADER
// ============================================================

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
            color: HomeScreen.borderColor,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: HomeScreen.maxContentWidth,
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
                    active: true,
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
                      color: HomeScreen.textPrimary,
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
                color: HomeScreen.textPrimary,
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
                color: HomeScreen.primaryGreen,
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
                      ? HomeScreen.primaryGreen
                      : HomeScreen.textPrimary,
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
          color: HomeScreen.textPrimary,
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
    return AnimatedBuilder(
      animation: CartState(),
      builder: (context, child) {
        final int count = CartState().totalItemCount;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => context.go(AppRoutes.cartScreen),
              icon: const Icon(
                Icons.shopping_cart_outlined,
                size: 22,
                color: HomeScreen.textPrimary,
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
                    color: HomeScreen.primaryGreen,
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

class _HeroSection extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;
  final VoidCallback onShopNow;

  const _HeroSection({
    required this.isMobile,
    required this.isTablet,
    required this.onShopNow,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(
          22,
          38,
          22,
          28,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeroText(
              isMobile: true,
              onShopNow: onShopNow,
            ),
            const SizedBox(height: 22),
            const _HeroImage(),
          ],
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: HomeScreen.maxContentWidth,
        ),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 390,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 28 : 38,
            vertical: 26,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 48,
                child: _HeroText(
                  isMobile: false,
                  onShopNow: onShopNow,
                ),
              ),
              Expanded(
                flex: 52,
                child: Container(
                  alignment: Alignment.center,
                  child: const _HeroImage(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onShopNow;

  const _HeroText({
    required this.isMobile,
    required this.onShopNow,
  });

  @override
  Widget build(BuildContext context) {
    final double headingSize = isMobile ? 38 : 46;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'BRING YOUR IDEAS TO LIFE',
          style: TextStyle(
            color: HomeScreen.primaryGreen,
            fontSize: isMobile ? 15 : 17,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.3,
          ),
        ),

        const SizedBox(height: 15),

        RichText(
          text: TextSpan(
            style: GoogleFonts.inter(
              fontSize: headingSize,
              height: 1.16,
              fontWeight: FontWeight.w600,
              color: HomeScreen.textPrimary,
            ),
            children: const [
              TextSpan(
                text: 'Premium 3D Printed\nProducts, ',
              ),
              TextSpan(
                text: 'Made for You',
                style: TextStyle(
                  color: HomeScreen.primaryGreen,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 17),

        Text(
          'High quality 3D printed products with\n'
              'precision and perfection.',
          style: TextStyle(
            fontSize: isMobile ? 15 : 17,
            height: 1.7,
            color: HomeScreen.textSecondary,
          ),
        ),

        const SizedBox(height: 23),

        ElevatedButton.icon(
          onPressed: onShopNow,
          icon: const Icon(
            Icons.shopping_bag_outlined,
            size: 17,
          ),
          label: const Text(
            'Shop Now',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: HomeScreen.primaryGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// HERO IMAGE
// ============================================================

class _HeroImage extends StatelessWidget {
  const _HeroImage();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/hero_vase.png',
      width: double.infinity,
      height: 370,
      fit: BoxFit.contain,
      errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
          ) {
        return Container(
          height: 300,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_outlined,
            size: 80,
            color: Color(0xFFCCCCCC),
          ),
        );
      },
    );
  }
}

// ============================================================
// FEATURES STRIP
// ============================================================

class _FeaturesStrip extends StatelessWidget {
  final bool isMobile;

  const _FeaturesStrip({
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final List<_FeatureData> items = [
      const _FeatureData(
        icon: Icons.verified_outlined,
        title: 'High Quality',
        subtitle: 'Precision Prints',
      ),
      const _FeatureData(
        icon: Icons.credit_card_outlined,
        title: 'Secure Payments',
        subtitle: '100% Safe & Secure',
      ),
      const _FeatureData(
        icon: Icons.local_shipping_outlined,
        title: 'Fast Delivery',
        subtitle: 'On-time, Every Time',
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: HomeScreen.borderColor,
          ),
          bottom: BorderSide(
            color: HomeScreen.borderColor,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: 17,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: HomeScreen.maxContentWidth,
          ),
          child: isMobile
              ? Column(
            children: items.map(
                  (item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 7,
                  ),
                  child: _FeatureItem(
                    data: item,
                  ),
                );
              },
            ).toList(),
          )
              : Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceAround,
            children: items.map(
                  (item) {
                return _FeatureItem(
                  data: item,
                );
              },
            ).toList(),
          ),
        ),
      ),
    );
  }
}

class _FeatureData {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

class _FeatureItem extends StatelessWidget {
  final _FeatureData data;

  const _FeatureItem({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          data.icon,
          color: HomeScreen.primaryGreen,
          size: 25,
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: HomeScreen.textPrimary,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              data.subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: HomeScreen.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================
// CATEGORY SECTION
// ============================================================

class _CategorySection extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;
  final ValueChanged<String> onCategorySelected;

  const _CategorySection({
    super.key,
    required this.isMobile,
    required this.isTablet,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final List<_CategoryData> categories = [
      const _CategoryData(
        name: 'Toys',
        subtitle: 'Fun & Creative',
        image: 'https://images.unsplash.com/photo-1596461404969-9ae70f2830c1?auto=format&fit=crop&w=900&q=85',
      ),
      const _CategoryData(
        name: 'Home Decor',
        subtitle: 'Decorate Your Space',
        image: 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?auto=format&fit=crop&w=900&q=85',
      ),
      const _CategoryData(
        name: 'Gift Articles',
        subtitle: 'Perfect for Gifting',
        image: 'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?auto=format&fit=crop&w=900&q=85',
      ),
      const _CategoryData(
        name: '3D Miniatures',
        subtitle: 'For Collectors & Gamers',
        image: 'https://images.unsplash.com/photo-1550745165-9bc0b252726f?auto=format&fit=crop&w=900&q=85',
      ),
    ];

    int columns;

    if (isMobile) {
      columns = 1;
    } else if (isTablet) {
      columns = 2;
    } else {
      columns = 4;
    }

    return _SectionContainer(
      child: Column(
        children: [
          const _SectionTitle(
            title: 'Shop By Category',
            subtitle:
            'Explore our wide range of 3D printed products',
          ),

          const SizedBox(height: 28),

          GridView.builder(
            shrinkWrap: true,
            physics:
            const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate:
            SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio:
              isMobile ? 1.35 : 0.86,
            ),
            itemBuilder: (
                BuildContext context,
                int index,
                ) {
              final _CategoryData category =
              categories[index];

              return _CategoryCard(
                data: category,
                onTap: () => onCategorySelected(category.name),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryData {
  final String name;
  final String subtitle;
  final String image;

  const _CategoryData({
    required this.name,
    required this.subtitle,
    required this.image,
  });
}

class _CategoryCard extends StatelessWidget {
  final _CategoryData data;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: HomeScreen.borderColor,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Image.network(
                  data.image,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  loadingBuilder: (
                      BuildContext context,
                      Widget child,
                      ImageChunkEvent? loadingProgress,
                      ) {
                    if (loadingProgress == null) {
                      return child;
                    }
                    return const Center(
                      child: SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: HomeScreen.primaryGreen,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                      ) {
                    return const Icon(
                      Icons.image_outlined,
                      size: 60,
                      color: Color(0xFFCCCCCC),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              data.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: HomeScreen.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              data.subtitle,
              style: const TextStyle(
                fontSize: 12.5,
                color: HomeScreen.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: onTap,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Shop Now',
                    style: TextStyle(
                      color: HomeScreen.primaryGreen,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: HomeScreen.primaryGreen,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// POPULAR PRODUCTS
// ============================================================

class _PopularProductsSection extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;

  const _PopularProductsSection({
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final List<ProductModel> products = [
      const ProductModel(
        itemId: 'TYS001',
        itemName: 'Articulated Dragon',
        description: 'Articulated 3D printed dragon toy.',
        imageUrl:
        'https://images.unsplash.com/photo-1596461404969-9ae70f2830c1?auto=format&fit=crop&w=900&q=85',
        semanticLabel: 'Articulated Dragon 3D printed toy',
        dimensions: '12 x 8 x 6 cm',
        material: 'PLA',
        price: 1299,
        categoryId: 'toys',
        categoryName: 'Toys',
      ),

      const ProductModel(
        itemId: 'TYS002',
        itemName: 'Flexi Octopus',
        description: 'Flexible 3D printed octopus toy.',
        imageUrl:
        'https://images.unsplash.com/photo-1534791547706-8b0f5c0b7a7a?auto=format&fit=crop&w=900&q=85',
        semanticLabel: 'Flexi Octopus 3D printed toy',
        dimensions: '10 x 10 x 6 cm',
        material: 'PLA',
        price: 699,
        categoryId: 'toys',
        categoryName: 'Toys',
      ),

      const ProductModel(
        itemId: 'TYS003',
        itemName: 'Spinning Top',
        description: '3D printed spinning top.',
        imageUrl:
        'https://images.unsplash.com/photo-1560961911-ba7ef651a56c?auto=format&fit=crop&w=900&q=85',
        semanticLabel: 'Spinning Top 3D printed toy',
        dimensions: '5.5 x 5.5 cm',
        material: 'PLA',
        price: 249,
        categoryId: 'toys',
        categoryName: 'Toys',
      ),

      const ProductModel(
        itemId: 'TYS004',
        itemName: 'Push & Go Car',
        description: '3D printed push and go car.',
        imageUrl:
        'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?auto=format&fit=crop&w=900&q=85',
        semanticLabel: 'Push and Go Car 3D printed toy',
        dimensions: '8 x 6 x 6 cm',
        material: 'PLA',
        price: 299,
        categoryId: 'toys',
        categoryName: 'Toys',
      ),

      const ProductModel(
        itemId: 'HD002',
        itemName: 'Geometric Planter',
        description: 'Modern geometric 3D printed planter.',
        imageUrl:
        'https://images.unsplash.com/photo-1610701596007-11502861dcfa?auto=format&fit=crop&w=900&q=85',
        semanticLabel: 'Geometric Planter',
        dimensions: '10 x 10 x 9 cm',
        material: 'PLA',
        price: 599,
        categoryId: 'home-decor',
        categoryName: 'Home Decor',
      ),

      const ProductModel(
        itemId: 'GA001',
        itemName: 'Spiral Fidget Toy',
        description: 'Fun spiral 3D printed fidget toy.',
        imageUrl:
        'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=85',
        semanticLabel: 'Spiral Fidget Toy',
        dimensions: '6 x 6 x 6 cm',
        material: 'PLA',
        price: 399,
        categoryId: 'gadgets',
        categoryName: 'Gadgets',
      ),
    ];

    int columns;

    if (isMobile) {
      columns = 2;
    } else if (isTablet) {
      columns = 3;
    } else {
      columns = 6;
    }

    return _SectionContainer(
      child: Column(
        children: [
          Row(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Popular Products',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: HomeScreen.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Best selling 3D printed products',
                      style: TextStyle(
                        fontSize: 12.5,
                        color:
                        HomeScreen.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              if (!isMobile)
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                    HomeScreen.primaryGreen,
                    side: const BorderSide(
                      color:
                      HomeScreen.primaryGreen,
                    ),
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 12.5,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 18),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isMobile ? 0.62 : 0.68,
            ),
            itemBuilder: (
                BuildContext context,
                int index,
                ) {
              final ProductModel product = products[index];

              return _ProductCard(
                product: product,
              );
            },
          ),

          if (isMobile) ...[
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor:
                HomeScreen.primaryGreen,
                side: const BorderSide(
                  color:
                  HomeScreen.primaryGreen,
                ),
              ),
              child: const Text(
                'View All Products',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductData {
  final String itemId;
  final String name;
  final String dimensions;
  final String price;
  final String image;

  const _ProductData({
    required this.itemId,
    required this.name,
    required this.dimensions,
    required this.price,
    required this.image,
  });
}

// ============================================================
// CART STATE
// ============================================================
//
// Temporary client-side cart for the current app session.
// The cart screen can read CartStore.instance.items later.
// This can be replaced with Firebase/Firestore persistence without
// changing the product-card UI.




class _ProductCard extends StatefulWidget {
  final ProductModel product;

  const _ProductCard({
    required this.product,
  });

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  int quantity = 1;

  void _increaseQuantity() {
    setState(() {
      quantity++;
    });
  }

  void _decreaseQuantity() {
    if (quantity <= 1) return;

    setState(() {
      quantity--;
    });
  }

  void _addToCart() {
    CartState().addProduct(
      widget.product,
      quantity: quantity,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            quantity == 1
                ? '${widget.product.itemName} added to cart'
                : '$quantity × ${widget.product.itemName} added to cart',
          ),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'View Cart',
            onPressed: () {
              context.go(AppRoutes.cartScreen);
            },
          ),
        ),
      );
  }

  void _buyNow() {
    CartState().addProduct(
      widget.product,
      quantity: quantity,
    );

    if (!mounted) return;

    context.go(AppRoutes.cartScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: HomeScreen.borderColor,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: Image.network(
                    widget.product.imageUrl,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    loadingBuilder: (
                        BuildContext context,
                        Widget child,
                        ImageChunkEvent? loadingProgress,
                        ) {
                      if (loadingProgress == null) {
                        return child;
                      }

                      return const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: HomeScreen.primaryGreen,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                        ) {
                      return const Icon(
                        Icons.image_outlined,
                        size: 50,
                        color: Color(0xFFCCCCCC),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 27,
                    height: 27,
                    decoration: const BoxDecoration(
                      color: HomeScreen.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _addToCart,
                      padding: EdgeInsets.zero,
                      tooltip: 'Add to cart',
                      icon: const Icon(
                        Icons.shopping_cart_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.product.itemId,
            style: const TextStyle(
              fontSize: 12,
              color: HomeScreen.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.product.itemName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: HomeScreen.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.product.dimensions,
            style: const TextStyle(
              fontSize: 12,
              color: HomeScreen.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '₹${widget.product.price.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: HomeScreen.textPrimary,
            ),
          ),
          const SizedBox(height: 7),

          // Quantity
          Container(
            height: 34,
            decoration: BoxDecoration(
              border: Border.all(
                color: HomeScreen.borderColor,
              ),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _decreaseQuantity,
                    child: const Center(
                      child: Icon(
                        Icons.remove,
                        size: 13,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: double.infinity,
                  color: HomeScreen.borderColor,
                ),
                SizedBox(
                  width: 30,
                  child: Center(
                    child: Text(
                      '$quantity',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: double.infinity,
                  color: HomeScreen.borderColor,
                ),
                Expanded(
                  child: InkWell(
                    onTap: _increaseQuantity,
                    child: const Center(
                      child: Icon(
                        Icons.add,
                        size: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Add to Cart
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: _addToCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeScreen.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: const Text(
                'Add to Cart',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 7),

          // Buy Now
          SizedBox(
            width: double.infinity,
            height: 36,
            child: OutlinedButton(
              onPressed: _buyNow,
              style: OutlinedButton.styleFrom(
                foregroundColor: HomeScreen.primaryGreen,
                side: const BorderSide(
                  color: HomeScreen.primaryGreen,
                ),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: const Text(
                'Buy Now',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WHY CHOOSE
// ============================================================

class _WhyChooseSection extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;

  const _WhyChooseSection({
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final List<_WhyData> items = [
      const _WhyData(
        icon: Icons.workspace_premium_outlined,
        title: 'Premium Quality',
        subtitle: 'Best quality 3D prints',
      ),
      const _WhyData(
        icon: Icons.inventory_2_outlined,
        title: 'Wide Range',
        subtitle: 'Products for every need',
      ),
      const _WhyData(
        icon: Icons.verified_user_outlined,
        title: 'Secure Payments',
        subtitle: '100% safe & secure',
      ),
      const _WhyData(
        icon: Icons.local_shipping_outlined,
        title: 'Fast Delivery',
        subtitle: 'On-time delivery',
      ),
      const _WhyData(
        icon: Icons.headset_mic_outlined,
        title: 'Customer Support',
        subtitle: "We're here to help",
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: HomeScreen.borderColor,
          ),
          bottom: BorderSide(
            color: HomeScreen.borderColor,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: HomeScreen.maxContentWidth,
          ),
          child: Column(
            children: [
              Text(
                'Why Choose Tendril 3D Labs?',
                style: TextStyle(
                  fontSize: isMobile ? 22 : 25,
                  fontWeight: FontWeight.w600,
                  color: HomeScreen.textPrimary,
                ),
              ),

              const SizedBox(height: 25),

              if (isMobile)
                Column(
                  children: items.map(
                        (item) {
                      return Padding(
                        padding:
                        const EdgeInsets.symmetric(
                          vertical: 9,
                        ),
                        child: _WhyItem(
                          data: item,
                        ),
                      );
                    },
                  ).toList(),
                )
              else
                Row(
                  children: items.map(
                        (item) {
                      return Expanded(
                        child: _WhyItem(
                          data: item,
                        ),
                      );
                    },
                  ).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhyData {
  final IconData icon;
  final String title;
  final String subtitle;

  const _WhyData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

class _WhyItem extends StatelessWidget {
  final _WhyData data;

  const _WhyItem({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment:
      MainAxisAlignment.center,
      children: [
        Icon(
          data.icon,
          color: HomeScreen.primaryGreen,
          size: 30,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: HomeScreen.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: HomeScreen.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// FOOTER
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
            maxWidth: HomeScreen.maxContentWidth,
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
                color: HomeScreen.borderColor,
              ),

              const SizedBox(height: 15),

              Text(
                '© 2025 Tendril 3D Labs. All rights reserved.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: HomeScreen.textSecondary,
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
            color: HomeScreen.textSecondary,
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
        color: HomeScreen.textPrimary,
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
            color: HomeScreen.textPrimary,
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
                    HomeScreen.textSecondary,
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
            color: HomeScreen.textPrimary,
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
            color: HomeScreen.textSecondary,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                color:
                HomeScreen.textSecondary,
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

class _SectionContainer extends StatelessWidget {
  final Widget child;

  const _SectionContainer({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: HomeScreen.maxContentWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 38,
          ),
          child: child,
        ),
      ),
    );
  }
}

// ============================================================
// SECTION TITLE
// ============================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: HomeScreen.textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: HomeScreen.textSecondary,
          ),
        ),
      ],
    );
  }
}
