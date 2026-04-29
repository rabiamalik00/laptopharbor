import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Product Detail Screen — with live reviews + submit review
// ─────────────────────────────────────────────────────────────────────────────
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const _primary = Color(0xFF0D1B2A);
  static const _accent = Color(0xFF5EB7E8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Product'),
        actions: [
          Material(
            color: _primary,
            shape: const CircleBorder(),
            child: IconButton(
              icon: Icon(
                context.watch<CatalogProvider>().isInWishlist(widget.product.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: Colors.white,
              ),
              onPressed: () => context
                  .read<CatalogProvider>()
                  .toggleWishlist(widget.product.id),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ── Hero image ───────────────────────────────────────────────
          SliverToBoxAdapter(child: _HeroImage(product: widget.product)),

          // ── Info section ─────────────────────────────────────────────
          SliverToBoxAdapter(child: _InfoSection(product: widget.product)),

          // ── Specs chips ──────────────────────────────────────────────
          SliverToBoxAdapter(child: _SpecsSection(product: widget.product)),

          // ── Reviews header ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: _ReviewsHeader(productId: widget.product.id),
          ),

          // ── Live reviews list from Firestore ─────────────────────────
          _ReviewsSliver(productId: widget.product.id),

          // ── Bottom padding ───────────────────────────────────────────
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),

      // ── Sticky Add-to-Cart bar ───────────────────────────────────────
      bottomNavigationBar: _AddToCartBar(product: widget.product),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero image
// ─────────────────────────────────────────────────────────────────────────────
class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE3F0FA), Color(0xFFF0F6FC)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Hero(
          tag: product.id,
          child: product.image.isNotEmpty
              ? Image.network(product.image, fit: BoxFit.contain)
              : const Icon(Icons.laptop_mac_rounded,
                  size: 120, color: Color(0xFF0D1B2A)),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Name / price / rating row
// ─────────────────────────────────────────────────────────────────────────────
class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D1B2A),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '\$${product.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF5EB7E8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Live rating pulled from Firestore aggregate
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('products')
                .doc(product.id)
                .snapshots(),
            builder: (context, snap) {
              final data =
                  snap.data?.data() as Map<String, dynamic>? ?? {};
              final rating =
                  (data['rating'] as num?)?.toDouble() ?? product.rating;
              final count =
                  (data['reviewsCount'] as num?)?.toInt() ?? product.reviewsCount;
              return Row(
                children: [
                  _StarBar(rating: rating, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${rating.toStringAsFixed(1)}  ($count reviews)',
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text('Description',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            product.description,
            style: const TextStyle(
                color: Colors.black54, height: 1.6, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Specs chips
// ─────────────────────────────────────────────────────────────────────────────
class _SpecsSection extends StatelessWidget {
  const _SpecsSection({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    if (product.specs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Specifications',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: product.specs.entries
                .map((e) => Chip(
                      label: Text('${e.key}: ${e.value}',
                          style: const TextStyle(fontSize: 12)),
                      backgroundColor: const Color(0xFFE3F0FA),
                      side: BorderSide.none,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reviews section header + "Write Review" button
// ─────────────────────────────────────────────────────────────────────────────
class _ReviewsHeader extends StatelessWidget {
  const _ReviewsHeader({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 16, 4),
      child: Row(
        children: [
          const Text('Customer Reviews',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const Spacer(),
          TextButton.icon(
            onPressed: () => _showReviewSheet(context),
            icon: const Icon(Icons.rate_review_outlined, size: 18),
            label: const Text('Write Review'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF5EB7E8),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _showReviewSheet(BuildContext context) {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to write a review.')),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReviewSheet(
        productId: productId,
        user: auth.currentUser!,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Live reviews list as SliverList
// ─────────────────────────────────────────────────────────────────────────────
class _ReviewsSliver extends StatelessWidget {
  const _ReviewsSliver({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              child: Column(
                children: [
                  Icon(Icons.reviews_outlined,
                      size: 48, color: Colors.grey.shade300),
                  const SizedBox(height: 10),
                  Text('No reviews yet — be the first!',
                      style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            ),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return _ReviewTile(data: data);
            },
            childCount: docs.length,
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single review tile
// ─────────────────────────────────────────────────────────────────────────────
class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final name = (data['userName'] ?? 'Anonymous').toString();
    final rating = (data['rating'] as num?)?.toDouble() ?? 0;
    final comment = (data['comment'] ?? '').toString();
    final ts = data['createdAt'];
    DateTime? dt;
    if (ts is Timestamp) dt = ts.toDate();
    if (ts is String) dt = DateTime.tryParse(ts);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF0D1B2A),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                    if (dt != null)
                      Text(
                        _formatDate(dt),
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                  ],
                ),
              ),
              _StarBar(rating: rating, size: 14),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(comment,
                style: const TextStyle(
                    fontSize: 13, color: Colors.black54, height: 1.5)),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const m = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Write-review bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.productId, required this.user});
  final String productId;
  final dynamic user; // UserModel

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _stars = 0;
  final _commentCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_stars == 0) {
      setState(() => _error = 'Please select a star rating.');
      return;
    }
    if (_commentCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please write a comment.');
      return;
    }
    setState(() { _loading = true; _error = null; });

    try {
      final db = FirebaseFirestore.instance;
      final productRef = db.collection('products').doc(widget.productId);
      final reviewsRef = productRef.collection('reviews');

      // Check if user already reviewed
      final existing = await reviewsRef
          .where('userId', isEqualTo: widget.user.uid)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        setState(() {
          _loading = false;
          _error = 'You have already reviewed this product.';
        });
        return;
      }

      // Add review doc
      await reviewsRef.add({
        'userId': widget.user.uid,
        'userName': widget.user.fullName,
        'rating': _stars.toDouble(),
        'comment': _commentCtrl.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Recalculate aggregate rating
      final allReviews = await reviewsRef.get();
      final total = allReviews.docs.length;
      final sum = allReviews.docs.fold<double>(
        0,
        (prev, doc) {
          final d = doc.data() as Map<String, dynamic>;
          return prev + ((d['rating'] as num?)?.toDouble() ?? 0);
        },
      );
      final newRating = total > 0 ? (sum / total) : 0.0;

      await productRef.set({
        'rating': double.parse(newRating.toStringAsFixed(1)),
        'reviewsCount': total,
      }, SetOptions(merge: true));

      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review submitted — thank you!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() { _loading = false; _error = 'Failed to submit. Try again.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // handle bar
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text('Write a Review',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Reviewing as ${widget.user.fullName}',
                style:
                    TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            const SizedBox(height: 20),

            // Star picker
            const Text('Your Rating',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _stars = i + 1),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(
                      i < _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 36,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // Comment field
            const Text('Your Comment',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: 'Share your experience with this product…',
                filled: true,
                fillColor: const Color(0xFFF4F8FD),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(_error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D1B2A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('Submit Review',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sticky Add to Cart bar
// ─────────────────────────────────────────────────────────────────────────────
class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SizedBox(
        height: 58,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5EB7E8),
            foregroundColor: const Color(0xFF0D1B2A),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            elevation: 0,
          ),
          onPressed: product.inStock
              ? () {
                  context.read<CartProvider>().addToCart(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_bag_outlined),
              const SizedBox(width: 10),
              Text(
                product.inStock ? 'Add to Cart' : 'Out of Stock',
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable star bar widget
// ─────────────────────────────────────────────────────────────────────────────
class _StarBar extends StatelessWidget {
  const _StarBar({required this.rating, this.size = 16});
  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) {
          return Icon(Icons.star_rounded, color: Colors.amber, size: size);
        } else if (i < rating && rating - i >= 0.5) {
          return Icon(Icons.star_half_rounded, color: Colors.amber, size: size);
        } else {
          return Icon(Icons.star_outline_rounded,
              color: Colors.amber.shade200, size: size);
        }
      }),
    );
  }
}