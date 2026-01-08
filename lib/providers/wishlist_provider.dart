import 'package:flutter/material.dart';
import '../models/product.dart';

/* ===================== WISHLIST PROVIDER ===================== */
class WishlistProvider extends ChangeNotifier {
  final Map<String, Product> _favorites = {};

  Map<String, Product> get favorites => _favorites;

  /* ===================== ADD TO WISHLIST ===================== */
  void addToWishlist(Product product) {
    if (!_favorites.containsKey(product.id)) {
      _favorites[product.id] = product;
      notifyListeners();
    }
  }

  /* ===================== REMOVE FROM WISHLIST ===================== */
  void removeFromWishlist(String productId) {
    _favorites.remove(productId);
    notifyListeners();
  }

  /* ===================== TOGGLE FAVORITE ===================== */
  void toggleFavorite(Product product) {
    if (_favorites.containsKey(product.id)) {
      _favorites.remove(product.id);
    } else {
      _favorites[product.id] = product;
    }
    notifyListeners();
  }

  /* ===================== CHECK IF FAVORITE ===================== */
  bool isFavorite(String productId) {
    return _favorites.containsKey(productId);
  }

  /* ===================== TOTAL ITEMS ===================== */
  int get totalItems => _favorites.length;

  /* ===================== CLEAR WISHLIST ===================== */
  void clearWishlist() {
    _favorites.clear();
    notifyListeners();
  }
}
