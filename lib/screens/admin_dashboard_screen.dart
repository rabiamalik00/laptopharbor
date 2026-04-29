import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/catalog_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/order_provider.dart';
import 'admin_add_edit_product_screen.dart';
import 'admin_notifications_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  static const _bg = Color(0xFF0A0E1A);
  static const _surface = Color(0xFF131929);
  static const _card = Color(0xFF1A2235);
  static const _accent = Color(0xFF6C63FF);
  static const _accentGreen = Color(0xFF00D4AA);
  static const _accentOrange = Color(0xFFFF6B35);
  static const _text = Colors.white;
  static const _textMuted = Color(0xFF8B9BB4);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Start listening for admin notifications
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().startListening();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final notifProvider = context.watch<NotificationProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final query = _searchController.text.trim().toLowerCase();

    final categories =
        catalog.categoryChips.where((c) => c != 'All').toList();

    var displayList = catalog.products;
    if (query.isNotEmpty) {
      displayList = displayList
          .where((p) =>
              p.name.toLowerCase().contains(query) ||
              p.brand.toLowerCase().contains(query))
          .toList();
    }

    final totalRevenue = orderProvider.orders
        .fold<double>(0, (sum, o) => sum + o.grandTotal);

    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: _bg,
        primaryColor: _accent,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Column(
            children: [
              // ── Top Header ─────────────────────────────────────────────
              _buildHeader(notifProvider, orderProvider, totalRevenue),

              // ── Stats Row ──────────────────────────────────────────────
              _buildStatsRow(catalog, orderProvider, totalRevenue),

              // ── Tab Bar ────────────────────────────────────────────────
              _buildTabBar(categories),

              // ── Tab Content ────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildProductsTab(displayList, categories),
                    _buildCategoriesTab(categories, catalog),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: _accent,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const AdminAddEditProductScreen()),
          ),
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text('Add Product',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _buildHeader(NotificationProvider notifProvider,
      OrderProvider orderProvider, double totalRevenue) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_accent, Color(0xFF9B8FFF)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.laptop_mac_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin Panel',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18)),
              Text('LaptopHarbor',
                  style: TextStyle(color: _textMuted, fontSize: 12)),
            ],
          ),
          const Spacer(),
          // 🔔 Notification Bell
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const AdminNotificationsScreen()),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: const Icon(Icons.notifications_outlined,
                      color: Colors.white, size: 22),
                ),
                if (notifProvider.unreadCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: _accentOrange,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                          minWidth: 18, minHeight: 18),
                      child: Text(
                        '${notifProvider.unreadCount}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(CatalogProvider catalog, OrderProvider orderProvider,
      double totalRevenue) {
    final totalOrders = orderProvider.orders.length;
    final totalProducts = catalog.products.length;

    return Container(
      padding: const EdgeInsets.all(16),
      color: _surface,
      child: Row(
        children: [
          _statCard('Products', '$totalProducts', Icons.inventory_2_outlined,
              _accent),
          const SizedBox(width: 10),
          _statCard('Orders', '$totalOrders',
              Icons.receipt_long_outlined, _accentGreen),
          const SizedBox(width: 10),
          _statCard('Revenue', '\$${totalRevenue.toStringAsFixed(0)}',
              Icons.trending_up_rounded, _accentOrange),
        ],
      ),
    );
  }

  Widget _statCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 18)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    color: _textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(List<String> categories) {
    return Container(
      color: _surface,
      child: TabBar(
        controller: _tabController,
        labelColor: _accent,
        unselectedLabelColor: _textMuted,
        indicatorColor: _accent,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        tabs: const [
          Tab(text: 'Products'),
          Tab(text: 'Categories'),
        ],
      ),
    );
  }

  Widget _buildProductsTab(
      List<Product> displayList, List<String> categories) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search products...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
              prefixIcon: Icon(Icons.search, color: _accent.withOpacity(0.8)),
              filled: true,
              fillColor: _card,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: _accent, width: 1.5),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Text('${displayList.length} products',
                  style:
                      const TextStyle(color: _textMuted, fontSize: 12)),
            ],
          ),
        ),
        Expanded(
          child: displayList.isEmpty
              ? _emptyState()
              : ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 0, 16, 120),
                  itemCount: displayList.length,
                  itemBuilder: (_, i) =>
                      _ProductTile(product: displayList[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildCategoriesTab(
      List<String> categories, CatalogProvider catalog) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...categories.map((cat) {
          final count =
              catalog.products.where((p) => p.category == cat).length;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _accent.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      const Icon(Icons.category_outlined, color: _accent, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                      Text('$count products',
                          style: const TextStyle(
                              color: _textMuted, fontSize: 12)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const AdminAddEditProductScreen()),
                  ),
                  child: const Text('+ Add',
                      style: TextStyle(
                          color: _accent, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 60, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text('No products found',
              style: TextStyle(
                  color: _textMuted,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ── Product List Tile ────────────────────────────────────────────────────
class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});
  final Product product;

  static const _card = Color(0xFF1A2235);
  static const _accent = Color(0xFF6C63FF);
  static const _accentOrange = Color(0xFFFF6B35);
  static const _textMuted = Color(0xFF8B9BB4);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 64,
                height: 64,
                child: product.image.isNotEmpty
                    ? Image.network(product.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(
                              color: Colors.white.withOpacity(0.05),
                              child: const Icon(Icons.laptop,
                                  color: Colors.grey, size: 28),
                            ))
                    : Container(
                        color: Colors.white.withOpacity(0.05),
                        child: const Icon(Icons.laptop,
                            color: Colors.grey, size: 28)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  const SizedBox(height: 3),
                  Text('${product.brand} • ${product.category}',
                      style:
                          const TextStyle(color: _textMuted, fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('\$${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: _accent,
                              fontWeight: FontWeight.w900,
                              fontSize: 15)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.inStock
                              ? Colors.green.withOpacity(0.15)
                              : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.inStock ? 'In Stock' : 'Out',
                          style: TextStyle(
                              color: product.inStock
                                  ? Colors.green
                                  : Colors.red,
                              fontSize: 10,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      color: Colors.blue, size: 20),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AdminAddEditProductScreen(existing: product),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: _accentOrange, size: 20),
                  onPressed: () => _confirmDelete(context, product),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A2235),
        title: const Text('Delete Product',
            style: TextStyle(color: Colors.white)),
        content: Text('Remove "${p.name}" from the store?',
            style: const TextStyle(color: Color(0xFF8B9BB4))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(p.id)
          .delete();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Product deleted'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}