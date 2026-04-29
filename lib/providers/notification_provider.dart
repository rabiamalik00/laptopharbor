import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/order_model.dart';

class NotificationItem {
  final String id;
  final String orderId;
  final String title;
  final String body;
  final DateTime createdAt;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.orderId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationItem.fromMap(String id, Map<String, dynamic> map) {
    return NotificationItem(
      id: id,
      orderId: (map['orderId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      isRead: map['isRead'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'orderId': orderId,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };
}

class NotificationProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<NotificationItem> _notifications = [];
  StreamSubscription<QuerySnapshot>? _sub;

  List<NotificationItem> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Start listening to admin notifications from Firestore
  void startListening() {
    _sub?.cancel();
    _sub = _db
        .collection('admin_notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .listen((snap) {
      _notifications.clear();
      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        _notifications.add(NotificationItem.fromMap(doc.id, data));
      }
      notifyListeners();
    });
  }

  void stopListening() {
    _sub?.cancel();
    _sub = null;
  }

  /// Called when admin places a new order — writes to Firestore
  static Future<void> sendNewOrderNotification(OrderModel order) async {
    try {
      await FirebaseFirestore.instance
          .collection('admin_notifications')
          .add({
        'orderId': order.id,
        'title': '🛒 New Order Received!',
        'body':
            '${order.recipientName} placed an order of \$${order.grandTotal.toStringAsFixed(2)} (${order.items.length} item${order.items.length > 1 ? 's' : ''})',
        'createdAt': DateTime.now().toIso8601String(),
        'isRead': false,
      });
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }

  Future<void> markAllRead() async {
    final batch = _db.batch();
    for (final n in _notifications.where((n) => !n.isRead)) {
      batch.update(_db.collection('admin_notifications').doc(n.id),
          {'isRead': true});
      n.isRead = true;
    }
    await batch.commit();
    notifyListeners();
  }

  Future<void> markRead(String notifId) async {
    final idx = _notifications.indexWhere((n) => n.id == notifId);
    if (idx < 0) return;
    _notifications[idx].isRead = true;
    await _db
        .collection('admin_notifications')
        .doc(notifId)
        .update({'isRead': true});
    notifyListeners();
  }

  Future<void> clearAll() async {
    final batch = _db.batch();
    for (final n in _notifications) {
      batch.delete(_db.collection('admin_notifications').doc(n.id));
    }
    await batch.commit();
    _notifications.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}