import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import 'order_confirm_screen.dart';

class CheckoutScreen extends StatefulWidget {
  /// Pass only the items the user selected in the cart.
  final List<CartLineItem> selectedItems;

  const CheckoutScreen({super.key, required this.selectedItems});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();

  // Computed totals from the selected items
  double get _itemsTotal =>
      widget.selectedItems.fold(0.0, (s, i) => s + i.subtotal);
  double get _shipping => _itemsTotal > 1000 ? 0.0 : 30.0;
  double get _tax => _itemsTotal * 0.06;
  double get _grand => _itemsTotal + _shipping + _tax;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null && _nameController.text.isEmpty) {
        _nameController.text = user.fullName;
        _phoneController.text = user.phone;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0D1B2A);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Selected items summary ─────────────────────────────
              const Text(
                'Items to Purchase',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: primary),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: widget.selectedItems
                        .map((line) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 52,
                                      height: 52,
                                      child: line.product.image.isNotEmpty
                                          ? Image.network(
                                              line.product.image,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const ColoredBox(
                                                      color:
                                                          Color(0xFFE3F0FA)),
                                            )
                                          : const ColoredBox(
                                              color: Color(0xFFE3F0FA)),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          line.product.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13),
                                        ),
                                        Text(
                                          'Qty: ${line.quantity}',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade500),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '\$${line.subtotal.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                        color: primary),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Delivery Details ───────────────────────────────────
              const Text(
                'Delivery Details',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: primary),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Required' : null,
                decoration: const InputDecoration(
                  labelText: 'Recipient Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressController,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Required' : null,
                decoration: const InputDecoration(
                  labelText: 'Shipping Address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _cityController,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Required' : null,
                decoration: const InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Required' : null,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 24),

              // ── Order Summary ──────────────────────────────────────
              const Text(
                'Order Summary',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: primary),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _row('Items total', _itemsTotal),
                      _row('Shipping',
                          _shipping == 0 ? -1 : _shipping,
                          isFree: _shipping == 0),
                      _row('Tax (6%)', _tax),
                      const Divider(),
                      _row('Grand total', _grand, isBold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Place Order button ─────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: _placeOrder,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Place Order',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first.')),
      );
      return;
    }

    final order = await context.read<OrderProvider>().placeOrderFromItems(
          items: widget.selectedItems,
          user: user,
          recipientName: _nameController.text.trim(),
          shippingAddress: _addressController.text.trim(),
          city: _cityController.text.trim(),
          phone: _phoneController.text.trim(),
          shippingFee: _shipping,
          taxAmount: _tax,
        );

    // Remove only the checked-out items from the cart
    if (!mounted) return;
    context.read<CartProvider>().removeSelectedItems();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderConfirmScreen(order: order)),
    );
  }

  Widget _row(String label, double amount,
      {bool isBold = false, bool isFree = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                  fontSize: isBold ? 15 : 14)),
          isFree
              ? const Text('FREE',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Color(0xFF15803D)))
              : Text('\$${amount.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                      fontSize: isBold ? 15 : 14)),
        ],
      ),
    );
  }
}