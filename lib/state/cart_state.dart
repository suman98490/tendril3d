import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

// TODO: Replace with Riverpod/Bloc for production

class CartState extends ChangeNotifier {
  static final CartState _instance = CartState._internal();
  factory CartState() => _instance;
  CartState._internal();

  final List<CartItemModel> _items = [];

  List<CartItemModel> get items => List.unmodifiable(_items);

  int get totalItemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0, (sum, item) => sum + item.total);

  double get shippingCost => _items.isEmpty ? 0 : 100.0;

  double get packagingCost => _items.isEmpty ? 0 : 50.0;

  double get discountAmount {
    if (_appliedCoupon == 'WELCOME10' && subtotal > 0) {
      return (subtotal * 0.1).roundToDouble();
    }
    return 0;
  }

  double get grandTotal =>
      subtotal + shippingCost + packagingCost - discountAmount;

  final String _appliedCoupon = 'WELCOME10';
  String get appliedCoupon => _appliedCoupon;

  bool get isEmpty => _items.isEmpty;

  void addProduct(ProductModel product, {int quantity = 1}) {
    final existingIndex = _items.indexWhere(
      (i) => i.product.itemId == product.itemId,
    );
    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItemModel(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void updateQuantity(String itemId, int newQuantity) {
    final index = _items.indexWhere((i) => i.product.itemId == itemId);
    if (index >= 0) {
      if (newQuantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = newQuantity;
      }
      notifyListeners();
    }
  }

  void removeItem(String itemId) {
    _items.removeWhere((i) => i.product.itemId == itemId);
    notifyListeners();
  }

  int getQuantityForProduct(String itemId) {
    try {
      return _items.firstWhere((i) => i.product.itemId == itemId).quantity;
    } catch (_) {
      return 0;
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
