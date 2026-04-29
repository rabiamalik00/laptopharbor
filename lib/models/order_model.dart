import 'product_model.dart';

enum OrderStatus { processing, packed, shipped, outForDelivery, delivered }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.processing:
        return 'processing';
      case OrderStatus.packed:
        return 'packed';
      case OrderStatus.shipped:
        return 'shipped';
      case OrderStatus.outForDelivery:
        return 'outForDelivery';
      case OrderStatus.delivered:
        return 'delivered';
    }
  }

  String get displayName {
    switch (this) {
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.packed:
        return 'Packed';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }
}

OrderStatus orderStatusFromString(String? value) {
  switch (value) {
    case 'packed':
      return OrderStatus.packed;
    case 'shipped':
      return OrderStatus.shipped;
    case 'outForDelivery':
      return OrderStatus.outForDelivery;
    case 'delivered':
      return OrderStatus.delivered;
    default:
      return OrderStatus.processing;
  }
}

class OrderItem {
  final String productId;
  final String name;
  final double price;
  final String image;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.image,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'image': image,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: (map['productId'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      price: (map['price'] is num) ? (map['price'] as num).toDouble() : 0.0,
      image: (map['image'] ?? '').toString(),
      quantity:
          (map['quantity'] is num) ? (map['quantity'] as num).toInt() : 1,
    );
  }
}

class OrderModel {
  final String id;
  final DateTime createdAt;
  final List<OrderItem> items;
  final String recipientName; // name entered at checkout form
  final String shippingAddress;
  final String city;
  final String phone;
  final double shippingFee;
  final double taxAmount;
  final OrderStatus status;
  final String userId;
  final String userEmail;
  final String userName; // Firebase auth display name

  const OrderModel({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.recipientName,
    required this.shippingAddress,
    required this.city,
    required this.phone,
    required this.shippingFee,
    required this.taxAmount,
    required this.status,
    required this.userId,
    required this.userEmail,
    required this.userName,
  });

  double get itemsTotal => items.fold(0, (sum, item) => sum + item.subtotal);
  double get grandTotal => itemsTotal + shippingFee + taxAmount;

  OrderModel copyWith({
    String? id,
    DateTime? createdAt,
    List<OrderItem>? items,
    String? recipientName,
    String? shippingAddress,
    String? city,
    String? phone,
    double? shippingFee,
    double? taxAmount,
    OrderStatus? status,
    String? userId,
    String? userEmail,
    String? userName,
  }) {
    return OrderModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      recipientName: recipientName ?? this.recipientName,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      shippingFee: shippingFee ?? this.shippingFee,
      taxAmount: taxAmount ?? this.taxAmount,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((item) => item.toMap()).toList(),
      'recipientName': recipientName,
      'shippingAddress': shippingAddress,
      'city': city,
      'phone': phone,
      'shippingFee': shippingFee,
      'taxAmount': taxAmount,
      'status': status.label,
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'itemsTotal': itemsTotal,
      'grandTotal': grandTotal,
    };
  }

  factory OrderModel.fromMap(String docId, Map<String, dynamic> data) {
    final createdAt =
        DateTime.tryParse((data['createdAt'] ?? '').toString()) ??
            DateTime.now();

    final rawItems = data['items'];
    final List<OrderItem> items = [];
    if (rawItems is List) {
      for (final e in rawItems) {
        if (e is Map<String, dynamic>) {
          items.add(OrderItem.fromMap(e));
        }
      }
    }

    // recipientName: prefer new field, fall back to userName for old orders
    final recipientName =
        (data['recipientName'] ?? data['userName'] ?? '').toString();

    return OrderModel(
      id: (data['id'] ?? docId).toString(),
      createdAt: createdAt,
      items: items,
      recipientName: recipientName,
      shippingAddress: (data['shippingAddress'] ?? '').toString(),
      city: (data['city'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      shippingFee: (data['shippingFee'] is num)
          ? (data['shippingFee'] as num).toDouble()
          : 0.0,
      taxAmount: (data['taxAmount'] is num)
          ? (data['taxAmount'] as num).toDouble()
          : 0.0,
      status: orderStatusFromString((data['status'] ?? '').toString()),
      userId: (data['userId'] ?? '').toString(),
      userEmail: (data['userEmail'] ?? '').toString(),
      userName: (data['userName'] ?? '').toString(),
    );
  }
}