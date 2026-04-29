import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import 'admin_dashboard_screen.dart';
import 'login_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _primary = Color(0xFF0D1B2A);
  static const _accent = Color(0xFF5EB7E8);
  static const _bg = Color(0xFFF0F6FC);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          // ── Profile Header Sliver ─────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            title: const Text('My Profile',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800)),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D1B2A), Color(0xFF1B3A5C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    // Avatar
                    Stack(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _accent, width: 3),
                          ),
                          child: ClipOval(
                            child: Image.network(
                              user?.profileImageUrl ??
                                  'https://ui-avatars.com/api/?background=0A2540&color=fff&name=User',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: _accent.withOpacity(0.2),
                                child: const Icon(Icons.person,
                                    color: Colors.white, size: 40),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => _uploadProfileImage(context),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: _accent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.edit_rounded,
                                  color: Colors.white, size: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      user?.fullName ?? 'Guest User',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 13),
                    ),
                    if (auth.isAdmin) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('Administrator',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // ── Stats Row ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _statCard('Orders', '${orders.length}',
                      Icons.receipt_long_outlined, Colors.blue),
                  const SizedBox(width: 12),
                  _statCard(
                      'Phone',
                      user?.phone.isNotEmpty == true ? user!.phone : 'N/A',
                      Icons.phone_outlined,
                      Colors.green),
                ],
              ),
            ),
          ),

          // ── Menu Items ────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _sectionTitle('Account'),
                _menuCard([
                  _MenuItem(
                      Icons.edit_note_rounded, 'Edit Profile',
                      'Update name and phone',
                      () => _showEditProfileDialog(context)),
                  _MenuItem(
                      Icons.lock_outline_rounded, 'Change Password',
                      'Reset via email',
                      () => _resetPassword(context, auth)),
                  _MenuItem(
                      Icons.photo_camera_back_outlined, 'Profile Picture',
                      'Upload from gallery',
                      () => _uploadProfileImage(context)),
                ]),
                const SizedBox(height: 14),
                _sectionTitle('Shopping'),
                _menuCard([
                  _MenuItem(
                      Icons.receipt_long_outlined,
                      auth.isAdmin ? 'All Orders' : 'Order History',
                      '${orders.length} orders placed', () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const OrderHistoryScreen()));
                  }),
                  _MenuItem(Icons.support_agent_rounded, 'Support Center',
                      'Chat and email support', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Support request submitted'),
                          behavior: SnackBarBehavior.floating),
                    );
                  }),
                ]),
                if (auth.isAdmin) ...[
                  const SizedBox(height: 14),
                  _sectionTitle('Admin'),
                  _menuCard([
                    _MenuItem(
                        Icons.dashboard_customize_outlined,
                        'Admin Dashboard',
                        'Manage products & catalog', () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const AdminDashboardScreen()));
                    }),
                  ], accentColor: Colors.orange),
                ],
                const SizedBox(height: 14),
                // Logout
                GestureDetector(
                  onTap: () async {
                    await context.read<AuthProvider>().logout();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const LoginScreen()),
                      (_) => false,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.red.withOpacity(0.2)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded,
                            color: Colors.red, size: 20),
                        SizedBox(width: 10),
                        Text('Logout',
                            style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w900,
                          fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(label,
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title,
          style: const TextStyle(
              color: _primary,
              fontWeight: FontWeight.w800,
              fontSize: 15,
              letterSpacing: 0.3)),
    );
  }

  Widget _menuCard(List<_MenuItem> items, {Color? accentColor}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (accentColor ?? _accent).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon,
                      color: accentColor ?? _primary, size: 20),
                ),
                title: Text(item.title,
                    style: TextStyle(
                        color: accentColor ?? _primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                subtitle: Text(item.subtitle,
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 12)),
                trailing: Icon(Icons.chevron_right_rounded,
                    color: Colors.grey.shade300, size: 20),
                onTap: item.onTap,
              ),
              if (i < items.length - 1)
                Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: Colors.grey.shade100),
            ],
          );
        }).toList(),
      ),
    );
  }

  Future<void> _resetPassword(
      BuildContext context, AuthProvider auth) async {
    final email = auth.currentUser?.email ?? '';
    final error = await auth.sendPasswordResetEmail(email);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(error ?? 'Password reset email sent'),
          behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _uploadProfileImage(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
          source: ImageSource.gallery, imageQuality: 75);
      if (file == null) return;

      final Uint8List bytes = await file.readAsBytes();
      final ref = FirebaseStorage.instance
          .ref()
          .child('users/${user.uid}/profile.jpg');
      await ref.putData(
          bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();
      final error = await auth.updateProfile(
        fullName: user.fullName,
        phone: user.phone,
        profileImageUrl: url,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(error ?? 'Profile picture updated successfully'),
            behavior: SnackBarBehavior.floating),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Image upload failed'),
            behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;
    final nameController = TextEditingController(text: user.fullName);
    final phoneController = TextEditingController(text: user.phone);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Profile',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration:
                  const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration:
                  const InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final error = await auth.updateProfile(
                fullName: nameController.text.trim(),
                phone: phoneController.text.trim(),
                profileImageUrl: user.profileImageUrl,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(error ?? 'Profile updated'),
                    behavior: SnackBarBehavior.floating),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  _MenuItem(this.icon, this.title, this.subtitle, this.onTap);
}