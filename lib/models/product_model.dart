import 'package:cloud_firestore/cloud_firestore.dart';

class ProductReview {
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ProductReview({
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}

class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final String image;
  final double rating;
  final int reviewsCount;
  final String description;
  final Map<String, String> specs;
  final bool inStock;
  final bool isFeatured;
  final List<ProductReview> reviews;
  final DateTime? createdAt;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.image,
    required this.rating,
    required this.reviewsCount,
    required this.description,
    required this.specs,
    this.inStock = true,
    this.isFeatured = false,
    this.reviews = const [],
    this.createdAt,
  });

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    String? category,
    double? price,
    String? image,
    double? rating,
    int? reviewsCount,
    String? description,
    Map<String, String>? specs,
    bool? inStock,
    bool? isFeatured,
    List<ProductReview>? reviews,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      price: price ?? this.price,
      image: image ?? this.image,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      description: description ?? this.description,
      specs: specs ?? this.specs,
      inStock: inStock ?? this.inStock,
      isFeatured: isFeatured ?? this.isFeatured,
      reviews: reviews ?? this.reviews,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'brand': brand,
      'category': category,
      'price': price,
      'image': image,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'description': description,
      'specs': specs,
      'inStock': inStock,
      'isFeatured': isFeatured,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  static DateTime? _parseTime(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  static double _asDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  static int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  factory Product.fromFirestore(String id, Map<String, dynamic> map) {
    final specsRaw = map['specs'];
    final Map<String, String> specs = {};
    if (specsRaw is Map) {
      specsRaw.forEach((k, v) {
        specs[k.toString()] = v?.toString() ?? '';
      });
    }
    return Product(
      id: id,
      name: (map['name'] ?? '').toString(),
      brand: (map['brand'] ?? '').toString(),
      category: (map['category'] ?? 'General').toString(),
      price: _asDouble(map['price']),
      image: (map['image'] ?? '').toString(),
      rating: _asDouble(map['rating']),
      reviewsCount: _asInt(map['reviewsCount']),
      description: (map['description'] ?? '').toString(),
      specs: specs,
      inStock: map['inStock'] != false,
      isFeatured: map['isFeatured'] == true,
      reviews: const [],
      createdAt: _parseTime(map['createdAt']),
    );
  }
}