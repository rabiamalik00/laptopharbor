import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class CartLineItem {
  final Product product;
  int quantity;
  bool isSelected;

  CartLineItem({
    required this.product,
    required this.quantity,
    this.isSelected = true,
  });

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
        'productId': product.id,
        'productName': product.name,
        'productBrand': product.brand,
        'productPrice': product.price,
        'productImage': product.image,
        'productCategory': product.category,
        'productDescription': product.description,
        'productRating': product.rating,
        'productReviewsCount': product.reviewsCount,
        'productInStock': product.inStock,
        'productIsFeatured': product.isFeatured,
        'quantity': quantity,
        'isSelected': isSelected,
      };

  factory CartLineItem.fromJson(Map<String, dynamic> json) {
    final product = Product(
      id: json['productId'] ?? '',
      name: json['productName'] ?? '',
      brand: json['productBrand'] ?? '',
      category: json['productCategory'] ?? 'General',
      price: (json['productPrice'] as num?)?.toDouble() ?? 0.0,
      image: json['productImage'] ?? '',
      rating: (json['productRating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['productReviewsCount'] as num?)?.toInt() ?? 0,
      description: json['productDescription'] ?? '',
      specs: const {},
      inStock: json['productInStock'] ?? true,
      isFeatured: json['productIsFeatured'] ?? false,
    );
    return CartLineItem(
      product: product,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      isSelected: json['isSelected'] ?? true,
    );
  }
}

class CartProvider with ChangeNotifier {
  final List<CartLineItem> _cartItems = [];
  static const _prefsKey = 'cart_items_v2';

  CartProvider() {
    _loadFromPrefs();
  }

  List<CartLineItem> get cartItems => _cartItems;

  // ── Persistence ────────────────────────────────────────────────────────
  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        final List decoded = jsonDecode(raw);
        _cartItems.clear();
        for (final item in decoded) {
          _cartItems.add(CartLineItem.fromJson(item as Map<String, dynamic>));
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_cartItems.map((e) => e.toJson()).toList());
      await prefs.setString(_prefsKey, encoded);
    } catch (_) {}
  }

  // ── Selection helpers ──────────────────────────────────────────────────
  List<CartLineItem> get selectedItems =>
      _cartItems.where((i) => i.isSelected).toList();

  bool get allSelected =>
      _cartItems.isNotEmpty && _cartItems.every((i) => i.isSelected);

  bool get noneSelected => _cartItems.every((i) => !i.isSelected);

  void toggleItemSelection(String productId) {
    final idx = _cartItems.indexWhere((i) => i.product.id == productId);
    if (idx < 0) return;
    _cartItems[idx].isSelected = !_cartItems[idx].isSelected;
    notifyListeners();
    _saveToPrefs();
  }

  void toggleSelectAll(bool select) {
    for (final item in _cartItems) {
      item.isSelected = select;
    }
    notifyListeners();
    _saveToPrefs();
  }

  // ── Cart CRUD ──────────────────────────────────────────────────────────
  void addToCart(Product product) {
    final index =
        _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _cartItems[index].quantity++;
    } else {
      _cartItems.add(CartLineItem(product: product, quantity: 1));
    }
    notifyListeners();
    _saveToPrefs();
  }

  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
    _saveToPrefs();
  }

  void removeSelectedItems() {
    _cartItems.removeWhere((i) => i.isSelected);
    notifyListeners();
    _saveToPrefs();
  }

  void incrementQuantity(String productId) {
    final index =
        _cartItems.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    _cartItems[index].quantity += 1;
    notifyListeners();
    _saveToPrefs();
  }

  void decrementQuantity(String productId) {
    final index =
        _cartItems.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    if (_cartItems[index].quantity > 1) {
      _cartItems[index].quantity--;
    } else {
      _cartItems.removeAt(index);
    }
    notifyListeners();
    _saveToPrefs();
  }

  // ── Totals ─────────────────────────────────────────────────────────────
  double get totalAmount =>
      _cartItems.fold(0.0, (total, item) => total + item.subtotal);

  double get selectedTotal =>
      selectedItems.fold(0.0, (total, item) => total + item.subtotal);

  int get totalItems =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get selectedItemsCount =>
      selectedItems.fold(0, (sum, item) => sum + item.quantity);

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
    _saveToPrefs();
  }
}