import 'package:flutter/material.dart';
import '../models/product.dart';

class RecentlyViewedProvider extends ChangeNotifier {
  final List<Product> _recentlyViewed = [];
  static const int _maxItems = 20;

  List<Product> get recentlyViewed => List.unmodifiable(_recentlyViewed);

  void addProduct(Product product) {
    // Remove if already exists to avoid duplicates
    _recentlyViewed.removeWhere((p) => p.id == product.id);
    
    // Add to beginning of list
    _recentlyViewed.insert(0, product);
    
    // Trim to max items
    if (_recentlyViewed.length > _maxItems) {
      _recentlyViewed.removeLast();
    }
    
    notifyListeners();
  }

  void clearHistory() {
    _recentlyViewed.clear();
    notifyListeners();
  }
}
