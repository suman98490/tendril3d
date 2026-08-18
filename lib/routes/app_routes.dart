import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../presentation/cart_screen/cart_screen.dart';
import '../presentation/category_product_listing_screen/category_product_listing_screen.dart';
import '../presentation/delivery_address_screen/delivery_address_screen.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/order_confirmation_screen/order_confirmation_screen.dart';
import '../presentation/product_detail_screen/product_detail_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String homeScreen = '/home-screen';
  static const String categoryProductListingScreen =
      '/category-product-listing-screen';
  static const String productDetailScreen = '/product-detail-screen';
  static const String cartScreen = '/cart-screen';
  static const String deliveryAddressScreen = '/delivery-address-screen';
  static const String orderConfirmationScreen = '/order-confirmation-screen';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.initial,
  routes: [
    GoRoute(
      path: AppRoutes.initial,
      pageBuilder: (context, state) => _fadePage(
        child: const HomeScreen(),
        duration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.homeScreen,
      pageBuilder: (context, state) => _fadePage(
        child: const HomeScreen(),
        duration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.categoryProductListingScreen,
      pageBuilder: (context, state) {
        final extra = state.extra;
        final String categoryId = extra is String && extra.isNotEmpty
            ? extra
            : 'toys';

        return _slideFadePage(
          child: CategoryProductListingScreen(
            categoryId: categoryId,
          ),
          duration: const Duration(milliseconds: 280),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.productDetailScreen,
      pageBuilder: (context, state) {
        final extra = state.extra;
        final String productId =
        extra is String && extra.isNotEmpty ? extra : 'TYS001';

        return _slideFadePage(
          child: ProductDetailScreen(
            productId: productId,
          ),
          duration: const Duration(milliseconds: 280),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.cartScreen,
      pageBuilder: (context, state) => _slideFadePage(
        child: const CartScreen(),
        duration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.deliveryAddressScreen,
      pageBuilder: (context, state) => _slideFadePage(
        child: const DeliveryAddressScreen(),
        duration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.orderConfirmationScreen,
      pageBuilder: (context, state) {
        final extra = state.extra;
        final String orderId = extra is String && extra.isNotEmpty
            ? extra
            : 'T3D2608170001';

        return _fadePage(
          child: OrderConfirmationScreen(
            orderId: orderId,
          ),
          duration: const Duration(milliseconds: 350),
        );
      },
    ),
  ],
);

CustomTransitionPage<T> _fadePage<T>({
  required Widget child,
  required Duration duration,
}) {
  return CustomTransitionPage<T>(
    child: child,
    transitionDuration: duration,
    transitionsBuilder:
        (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
        child: child,
      );
    },
  );
}

CustomTransitionPage<T> _slideFadePage<T>({
  required Widget child,
  required Duration duration,
}) {
  return CustomTransitionPage<T>(
    child: child,
    transitionDuration: duration,
    transitionsBuilder:
        (context, animation, secondaryAnimation, child) {
      final position = Tween<Offset>(
        begin: const Offset(0.04, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
      );

      return SlideTransition(
        position: position,
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      );
    },
  );
}
