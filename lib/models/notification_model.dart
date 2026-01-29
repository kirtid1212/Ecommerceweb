import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final DateTime createdAt;
  final String? productId;
  final String? categoryId;
  final String? productImage;

  final List<dynamic>? orderedProducts;
  final bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.productId,
    this.categoryId,
    this.productImage,
    this.orderedProducts,
    this.isRead = false,
  });

  factory AppNotification.fromRemoteMessage(RemoteMessage message) {
    return AppNotification(
      id: message.messageId ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
      type: message.data['type'] ?? 'general',
      createdAt: DateTime.now(),
      productId: message.data['productId'],
      categoryId: message.data['categoryId'],
      productImage: message.data['productImage'],
      orderedProducts: message.data['orderedProducts'] != null 
          ? (message.data['orderedProducts'] is String 
              ? [] 
              : message.data['orderedProducts']) 
          : null,
      isRead: false,
    );
  }

  factory AppNotification.fromFirestore(
      Map<String, dynamic> json, String docId) {
    final ts = json['createdAt'];

    return AppNotification(
      id: docId,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? 'general',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
      productId: json['productId'],
      categoryId: json['categoryId'],
      productImage: json['productImage'],
      orderedProducts: json['orderedProducts'],
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
      'productId': productId,
      'categoryId': categoryId,
      'productImage': productImage,
      'orderedProducts': orderedProducts,
      'isRead': isRead,
    };
  }
}