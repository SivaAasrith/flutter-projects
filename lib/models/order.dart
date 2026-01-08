enum OrderStatus {
  pending,
  confirmed,
  shipped,
  outForDelivery,
  delivered,
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }

  int get stepIndex {
    switch (this) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.confirmed:
        return 1;
      case OrderStatus.shipped:
        return 2;
      case OrderStatus.outForDelivery:
        return 3;
      case OrderStatus.delivered:
        return 4;
    }
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final String imageUrl;
  final int price;
  final int quantity;
  final String? size;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    this.size,
  });

  int get total => price * quantity;
}

/* ===================== TRACKING EVENT ===================== */
class TrackingEvent {
  final OrderStatus status;
  final DateTime timestamp;
  final String description;
  final String? location;

  TrackingEvent({
    required this.status,
    required this.timestamp,
    required this.description,
    this.location,
  });
}

class Order {
  final String id;
  final List<OrderItem> items;
  final OrderStatus status;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final DateTime? estimatedDelivery;
  final int subtotal;
  final int discount;
  final int total;
  final String? couponCode;
  final String deliveryAddress;
  final List<TrackingEvent> trackingHistory;

  Order({
    required this.id,
    required this.items,
    required this.status,
    required this.orderDate,
    this.deliveryDate,
    this.estimatedDelivery,
    required this.subtotal,
    this.discount = 0,
    required this.total,
    this.couponCode,
    required this.deliveryAddress,
    List<TrackingEvent>? trackingHistory,
  }) : trackingHistory = trackingHistory ?? [];

  static List<Order> get mockOrders => [
    Order(
      id: 'ORD-2026-001',
      items: [
        OrderItem(
          productId: '1',
          productName: 'Classic White Sneakers',
          imageUrl: 'https://images.unsplash.com/photo-1549298916-b41d501d3772',
          price: 2999,
          quantity: 1,
          size: 'UK 9',
        ),
        OrderItem(
          productId: '2',
          productName: 'Navy Blue Polo Shirt',
          imageUrl: 'https://images.unsplash.com/photo-1625910513413-5fc34e777f6f',
          price: 1499,
          quantity: 2,
          size: 'L',
        ),
      ],
      status: OrderStatus.delivered,
      orderDate: DateTime.now().subtract(const Duration(days: 10)),
      deliveryDate: DateTime.now().subtract(const Duration(days: 5)),
      estimatedDelivery: DateTime.now().subtract(const Duration(days: 5)),
      subtotal: 5997,
      discount: 599,
      total: 5398,
      couponCode: 'SAVE10',
      deliveryAddress: '123 Main Street, Apartment 4B, Mumbai 400001',
      trackingHistory: [
        TrackingEvent(
          status: OrderStatus.pending,
          timestamp: DateTime.now().subtract(const Duration(days: 10)),
          description: 'Order placed successfully',
          location: 'Mumbai',
        ),
        TrackingEvent(
          status: OrderStatus.confirmed,
          timestamp: DateTime.now().subtract(const Duration(days: 9, hours: 12)),
          description: 'Order confirmed by seller',
          location: 'Mumbai Warehouse',
        ),
        TrackingEvent(
          status: OrderStatus.shipped,
          timestamp: DateTime.now().subtract(const Duration(days: 7)),
          description: 'Package shipped via Express Delivery',
          location: 'Mumbai Hub',
        ),
        TrackingEvent(
          status: OrderStatus.outForDelivery,
          timestamp: DateTime.now().subtract(const Duration(days: 5, hours: 6)),
          description: 'Out for delivery',
          location: 'Local Delivery Hub',
        ),
        TrackingEvent(
          status: OrderStatus.delivered,
          timestamp: DateTime.now().subtract(const Duration(days: 5)),
          description: 'Delivered successfully',
          location: 'Mumbai',
        ),
      ],
    ),
    Order(
      id: 'ORD-2026-002',
      items: [
        OrderItem(
          productId: '5',
          productName: 'Premium Leather Watch',
          imageUrl: 'https://images.unsplash.com/photo-1524805444758-089113d48a6d',
          price: 4999,
          quantity: 1,
        ),
      ],
      status: OrderStatus.shipped,
      orderDate: DateTime.now().subtract(const Duration(days: 3)),
      estimatedDelivery: DateTime.now().add(const Duration(days: 2)),
      subtotal: 4999,
      total: 4999,
      deliveryAddress: '123 Main Street, Apartment 4B, Mumbai 400001',
      trackingHistory: [
        TrackingEvent(
          status: OrderStatus.pending,
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          description: 'Order placed successfully',
          location: 'Mumbai',
        ),
        TrackingEvent(
          status: OrderStatus.confirmed,
          timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 18)),
          description: 'Order confirmed',
          location: 'Delhi Warehouse',
        ),
        TrackingEvent(
          status: OrderStatus.shipped,
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          description: 'Package in transit',
          location: 'Jaipur Sorting Facility',
        ),
      ],
    ),
    Order(
      id: 'ORD-2026-003',
      items: [
        OrderItem(
          productId: '8',
          productName: 'Summer Floral Dress',
          imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1',
          price: 2499,
          quantity: 1,
          size: 'M',
        ),
      ],
      status: OrderStatus.confirmed,
      orderDate: DateTime.now().subtract(const Duration(days: 1)),
      subtotal: 2499,
      discount: 250,
      total: 2249,
      couponCode: 'FLAT100',
      deliveryAddress: '123 Main Street, Apartment 4B, Mumbai 400001',
    ),
  ];
}
