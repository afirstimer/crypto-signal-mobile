import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    print('🔔 NOTIFICATION: Starting notification service initialization...');

    // Initialize Firebase Messaging
    print('🔔 NOTIFICATION: Requesting FCM permissions...');
    final permission = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    print('🔔 NOTIFICATION: FCM permission status: $permission');

    // Subscribe to signals topic for FCM notifications
    print('🔔 NOTIFICATION: Subscribing to FCM topics...');
    await subscribeToTopics();

    // Initialize Local Notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Set up message handlers
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Subscribe to topics
    await subscribeToTopics();

    _isInitialized = true;
  }

  Future<void> subscribeToTopics() async {
    try {
      print('🔔 NOTIFICATION: Attempting to subscribe to FCM topic: signals');
      await _firebaseMessaging.subscribeToTopic('signals');
      print('✅ NOTIFICATION: Successfully subscribed to FCM topic: signals');
      
      // Get and log FCM token
      final token = await getFCMToken();
      print('🔔 NOTIFICATION: FCM Token: $token');
    } catch (e) {
      print('❌ NOTIFICATION: Error subscribing to FCM topic: $e');
    }
  }

  Future<void> unsubscribeFromTopics() async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic('signals');
      print('✅ Successfully unsubscribed from FCM topic: signals');
    } catch (e) {
      print('❌ Error unsubscribing from FCM topic: $e');
    }
  }

  Future<String?> getFCMToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    print('📱 Received FCM foreground message: ${message.messageId}');
    print('📱 Message data: ${message.data}');
    print('📱 Message notification: ${message.notification?.title} - ${message.notification?.body}');
    
    // Show notification in system tray even when app is in foreground
    _showLocalNotification(message);
  }

  void _handleBackgroundMessage(RemoteMessage message) {
    print('📱 Received FCM background message: ${message.messageId}');
    print('📱 Message data: ${message.data}');
    print('📱 Message notification: ${message.notification?.title} - ${message.notification?.body}');
    
    // Show notification in system tray
    _showLocalNotification(message);
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification == null) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'trading_signals',
      'Trading Signals',
      channelDescription: 'Notifications for trading signals and alerts with sound',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF2196F3),
      playSound: true,
      enableVibration: true,
      showWhen: true,
      when: null,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      notification.title,
      notification.body,
      notificationDetails,
      payload: jsonEncode(data),
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      try {
        final data = jsonDecode(payload);
        final signalId = data['signal_id'];
        if (signalId != null) {
          // Navigate to signal details or history
          _navigateToSignal(signalId);
        }
      } catch (e) {
        print('Error parsing notification payload: $e');
      }
    }
  }

  void _navigateToSignal(String signalId) {
    // This will be handled by the main app navigation
    // You can use a global navigator key or event bus
    print('Navigate to signal: $signalId');
  }

  Future<void> showCustomNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'custom_trading',
      'Custom Trading Alerts',
      channelDescription: 'Custom trading notifications with sound',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF4CAF50),
      enableVibration: true,
      playSound: true,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      notificationDetails,
      payload: data != null ? jsonEncode(data) : null,
    );
  }

  Future<void> schedulePeriodicNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'periodic_trading',
      'Periodic Trading Updates',
      channelDescription: 'Periodic trading status updates',
      importance: Importance.low,
      priority: Priority.low,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    // Schedule a simple notification (removed zonedSchedule due to timezone dependency)
    await _localNotifications.show(
      0,
      'Trading Bot Status',
      'Bot is running and monitoring markets',
      notificationDetails,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _localNotifications.pendingNotificationRequests();
  }
}

// Top-level function for background message handling
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling background message: ${message.messageId}');
  // You can perform background tasks here
}
