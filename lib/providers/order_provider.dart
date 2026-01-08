import 'package:flutter/material.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  String? _currentUserId;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize with user ID and load orders from Firestore
  Future<void> initialize(String userId) async {
    _currentUserId = userId;
    await loadOrders();
  }

  /// Load orders from Firestore
  Future<void> loadOrders() async {
    if (_currentUserId == null) {
      _orders = [...Order.mockOrders];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await OrderService.getUserOrders(_currentUserId!);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load orders: $e';
      _isLoading = false;
      // Fallback to mock orders
      _orders = [...Order.mockOrders];
      notifyListeners();
    }
  }

  Order? getOrderById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Place a new order and save to Firestore
  Future<String> placeOrder({
    required List<CartItem> cartItems,
    required int subtotal,
    required int discount,
    required int total,
    String? couponCode,
    required String address,
  }) async {
    final orderId = 'ORD-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    
    final orderItems = cartItems.map((item) => OrderItem(
      productId: item.product.id,
      productName: item.product.name,
      imageUrl: item.product.imageUrl,
      price: item.product.price,
      quantity: item.quantity,
      size: item.selectedSize,
    )).toList();

    final order = Order(
      id: orderId,
      items: orderItems,
      status: OrderStatus.pending,
      orderDate: DateTime.now(),
      subtotal: subtotal,
      discount: discount,
      total: total,
      couponCode: couponCode,
      deliveryAddress: address,
      estimatedDelivery: DateTime.now().add(const Duration(days: 5)),
      trackingHistory: [
        TrackingEvent(
          status: OrderStatus.pending,
          timestamp: DateTime.now(),
          description: 'Order placed successfully',
          location: 'Online',
        ),
      ],
    );

    // Add to local list immediately for UI update
    _orders.insert(0, order);
    notifyListeners();

    // Save to Firestore in background
    if (_currentUserId != null) {
      try {
        final firestoreId = await OrderService.createOrder(order, _currentUserId!);
        if (firestoreId != null) {
          print('Order saved to Firestore: $firestoreId');
        }
      } catch (e) {
        print('Failed to save order to Firestore: $e');
        // Order is still in local list, user can continue
      }
    }

    return orderId;
  }

  /// Update order status (local and Firestore)
  Future<void> updateOrderStatus(String orderId, OrderStatus status, {String? description, String? location}) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      final oldOrder = _orders[index];
      
      // Create updated order with tracking history
      final newTracking = [...oldOrder.trackingHistory];
      newTracking.add(TrackingEvent(
        status: status,
        timestamp: DateTime.now(),
        description: description ?? status.label,
        location: location,
      ));

      _orders[index] = Order(
        id: oldOrder.id,
        items: oldOrder.items,
        status: status,
        orderDate: oldOrder.orderDate,
        deliveryDate: status == OrderStatus.delivered ? DateTime.now() : oldOrder.deliveryDate,
        subtotal: oldOrder.subtotal,
        discount: oldOrder.discount,
        total: oldOrder.total,
        couponCode: oldOrder.couponCode,
        deliveryAddress: oldOrder.deliveryAddress,
        estimatedDelivery: oldOrder.estimatedDelivery,
        trackingHistory: newTracking,
      );
      notifyListeners();

      // Update in Firestore
      await OrderService.updateOrderStatus(orderId, status, description: description, location: location);
    }
  }

  /// Get orders by status
  List<Order> getOrdersByStatus(OrderStatus status) {
    return _orders.where((o) => o.status == status).toList();
  }

  /// Get recent orders (last 30 days)
  List<Order> get recentOrders {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return _orders.where((o) => o.orderDate.isAfter(thirtyDaysAgo)).toList();
  }

  /// Clear user data on logout
  void clearOrders() {
    _orders = [];
    _currentUserId = null;
    _error = null;
    notifyListeners();
  }
}
