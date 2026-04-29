import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primary = Color(0xFF0D1B2A);
  static const _accent = Color(0xFF5EB7E8);
  static const _bg = Color(0xFFF0F6FC);

  Product? _heroProduct(CatalogProvider catalog) {
    final featured = catalog.products.where((p) => p.isFeatured);
    if (featured.isNotEmpty) return featured.first;
    if (catalog.products.isNotEmpty) return catalog.products.first;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final catalog = context.watch<CatalogProvider>();
    final categories = catalog.categoryChips;

    if (!categories.contains(selectedCategory)) selectedCategory = 'All';

    final products = catalog.queryProducts(
      category: selectedCategory,
      sortBy: 'Newest',
    );
    final hero = _heroProduct(catalog);
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _AppDrawer(auth: auth),
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: _primary),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.laptop_mac_rounded,
                  color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
            const Text(
              'Laptop Harbor',
              style: TextStyle(
                color: _primary,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            icon: const Icon(Icons.tune_rounded, color: _primary),
            tooltip: 'Filter & Sort',
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              tooltip: 'My Cart',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              ),
              icon: Badge(
                label: Text(
                  '${cart.totalItems}',
                  style: const TextStyle(fontSize: 10),
                ),
                isLabelVisible: cart.totalItems > 0,
                backgroundColor: Colors.redAccent,
                child: const Icon(Icons.shopping_bag_outlined, color: _primary),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, ${auth.currentUser?.fullName.split(' ').first ?? 'Guest'} 👋',
                                style: TextStyle(
                                  fontSize: 22,
                                  color: _primary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Find your perfect laptop today',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Wishlist quick button
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const WishlistScreen()),
                          ),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 10,
                                )
                              ],
                            ),
                            child: const Icon(Icons.favorite_border_rounded,
                                color: Colors.redAccent, size: 22),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Hero Banner
                    if (hero != null) ...[
                      _HeroBanner(hero: hero),
                      const SizedBox(height: 20),
                    ],

                    // Flash sale strip
                    _FlashSaleStrip(),
                    const SizedBox(height: 16),

                    // Category chips
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final cat = categories[i];
                          final sel = selectedCategory == cat;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: sel ? _primary : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sel
                                      ? _primary
                                      : Colors.grey.shade200,
                                ),
                                boxShadow: sel
                                    ? [
                                        BoxShadow(
                                          color: _primary.withOpacity(0.2),
                                          blurRadius: 8,
                                        )
                                      ]
                                    : null,
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  color: sel ? Colors.white : _primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Text('All Products',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: _primary)),
                        const Spacer(),
                        Text('${products.length} items',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Products Grid
            products.isEmpty
                ? SliverFillRemaining(child: _EmptyCategory())
                : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    sliver: SliverGrid(
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 3 : 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.7,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => ProductCard(product: products[i]),
                        childCount: products.length,
                      ),
                    ),
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}

// Flash Sale Strip
class _FlashSaleStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8E53)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_fire_department_rounded,
              color: Colors.white, size: 22),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Free Shipping',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14)),
                Text('On orders over \$1000',
                    style:
                        TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text('Shop Now',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
          )
        ],
      ),
    );
  }
}

