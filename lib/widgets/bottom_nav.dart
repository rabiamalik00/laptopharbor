import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/order_provider.dart';
import '../screens/home_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/search_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/admin_notifications_screen.dart';
import '../screens/order_history_screen.dart';
import '../screens/profile_screen.dart';

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final user = auth.currentUser;
      if (user != null) {
        context.read<OrderProvider>().loadOrdersForUser(
              user.uid,
              isAdmin: auth.isAdmin,
            );
        // Start admin notifications
        if (auth.isAdmin) {
          context.read<NotificationProvider>().startListening();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final notifProvider = context.watch<NotificationProvider>();
    final unread = notifProvider.unreadCount;

    // ── ADMIN screens & nav items ──────────────────────────────────────
    final adminScreens = [
      const HomeScreen(),
      const SearchScreen(),
      const AdminDashboardScreen(),
      const OrderHistoryScreen(),
      const AdminNotificationsScreen(),
      const ProfileScreen(),
    ];

    final adminItems = [
      const BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined), label: 'Shop'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.search), label: 'Search'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings_outlined), label: 'Admin'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
      BottomNavigationBarItem(
        icon: Badge(
          label: Text('$unread', style: const TextStyle(fontSize: 10)),
          isLabelVisible: unread > 0,
          backgroundColor: Colors.orange,
          child: const Icon(Icons.notifications_outlined),
        ),
        label: 'Alerts',
      ),
      const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline), label: 'Profile'),
    ];

    // ── USER screens & nav items ───────────────────────────────────────
    final userScreens = const [
      HomeScreen(),
      SearchScreen(),
      WishlistScreen(),
      CartScreen(),
      ProfileScreen(),
    ];
    const userItems = [
      BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined), label: 'Shop'),
      BottomNavigationBarItem(
          icon: Icon(Icons.search), label: 'Search'),
      BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border), label: 'Wishlist'),
      BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
      BottomNavigationBarItem(
          icon: Icon(Icons.person_outline), label: 'Profile'),
    ];

    final screens = auth.isAdmin ? adminScreens : userScreens;
    final items = auth.isAdmin ? adminItems : userItems;

    if (currentIndex >= screens.length) currentIndex = screens.length - 1;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (i) => setState(() => currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF0D1B2A),
          selectedItemColor: const Color(0xFF5EB7E8),
          unselectedItemColor: Colors.white60,
          selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: items,
        ),
      ),
    );
  }
}