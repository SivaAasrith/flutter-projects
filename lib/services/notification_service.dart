import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _notifications.initialize(settings);
  }

  Future<void> showOrderUpdate({
    required String orderId,
    required String status,
    String? description,
  }) async {
    await _notifications.show(
      orderId.hashCode,
      '📦 Order Update',
      '$status - Order $orderId${description != null ? ': $description' : ''}',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'order_updates',
          'Order Updates',
          channelDescription: 'Notifications for order status changes',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> showPromotion({
    required String title,
    required String message,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '🎉 $title',
      message,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'promotions',
          'Promotions & Offers',
          channelDescription: 'Special offers and promotional notifications',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> showFlashSale({
    required String productName,
    required int discount,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '⚡ Flash Sale Alert!',
      '$productName is now $discount% off! Limited time only.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'flash_sales',
          'Flash Sales',
          channelDescription: 'Urgent flash sale notifications',
          importance: Importance.max,
          priority: Priority.max,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> showOrderConfirmation(String orderId) async {
    await showOrderUpdate(
      orderId: orderId,
      status: 'Order Confirmed',
      description: 'Your order has been placed successfully!',
    );
  }
}
