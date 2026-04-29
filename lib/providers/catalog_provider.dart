import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class CatalogProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Set<String> _wishlistIds = {};
  List<Product> _products = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  static const _wishlistKey = 'wishlist_ids_v1';

  CatalogProvider() {
    _loadWishlist();
    _initCatalog();
  }

  // ── Wishlist Persistence ───────────────────────────────────────────────
  Future<void> _loadWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_wishlistKey) ?? [];
      _wishlistIds.addAll(saved);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_wishlistKey, _wishlistIds.toList());
    } catch (_) {}
  }

  void _initCatalog() {
    _sub = _db.collection('products').snapshots().listen(
      (snap) {
        _products = snap.docs
            .map((d) => Product.fromFirestore(d.id, d.data()))
            .toList();
        _products.sort((a, b) {
          final ad = a.createdAt ?? DateTime(2000);
          final bd = b.createdAt ?? DateTime(2000);
          return bd.compareTo(ad);
        });
        notifyListeners();
      },
      onError: (e) {
        debugPrint("Error fetching products: $e");
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  List<Product> get products => _products;

  List<Product> get wishlistProducts =>
      _products.where((p) => _wishlistIds.contains(p.id)).toList();

  bool isInWishlist(String productId) => _wishlistIds.contains(productId);

  void toggleWishlist(String productId) {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.add(productId);
    }
    notifyListeners();
    _saveWishlist();
  }

  void clearWishlistForUser() {
    _wishlistIds.clear();
    _saveWishlist();
    notifyListeners();
  }

  List<String> get categoryChips {
    final Set<String> cats = {'All'};
    for (var p in _products) {
      cats.add(p.category);
    }
    return cats.toList();
  }

  List<Product> queryProducts({
    String search = '',
    String category = 'All',
    String sortBy = 'Popular',
  }) {
    final q = search.toLowerCase().trim();
    var list = _products.where((item) {
      final matchesSearch = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.brand.toLowerCase().contains(q);
      final matchesCategory = category == 'All' || item.category == category;
      return matchesSearch && matchesCategory;
    }).toList();

    if (sortBy == 'Price Low-High') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'Price High-Low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortBy == 'Top Rated') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (sortBy == 'Newest') {
      list.sort((a, b) {
        final ad = a.createdAt ?? DateTime(2000);
        final bd = b.createdAt ?? DateTime(2000);
        return bd.compareTo(ad);
      });
    }
    return list;
  }
}