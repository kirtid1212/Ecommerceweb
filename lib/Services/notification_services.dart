import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/notification_model.dart';
import '../core/api_constants.dart';
import 'base_api_service.dart';

class FirebaseNotificationService {
  FirebaseNotificationService._internal();
  static final FirebaseNotificationService instance =
      FirebaseNotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ StreamController for notifications
  final StreamController<List<AppNotification>> _controller =
      StreamController<List<AppNotification>>.broadcast();

  // ✅ CACHE the current notifications
  List<AppNotification> _cachedNotifications = [];

  // ✅ Direct access to stream (no caching layer needed)
  Stream<List<AppNotification>> get notificationsStream => _controller.stream;

  // ✅ GET CACHED NOTIFICATIONS IMMEDIATELY
  List<AppNotification> getCurrentNotifications() {
    debugPrint('📦 Returning cached notifications: ${_cachedNotifications.length}');
    return List.from(_cachedNotifications);
  }

  StreamSubscription<QuerySnapshot>? _firestoreSub;
  bool _initialized = false;

  /// 🔥 INITIALIZE (SAFE + IDEMPOTENT)
  Future<void> initialize() async {
    if (_initialized) {
      debugPrint('⚠️ Notification service already initialized');
      return;
    }
    _initialized = true;

    try {
      debugPrint('🔔 Initializing Firebase Notification Service...');
      debugPrint('   Platform: ${kIsWeb ? 'Web' : 'Mobile'}');
      
      // Request permission
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      debugPrint('✅ Notification permission: ${settings.authorizationStatus}');

      // Subscribe to topics (only for mobile)
      if (!kIsWeb) {
        try {
          // Removed product and category topic subscriptions
          debugPrint('✅ Topic subscriptions removed');
        } catch (e) {
          debugPrint('⚠️ Error with topics: $e');
        }
      }

      // Get FCM token for debugging (web may not have valid API key)
      try {
        if (!kIsWeb) {
          final token = await _messaging.getToken();
          debugPrint('📱 FCM Token: $token');
        } else {
          debugPrint('ℹ️ Skipping FCM token on web (requires Firebase API key in web config)');
        }
      } catch (e) {
        if (e.toString().contains('INVALID_ARGUMENT') || e.toString().contains('API key')) {
          debugPrint('ℹ️ FCM token unavailable - API key not configured for web');
          debugPrint('   → Local notifications will work, push notifications require API key setup');
        } else {
          debugPrint('⚠️ Error getting FCM token: $e');
        }
      }

      // 🔔 Foreground notification handler
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      debugPrint('✅ Foreground message listener attached');

      // 🔔 Background notification tap handler
      FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);
      debugPrint('✅ Message opened listener attached');

      // 🔥 Set up Firestore listener IMMEDIATELY
      _setupFirestoreListener();

      // Create a test notification to verify the service
      debugPrint('🔔 Creating welcome notification...');
      try {
        await createNotification(
          title: 'Welcome to Ecoooo!',
          body: 'Your notification service is working perfectly.',
          type: 'welcome',
          source: 'system',
        );
        debugPrint('✅ Welcome notification created successfully');
      } catch (e) {
        debugPrint('❌ Failed to create welcome notification: $e');
        // Don't fail initialization if welcome notification fails
      }

      debugPrint('✅ Firebase Notification Service initialized successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing notification service: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      _initialized = false;
      rethrow;
    }
  }

