import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../models/user_model.dart';
import '../providers/cart_provider.dart';
import '../providers/notification_provider.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  /// Place an order from ALL cart items (legacy)
  Future<OrderModel> placeOrder({
    required CartProvider cartProvider,
    required UserModel user,
    required String recipientName,
    required String shippingAddress,
    required String city,
    required String phone,
  }) async {
    final items = cartProvider.cartItems
        .map((item) => OrderItem(
              productId: item.product.id,
              name: item.product.name,
              price: item.product.price,
              image: item.product.image,
              quantity: item.quantity,
            ))
        .toList();

    final itemsTotal = cartProvider.totalAmount;
    final shippingFee = itemsTotal > 1000 ? 0.0 : 30.0;
    final tax = itemsTotal * 0.06;

    final order = OrderModel(
      id: 'LH${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: items,
      recipientName: recipientName,
      shippingAddress: shippingAddress,
      city: city,
      phone: phone,
      shippingFee: shippingFee,
      taxAmount: tax,
      status: OrderStatus.processing,
      userId: user.uid,
      userEmail: user.email,
      userName: user.fullName,
    );

    _orders.insert(0, order);
    await _firestore.collection('orders').doc(order.id).set(order.toMap());
    cartProvider.clearCart();

    // 🔔 Send admin notification
    await NotificationProvider.sendNewOrderNotification(order);

    notifyListeners();
    return order;
  }

  /// Place an order from selected cart line items
  Future<OrderModel> placeOrderFromItems({
    required List<CartLineItem> items,
    required UserModel user,
    required String recipientName,
    required String shippingAddress,
    required String city,
    required String phone,
    required double shippingFee,
    required double taxAmount,
  }) async {
    final orderItems = items
        .map((line) => OrderItem(
              productId: line.product.id,
              name: line.product.name,
              price: line.product.price,
              image: line.product.image,
              quantity: line.quantity,
            ))
        .toList();

    final order = OrderModel(
      id: 'LH${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: orderItems,
      recipientName: recipientName,
      shippingAddress: shippingAddress,
      city: city,
      phone: phone,
      shippingFee: shippingFee,
      taxAmount: taxAmount,
      status: OrderStatus.processing,
      userId: user.uid,
      userEmail: user.email,
      userName: user.fullName,
    );

    _orders.insert(0, order);
    await _firestore.collection('orders').doc(order.id).set(order.toMap());

    // 🔔 Send admin notification
    await NotificationProvider.sendNewOrderNotification(order);

    notifyListeners();
    return order;
  }

  Future<void> loadOrdersForUser(String uid, {required bool isAdmin}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('orders');
    if (!isAdmin) {
      query = query.where('userId', isEqualTo: uid);
    }
    final snapshot =
        await query.orderBy('createdAt', descending: true).get();

    _orders
      ..clear()
      ..addAll(
        snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
            .toList(),
      );
    notifyListeners();
  }

  Future<void> updateOrderStatus(
      String orderId, OrderStatus newStatus) async {
    await _firestore
        .collection('orders')
        .doc(orderId)
        .update({'status': newStatus.label});

    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }
}