// Hero Banner
class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.hero});
  final Product hero;

  static const _primary = Color(0xFF0D1B2A);
  static const _accent = Color(0xFF5EB7E8);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: hero)),
        ),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D1B2A), Color(0xFF1B3A5C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x440D1B2A),
                  blurRadius: 20,
                  offset: Offset(0, 8))
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _accent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('⭐ FEATURED',
                          style: TextStyle(
                              color: _primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5)),
                    ),
                    const SizedBox(height: 10),
                    Text(hero.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            height: 1.3)),
                    const SizedBox(height: 6),
                    Text(hero.brand,
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12)),
                    const SizedBox(height: 8),
                    Text('\$${hero.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color: _accent,
                            fontWeight: FontWeight.w900,
                            fontSize: 22)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: _primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: hero)),
                      ),
                      child: const Text('Shop Now →'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: hero.image.isNotEmpty
                      ? Image.network(hero.image, fit: BoxFit.cover)
                      : const ColoredBox(color: Color(0xFFE3F0FA)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCategory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.laptop_mac_rounded,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('No products in this category',
              style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w700,
                  fontSize: 16)),
          const SizedBox(height: 6),
          Text('Try another category or check back later.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}

// ── Side Drawer ─────────────────────────────────────────────────────────────
class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.auth});
  final AuthProvider auth;

  static const _primary = Color(0xFF0D1B2A);
  static const _accent = Color(0xFF5EB7E8);

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    final orders = context.watch<OrderProvider>().orders;
    final cart = context.watch<CartProvider>();

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              left: 20,
              right: 20,
              bottom: 24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D1B2A), Color(0xFF1B3A5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _accent, width: 2),
                  ),
                  child: ClipOval(
                    child: user?.profileImageUrl != null
                        ? Image.network(user!.profileImageUrl,
                            fit: BoxFit.cover)
                        : Container(
                            color: _accent.withOpacity(0.2),
                            child: const Icon(Icons.person,
                                color: Colors.white, size: 30)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Guest',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user?.email ?? 'Not logged in',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (auth.isAdmin) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Admin',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _section('SHOP'),
                _tile(context, Icons.home_outlined, 'Home',
                    onTap: () => Navigator.pop(context)),
                _tile(context, Icons.search_rounded, 'Search & Filter',
                    onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()));
                }),
                _tile(context, Icons.favorite_border_rounded, 'My Wishlist',
                    onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const WishlistScreen()));
                }),
                _tile(context, Icons.shopping_bag_outlined, 'My Cart',
                    badge: cart.totalItems, onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CartScreen()));
                }),
                const Divider(indent: 16, endIndent: 16, height: 24),
                _section('MY ACCOUNT'),
                _tile(context, Icons.receipt_long_outlined, 'My Orders',
                    badge: orders.length, showBadgeAlways: false, onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OrderHistoryScreen()));
                }),
                _tile(context, Icons.person_outline_rounded, 'My Profile',
                    onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()));
                }),
                if (auth.isAdmin) ...[
                  const Divider(indent: 16, endIndent: 16, height: 24),
                  _section('ADMIN'),
                  _tile(context, Icons.admin_panel_settings_outlined,
                      'Admin Dashboard',
                      color: Colors.orange, onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen()));
                  }),
                ],
                const Divider(indent: 16, endIndent: 16, height: 24),
                _section('SUPPORT'),
                _tile(context, Icons.support_agent_rounded, 'Help & Support',
                    onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Support: support@laptopharbor.com'),
                        behavior: SnackBarBehavior.floating),
                  );
                }),
                _tile(context, Icons.info_outline_rounded, 'About',
                    onTap: () {
                  Navigator.pop(context);
                  showAboutDialog(
                    context: context,
                    applicationName: 'Laptop Harbor',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(Icons.laptop_mac_rounded,
                        size: 40, color: _primary),
                    children: [
                      const Text(
                          'Your premium destination for laptops.'),
                    ],
                  );
                }),
              ],
            ),
          ),

          // Logout / Login
          Container(
            decoration: BoxDecoration(
                border:
                    Border(top: BorderSide(color: Colors.grey.shade100))),
            child: auth.isLoggedIn
                ? ListTile(
                    leading: const Icon(Icons.logout_rounded,
                        color: Colors.red),
                    title: const Text('Logout',
                        style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w700)),
                    onTap: () async {
                      Navigator.pop(context);
                      await context.read<AuthProvider>().logout();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    },
                  )
                : ListTile(
                    leading: const Icon(Icons.login_rounded, color: _primary),
                    title: const Text('Login',
                        style: TextStyle(
                            color: _primary, fontWeight: FontWeight.w700)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen()));
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(title,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade400,
              letterSpacing: 1.2)),
    );
  }

  Widget _tile(
    BuildContext context,
    IconData icon,
    String label, {
    required VoidCallback onTap,
    int badge = 0,
    bool showBadgeAlways = false,
    Color? color,
  }) {
    final tileColor = color ?? const Color(0xFF0D1B2A);
    return ListTile(
      leading: badge > 0 || showBadgeAlways
          ? Badge(
              label: Text('$badge',
                  style: const TextStyle(fontSize: 10)),
              isLabelVisible: badge > 0,
              backgroundColor: Colors.redAccent,
              child: Icon(icon, color: tileColor, size: 22),
            )
          : Icon(icon, color: tileColor, size: 22),
      title: Text(label,
          style: TextStyle(
              color: tileColor,
              fontWeight: FontWeight.w600,
              fontSize: 14)),
      trailing: Icon(Icons.chevron_right,
          color: Colors.grey.shade300, size: 18),
      onTap: onTap,
      dense: true,
      horizontalTitleGap: 10,
    );
  }
}