  /// 🔥 Setup Firestore Listener
  void _setupFirestoreListener() {
    debugPrint('🔔 Setting up Firestore listener...');
    
    // 🟢 Emit empty list immediately so StreamBuilder has initial data
    if (!_controller.isClosed) {
      _controller.add([]);
      debugPrint('🟢 Emitted initial empty list to stream');
    }
    
    _firestoreSub = _firestore
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .listen(
      (snapshot) {
        debugPrint('📨 Firestore snapshot received: ${snapshot.docs.length} docs');
        
        if (snapshot.docs.isEmpty) {
          debugPrint('📭 No notifications in Firestore');
          _cachedNotifications = [];
          if (!_controller.isClosed) {
            _controller.add([]);
          }
          return;
        }

        final list = <AppNotification>[];
        for (var doc in snapshot.docs) {
          try {
            final data = doc.data();
            debugPrint('📄 Doc ${doc.id}: $data');
            final notification = AppNotification.fromFirestore(data, doc.id);
            list.add(notification);
          } catch (e) {
            debugPrint('⚠️ Error parsing notification ${doc.id}: $e');
          }
        }

        debugPrint('✅ Parsed ${list.length} notifications');
        
        // 💾 CACHE THE NOTIFICATIONS
        _cachedNotifications = list;
        
        if (!_controller.isClosed) {
          _controller.add(list);
          debugPrint('✅ Emitted ${list.length} notifications to stream');
        }
      },
      onError: (error, stackTrace) {
        debugPrint('❌ Firestore listener error: $error');
        debugPrint('❌ Stack trace: $stackTrace');
        
        // Emit empty list on error so UI doesn't break
        if (!_controller.isClosed) {
          _controller.addError(error, stackTrace);
        }
      },
    );
    
    debugPrint('✅ Firestore listener attached');
  }

