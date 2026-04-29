import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const _primary = Color(0xFF0D1B2A);
  static const _accent = Color(0xFF5EB7E8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F6FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0.5,
        shadowColor: Colors.black12,
        title: const Text(
          'My Cart',
          style: TextStyle(
            color: _primary,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        // Delete selected items button
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) {
              if (cart.cartItems.isEmpty || cart.noneSelected) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Delete selected',
                onPressed: () => _confirmDeleteSelected(context, cart),
                icon: const Icon(Icons.delete_sweep_rounded,
                    color: Colors.redAccent),
              );
            },
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.cartItems.isEmpty) {
            return _EmptyCart();
          }

          return Column(
            children: [
              // ── Select All bar ───────────────────────────────────────
              _SelectAllBar(cart: cart),

              // ── Items list ───────────────────────────────────────────
              Expanded(
                child: ListView.builder(
                  itemCount: cart.cartItems.length,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  itemBuilder: (context, index) {
                    final lineItem = cart.cartItems[index];
                    return _CartItemCard(lineItem: lineItem, cart: cart);
                  },
                ),
              ),

              // ── Checkout section ─────────────────────────────────────
              _CheckoutSection(cart: cart),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteSelected(
      BuildContext context, CartProvider cart) async {
    final count = cart.selectedItems.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Items'),
        content: Text(
            'Remove $count selected item${count > 1 ? 's' : ''} from cart?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) cart.removeSelectedItems();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Select All bar
// ─────────────────────────────────────────────────────────────────────────────
class _SelectAllBar extends StatelessWidget {
  const _SelectAllBar({required this.cart});
  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Select All checkbox
          GestureDetector(
            onTap: () => cart.toggleSelectAll(!cart.allSelected),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: cart.allSelected
                    ? const Color(0xFF0D1B2A)
                    : Colors.transparent,
                border: Border.all(
                  color: cart.allSelected
                      ? const Color(0xFF0D1B2A)
                      : Colors.grey.shade400,
                  width: 1.8,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: cart.allSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => cart.toggleSelectAll(!cart.allSelected),
            child: Text(
              'Select All  (${cart.cartItems.length} items)',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFF0D1B2A),
              ),
            ),
          ),
          const Spacer(),
          if (!cart.noneSelected)
            Text(
              '${cart.selectedItemsCount} selected',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cart Item Card
// ─────────────────────────────────────────────────────────────────────────────
class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.lineItem, required this.cart});
  final CartLineItem lineItem;
  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    final product = lineItem.product;
    final qty = lineItem.quantity;
    final isSelected = lineItem.isSelected;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF5EB7E8).withOpacity(0.6)
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Checkbox ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: GestureDetector(
              onTap: () => cart.toggleItemSelection(product.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0D1B2A)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF0D1B2A)
                        : Colors.grey.shade300,
                    width: 1.8,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: isSelected
                    ? const Icon(Icons.check,
                        color: Colors.white, size: 14)
                    : null,
              ),
            ),
          ),

          // ── Product image ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 78,
                height: 78,
                child: product.image.isNotEmpty
                    ? Image.network(product.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(
                              color: Color(0xFFE3F0FA),
                              child: Icon(Icons.laptop,
                                  size: 36, color: Colors.grey),
                            ))
                    : const ColoredBox(
                        color: Color(0xFFE3F0FA),
                        child: Icon(Icons.laptop,
                            size: 36, color: Colors.grey),
                      ),
              ),
            ),
          ),

          // ── Details ────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF0D1B2A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.brand,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '\$${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF5EB7E8),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Qty controls
                  Row(
                    children: [
                      _QtyBtn(
                        icon: Icons.remove,
                        onTap: () =>
                            cart.decrementQuantity(product.id),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '$qty',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: Color(0xFF0D1B2A),
                          ),
                        ),
                      ),
                      _QtyBtn(
                        icon: Icons.add,
                        onTap: () =>
                            cart.incrementQuantity(product.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Delete button ──────────────────────────────────────────
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.redAccent, size: 20),
            onPressed: () => cart.removeFromCart(product.id),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Qty Button
// ─────────────────────────────────────────────────────────────────────────────
class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03), blurRadius: 4)
          ],
        ),
        child: Icon(icon, size: 15, color: Colors.black87),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Checkout section
// ─────────────────────────────────────────────────────────────────────────────
class _CheckoutSection extends StatelessWidget {
  const _CheckoutSection({required this.cart});
  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    final selectedCount = cart.selectedItemsCount;
    final selectedTotal = cart.selectedTotal;
    final hasSelection = selectedCount > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 24,
            offset: const Offset(0, -8),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Payable',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '\$${selectedTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0D1B2A),
                    ),
                  ),
                ],
              ),
              if (hasSelection)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5EB7E8).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$selectedCount item${selectedCount > 1 ? 's' : ''} selected',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0D1B2A),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasSelection
                    ? const Color(0xFF0D1B2A)
                    : Colors.grey.shade300,
                foregroundColor:
                    hasSelection ? Colors.white : Colors.grey.shade500,
                elevation: hasSelection ? 4 : 0,
                shadowColor:
                    const Color(0xFF0D1B2A).withOpacity(0.3),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: hasSelection
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CheckoutScreen(
                            selectedItems: cart.selectedItems,
                          ),
                        ),
                      )
                  : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    hasSelection
                        ? 'Checkout ($selectedCount)'
                        : 'Select items to checkout',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  if (hasSelection) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ]
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty Cart
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: const BoxDecoration(
              color: Color(0xFFE3F0FA),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shopping_bag_outlined,
                size: 52, color: Color(0xFF5EB7E8)),
          ),
          const SizedBox(height: 20),
          const Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D1B2A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add laptops to your cart and\nselect the ones you want to buy.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}