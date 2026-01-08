import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class ProductService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _productsCollection = _firestore.collection('products');

  /// Fetch all products from Firestore
  static Future<List<Product>> getAllProducts() async {
    try {
      final snapshot = await _productsCollection.get();
      if (snapshot.docs.isEmpty) {
        // Return local products if Firestore is empty
        return Product.allProducts;
      }
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching products: $e');
      // Fallback to local products
      return Product.allProducts;
    }
  }

  /// Fetch products by category
  static Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final snapshot = await _productsCollection
          .where('category', isEqualTo: category)
          .get();
      if (snapshot.docs.isEmpty) {
        return Product.allProducts.where((p) => p.category == category).toList();
      }
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching products by category: $e');
      return Product.allProducts.where((p) => p.category == category).toList();
    }
  }

  /// Fetch products by category and subcategory
  static Future<List<Product>> getProductsBySubCategory(String category, String subCategory) async {
    try {
      final snapshot = await _productsCollection
          .where('category', isEqualTo: category)
          .where('subCategory', isEqualTo: subCategory)
          .get();
      if (snapshot.docs.isEmpty) {
        return Product.allProducts
            .where((p) => p.category == category && p.subCategory == subCategory)
            .toList();
      }
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching products: $e');
      return Product.allProducts
          .where((p) => p.category == category && p.subCategory == subCategory)
          .toList();
    }
  }

  /// Search products by name
  static Future<List<Product>> searchProducts(String query) async {
    try {
      // Firestore doesn't support full-text search, so we filter locally
      final allProducts = await getAllProducts();
      final lowerQuery = query.toLowerCase();
      return allProducts.where((p) => 
        p.name.toLowerCase().contains(lowerQuery) ||
        p.brand.toLowerCase().contains(lowerQuery) ||
        p.description.toLowerCase().contains(lowerQuery)
      ).toList();
    } catch (e) {
      debugPrint('Error searching products: $e');
      return [];
    }
  }

  /// Get a single product by ID
  static Future<Product?> getProductById(String productId) async {
    try {
      final doc = await _productsCollection.doc(productId).get();
      if (doc.exists) {
        return Product.fromFirestore(doc);
      }
      // Try local products
      return Product.allProducts.firstWhere(
        (p) => p.id == productId,
        orElse: () => throw Exception('Product not found'),
      );
    } catch (e) {
      debugPrint('Error fetching product: $e');
      return null;
    }
  }

  /// Upload local products to Firestore (one-time migration)
  static Future<void> uploadLocalProducts() async {
    try {
      debugPrint('Starting upload of ${Product.allProducts.length} products...');
      
      int successCount = 0;
      int errorCount = 0;
      
      for (final product in Product.allProducts) {
        try {
          await _productsCollection.doc(product.id).set(product.toFirestore());
          successCount++;
          if (successCount % 10 == 0) {
            debugPrint('Uploaded $successCount products...');
          }
        } catch (e) {
          errorCount++;
          debugPrint('Error uploading product ${product.id}: $e');
        }
      }
      
      debugPrint('Upload complete! Success: $successCount, Errors: $errorCount');
    } catch (e) {
      debugPrint('Error uploading products: $e');
      rethrow; // Rethrow to show error in UI
    }
  }
}