  /// 🔔 BACKGROUND MESSAGE HANDLER
  Future<void> handleBackgroundMessage(RemoteMessage message) async {
    debugPrint('🔔 Background message received: ${message.messageId}');
    
    try {
      final notification = AppNotification.fromRemoteMessage(message);

      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toJson(), SetOptions(merge: true));
      
      debugPrint('✅ Background notification saved to Firestore');
    } catch (e) {
      debugPrint('❌ Error handling background message: $e');
    }
  }

  /// 🔔 FOREGROUND MESSAGE HANDLER
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('🔔 Foreground message received: ${message.messageId}');
    debugPrint('📨 Title: ${message.notification?.title}');
    debugPrint('📨 Body: ${message.notification?.body}');
    debugPrint('📨 Data: ${message.data}');
    
    try {
      final notification = AppNotification.fromRemoteMessage(message);

      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toJson(), SetOptions(merge: true));
      
      debugPrint('✅ Foreground notification saved to Firestore');
    } catch (e) {
      debugPrint('❌ Error handling foreground message: $e');
    }
  }

  /// 🔔 TAP HANDLER
  void _handleTap(RemoteMessage message) {
    debugPrint('👆 Notification tapped: ${message.messageId}');
    // Add navigation logic here if needed
  }

  /// ✅ CREATE NOTIFICATION MANUALLY
  Future<void> createNotification({
    required String title,
    required String body,
    required String type,
    String? productId,
    String? categoryId,
    String? productImage,
    List<dynamic>? orderedProducts,
    String source = 'manual',
  }) async {
    try {
      // 🔍 Identify source of notification
      String sourceLabel = '';
      if (source == 'product_creation') {
        sourceLabel = '📦 NEW PRODUCT ADDED';
      } else if (source == 'category_creation') {
        sourceLabel = '📂 NEW CATEGORY ADDED';
      } else {
        sourceLabel = '🔔 NOTIFICATION';
      }
      
      debugPrint('');
      debugPrint('═══════════════════════════════════════');
      debugPrint('$sourceLabel');
      debugPrint('═══════════════════════════════════════');
      debugPrint('   Title: $title');
      debugPrint('   Body: $body');
      debugPrint('   Type: $type');
      if (productId != null) debugPrint('   ProductID: $productId');
      if (categoryId != null) debugPrint('   CategoryID: $categoryId');
      
      final notification = AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        productId: productId,
        categoryId: categoryId,
        productImage: productImage,
        orderedProducts: orderedProducts,
        isRead: false,
      );

      final notificationJson = notification.toJson();
      debugPrint('📝 Firestore write started...');
      debugPrint('   Doc ID: ${notification.id}');
      debugPrint('   Data: $notificationJson');

      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notificationJson, SetOptions(merge: true));
      
      debugPrint('✅ Notification SUCCESSFULLY written to Firestore');
      debugPrint('   Doc ID: ${notification.id}');
      debugPrint('   Collection: notifications');
      debugPrint('═══════════════════════════════════════');
      debugPrint('');
      
      // Force listener to refresh
      debugPrint('🔄 Requesting listener refresh...');
    } catch (e, stackTrace) {
      debugPrint('❌ ERROR creating notification: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      debugPrint('═══════════════════════════════════════');
      debugPrint('');
      rethrow;
    }
  }

  /// ✅ MARK AS READ
  Future<void> markAsRead(String id) async {
    try {
      debugPrint('👁️ Marking notification as read: $id');
      await _firestore
          .collection('notifications')
          .doc(id)
          .update({'isRead': true});
      debugPrint('✅ Notification marked as read');
    } catch (e) {
      debugPrint('❌ Error marking notification as read: $e');
    }
  }

  /// ✅ DELETE NOTIFICATION
  Future<void> delete(String id) async {
    try {
      debugPrint('🗑️ Deleting notification: $id');
      await _firestore
          .collection('notifications')
          .doc(id)
          .delete();
      debugPrint('✅ Notification deleted');
    } catch (e) {
      debugPrint('❌ Error deleting notification: $e');
    }
  }

  /// ✅ MARK ALL AS READ
  Future<void> markAllAsRead() async {
    try {
      debugPrint('👁️ Marking all notifications as read...');
      final batch = _firestore.batch();
      
      final snapshot = await _firestore
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();
      
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      
      await batch.commit();
      debugPrint('✅ All notifications marked as read');
    } catch (e) {
      debugPrint('❌ Error marking all as read: $e');
    }
  }

  /// ✅ DELETE ALL NOTIFICATIONS
  Future<void> deleteAll() async {
    try {
      debugPrint('🗑️ Deleting all notifications...');
      final batch = _firestore.batch();
      
      final snapshot = await _firestore
          .collection('notifications')
          .get();
      
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
      debugPrint('✅ All notifications deleted');
    } catch (e) {
      debugPrint('❌ Error deleting all notifications: $e');
    }
  }

  /// 🔍 DEBUG: Check Firestore notifications collection
  Future<void> debugCheckFirestoreNotifications() async {
    try {
      debugPrint('');
      debugPrint('═══════════════════════════════════════');
      debugPrint('🔍 DEBUG: Checking Firestore notifications');
      debugPrint('═══════════════════════════════════════');
      
      final snapshot = await _firestore
          .collection('notifications')
          .orderBy('createdAt', descending: true)
          .limit(10)
          .get();
      
      debugPrint('📊 Total notifications in Firestore: ${snapshot.docs.length}');
      
      if (snapshot.docs.isEmpty) {
        debugPrint('📭 No notifications found in Firestore');
      } else {
        for (var i = 0; i < snapshot.docs.length; i++) {
          final doc = snapshot.docs[i];
          final data = doc.data();
          debugPrint('');
          debugPrint('   Doc $i: ${doc.id}');
          debugPrint('      Title: ${data['title']}');
          debugPrint('      Type: ${data['type']}');
          debugPrint('      Created: ${data['createdAt']}');
        }
      }
      debugPrint('═══════════════════════════════════════');
      debugPrint('');
    } catch (e) {
      debugPrint('❌ Error checking Firestore: $e');
    }
  }

  /// ✅ SEND PAYMENT SUCCESS NOTIFICATION
  Future<void> sendPaymentSuccessNotification({
    required String orderId,
    required String userId,
  }) async {
    try {
      debugPrint('💳 Sending payment success notification for order: $orderId, user: $userId');
      final response = await BaseApiService.post(ApiConstants.paymentSuccessNotification, {
        'orderId': orderId,
        'userId': userId,
      });
      debugPrint('✅ Payment success notification sent: ${response['message']}');
    } catch (e) {
      debugPrint('❌ Error sending payment success notification: $e');
    }
  }

  /// ✅ SEND ORDER DELIVERED NOTIFICATION
  Future<void> sendOrderDeliveredNotification({
    required String orderId,
    required String userId,
  }) async {
    try {
      debugPrint('📦 Sending order delivered notification for order: $orderId, user: $userId');
      final response = await BaseApiService.post(ApiConstants.orderDeliveredNotification, {
        'orderId': orderId,
        'userId': userId,
      });
      debugPrint('✅ Order delivered notification sent: ${response['message']}');
    } catch (e) {
      debugPrint('❌ Error sending order delivered notification: $e');
    }
  }

  /// 🧹 CLEANUP
  void dispose() {
    debugPrint('🧹 Disposing notification service...');
    _firestoreSub?.cancel();
    _controller.close();
    _initialized = false;
  }
}

