import 'package:flutter/material.dart';
import '../models/product.dart';

/* ===================== CART ITEM ===================== */
class CartItem {
  final Product product;
  String? selectedSize;
  int quantity;

  CartItem({
    required this.product,
    this.selectedSize,
    this.quantity = 1,
  });
}

/* ===================== CART PROVIDER ===================== */
class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;

  /* ===================== ADD TO CART ===================== */
  void addToCart(Product product, {String? size}) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = CartItem(
        product: product,
        selectedSize: size,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  /* ===================== REMOVE ITEM ===================== */
  void removeFromCart(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  /* ===================== INCREASE QUANTITY ===================== */
  void increaseQuantity(String productId) {
    _items[productId]!.quantity += 1;
    notifyListeners();
  }

  /* ===================== DECREASE QUANTITY ===================== */
  void decreaseQuantity(String productId) {
    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  /* ===================== TOTAL ITEMS ===================== */
  int get totalItems {
    int total = 0;
    _items.forEach((_, item) {
      total += item.quantity;
    });
    return total;
  }

  /* ===================== TOTAL PRICE ===================== */
  int get totalPrice {
    int total = 0;
    _items.forEach((_, item) {
      total += item.product.price * item.quantity;
    });
    return total;
  }

  /* ===================== CLEAR CART ===================== */
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
