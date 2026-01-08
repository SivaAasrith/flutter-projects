import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/order.dart';

class OrderService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _ordersCollection = _firestore.collection('orders');

  /// Create a new order in Firestore
  static Future<String?> createOrder(Order order, String userId) async {
    try {
      final docRef = await _ordersCollection.add({
        'userId': userId,
        'orderId': order.id,
        'items': order.items.map((item) => {
          'productId': item.productId,
          'productName': item.productName,
          'imageUrl': item.imageUrl,
          'price': item.price,
          'quantity': item.quantity,
          'size': item.size,
        }).toList(),
        'subtotal': order.subtotal,
        'discount': order.discount,
        'total': order.total,
        'deliveryAddress': order.deliveryAddress,
        'status': order.status.name,
        'orderDate': Timestamp.fromDate(order.orderDate),
        'couponCode': order.couponCode,
        'estimatedDelivery': order.estimatedDelivery != null 
            ? Timestamp.fromDate(order.estimatedDelivery!) 
            : null,
        'trackingHistory': order.trackingHistory.map((event) => {
          'status': event.status.name,
          'timestamp': Timestamp.fromDate(event.timestamp),
          'description': event.description,
          'location': event.location,
        }).toList(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  /// Fetch all orders for a user
  static Future<List<Order>> getUserOrders(String userId) async {
    try {
      final snapshot = await _ordersCollection
          .where('userId', isEqualTo: userId)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs.map((doc) => _orderFromFirestore(doc)).toList();
    } catch (e) {
      print('Error fetching orders: $e');
      // Return mock orders as fallback
      return Order.mockOrders;
    }
  }

  /// Get a single order by ID
  static Future<Order?> getOrderById(String orderId) async {
    try {
      final snapshot = await _ordersCollection
          .where('orderId', isEqualTo: orderId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return _orderFromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error fetching order: $e');
      return null;
    }
  }

  /// Update order status
  static Future<bool> updateOrderStatus(String orderId, OrderStatus newStatus, {String? description, String? location}) async {
    try {
      final snapshot = await _ordersCollection
          .where('orderId', isEqualTo: orderId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return false;

      final docRef = snapshot.docs.first.reference;
      final trackingEvent = {
        'status': newStatus.name,
        'timestamp': Timestamp.now(),
        'description': description ?? newStatus.label,
        'location': location,
      };

      await docRef.update({
        'status': newStatus.name,
        'trackingHistory': FieldValue.arrayUnion([trackingEvent]),
      });

      return true;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    }
  }

  /// Convert Firestore document to Order
  static Order _orderFromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    final items = (data['items'] as List<dynamic>).map((item) => OrderItem(
      productId: item['productId'] ?? '',
      productName: item['productName'] ?? '',
      imageUrl: item['imageUrl'] ?? '',
      price: (item['price'] ?? 0).toInt(),
      quantity: (item['quantity'] ?? 1).toInt(),
      size: item['size'],
    )).toList();

    final trackingHistory = (data['trackingHistory'] as List<dynamic>?)?.map((event) => TrackingEvent(
      status: OrderStatus.values.firstWhere(
        (s) => s.name == event['status'],
        orElse: () => OrderStatus.pending,
      ),
      timestamp: (event['timestamp'] as Timestamp).toDate(),
      description: event['description'] ?? '',
      location: event['location'],
    )).toList() ?? [];

    return Order(
      id: data['orderId'] ?? doc.id,
      items: items,
      subtotal: (data['subtotal'] ?? 0).toInt(),
      discount: (data['discount'] ?? 0).toInt(),
      total: (data['total'] ?? 0).toInt(),
      deliveryAddress: data['deliveryAddress'] ?? '',
      status: OrderStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => OrderStatus.pending,
      ),
      orderDate: data['orderDate'] != null 
          ? (data['orderDate'] as Timestamp).toDate() 
          : DateTime.now(),
      couponCode: data['couponCode'],
      estimatedDelivery: data['estimatedDelivery'] != null 
          ? (data['estimatedDelivery'] as Timestamp).toDate() 
          : null,
      trackingHistory: trackingHistory,
    );
  }
}
