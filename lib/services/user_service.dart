import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _usersCollection = _firestore.collection('users');

  /// Create or update user profile
  static Future<bool> createOrUpdateUser({
    required String userId,
    required String email,
    String? displayName,
    String? phone,
    List<Map<String, dynamic>>? addresses,
  }) async {
    try {
      await _usersCollection.doc(userId).set({
        'email': email,
        'displayName': displayName ?? email.split('@').first,
        'phone': phone,
        'addresses': addresses ?? [],
        'updatedAt': Timestamp.now(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Error creating/updating user: $e');
      return false;
    }
  }

  /// Fetch user profile
  static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  /// Add address to user profile
  static Future<bool> addAddress({
    required String userId,
    required String title,
    required String address,
    bool isDefault = false,
  }) async {
    try {
      final newAddress = {
        'title': title,
        'address': address,
        'isDefault': isDefault.toString(),
      };

      await _usersCollection.doc(userId).update({
        'addresses': FieldValue.arrayUnion([newAddress]),
      });
      return true;
    } catch (e) {
      print('Error adding address: $e');
      return false;
    }
  }

  /// Update wishlist
  static Future<bool> updateWishlist({
    required String userId,
    required List<String> productIds,
  }) async {
    try {
      await _usersCollection.doc(userId).update({
        'wishlist': productIds,
      });
      return true;
    } catch (e) {
      print('Error updating wishlist: $e');
      return false;
    }
  }

  /// Get user's wishlist
  static Future<List<String>> getWishlist(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return List<String>.from(data['wishlist'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error fetching wishlist: $e');
      return [];
    }
  }

  /// Update cart
  static Future<bool> updateCart({
    required String userId,
    required List<Map<String, dynamic>> cartItems,
  }) async {
    try {
      await _usersCollection.doc(userId).update({
        'cart': cartItems,
      });
      return true;
    } catch (e) {
      print('Error updating cart: $e');
      return false;
    }
  }

  /// Get user's cart
  static Future<List<Map<String, dynamic>>> getCart(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return List<Map<String, dynamic>>.from(data['cart'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error fetching cart: $e');
      return [];
    }
  }
}
