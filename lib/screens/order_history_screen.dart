import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';

/// Entry point — routes to UserOrderHistory or AdminOrderHistory
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.read<AuthProvider>().isAdmin;
    return isAdmin
        ? const _AdminOrderHistory()
        : const _UserOrderHistory();
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// USER ORDER HISTORY  — Amazon / Daraz style
// ═══════════════════════════════════════════════════════════════════════════
class _UserOrderHistory extends StatelessWidget {
  const _UserOrderHistory();

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('My Orders',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0D1B2A),
      ),
      body: orders.isEmpty
          ? _UserEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: orders.length,
              itemBuilder: (_, i) => _UserOrderCard(order: orders[i]),
            ),
    );
  }
}

// ── User Empty State ──────────────────────────────────────────────────────
class _UserEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xFFE3F0FA),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shopping_bag_outlined,
                size: 52, color: Color(0xFF5EB7E8)),
          ),
          const SizedBox(height: 20),
          const Text('No orders yet',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D1B2A))),
          const SizedBox(height: 8),
          Text('Start shopping to see your orders here.',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}

// ── User Order Card — Amazon/Daraz style ──────────────────────────────────
class _UserOrderCard extends StatelessWidget {
  const _UserOrderCard({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top header band ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFD),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                  bottom: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ORDER PLACED',
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 2),
                      Text(_formatDate(order.createdAt),
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0D1B2A))),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL',
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 2),
                      Text(
                        '\$${order.grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0D1B2A)),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('ORDER #',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5)),
                    const SizedBox(height: 2),
                    Text(
                      order.id.length > 14
                          ? '…${order.id.substring(order.id.length - 10)}'
                          : order.id,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF5EB7E8)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Status Banner ─────────────────────────────────────────
          _StatusBanner(status: order.status),

          // ── Progress Timeline ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: _UserTimeline(currentStatus: order.status),
          ),

          // ── Items preview ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: _ItemsPreview(items: order.items),
          ),

          // ── Shipping address ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: Color(0xFF5EB7E8)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${order.shippingAddress}, ${order.city}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),

          // ── Price breakdown expander ──────────────────────────────
          _PriceExpander(order: order),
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

// ── Status Banner ─────────────────────────────────────────────────────────
class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});
  final OrderStatus status;

  Color get _color {
    switch (status) {
      case OrderStatus.delivered:
        return const Color(0xFF15803D);
      case OrderStatus.outForDelivery:
        return const Color(0xFF2563EB);
      case OrderStatus.shipped:
        return const Color(0xFF7C3AED);
      case OrderStatus.packed:
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData get _icon {
    switch (status) {
      case OrderStatus.delivered:
        return Icons.check_circle_rounded;
      case OrderStatus.outForDelivery:
        return Icons.local_shipping_rounded;
      case OrderStatus.shipped:
        return Icons.flight_takeoff_rounded;
      case OrderStatus.packed:
        return Icons.inventory_2_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  String get _message {
    switch (status) {
      case OrderStatus.delivered:
        return 'Delivered — Enjoy your laptop!';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery — Arriving today!';
      case OrderStatus.shipped:
        return 'Shipped — On its way to you';
      case OrderStatus.packed:
        return 'Packed — Being prepared for dispatch';
      default:
        return 'Processing — We\'ve received your order';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(_icon, color: _color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _message,
              style: TextStyle(
                  color: _color,
                  fontWeight: FontWeight.w700,
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Progress Timeline (horizontal dots) ──────────────────────────────────
class _UserTimeline extends StatelessWidget {
  const _UserTimeline({required this.currentStatus});
  final OrderStatus currentStatus;

  static const _steps = [
    OrderStatus.processing,
    OrderStatus.packed,
    OrderStatus.shipped,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];
  static const _labels = [
    'Ordered',
    'Packed',
    'Shipped',
    'On Way',
    'Delivered',
  ];
  static const _icons = [
    Icons.receipt_long_rounded,
    Icons.inventory_2_rounded,
    Icons.flight_takeoff_rounded,
    Icons.local_shipping_rounded,
    Icons.home_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final idx = _steps.indexOf(currentStatus);
    return Row(
      children: List.generate(_steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          final done = i ~/ 2 < idx;
          return Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: done
                    ? const LinearGradient(
                        colors: [Color(0xFF5EB7E8), Color(0xFF5EB7E8)])
                    : null,
                color: done ? null : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }
        final si = i ~/ 2;
        final done = si <= idx;
        final active = si == idx;
        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: active ? 32 : 26,
              height: active ? 32 : 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? const Color(0xFF5EB7E8) : Colors.grey.shade100,
                border: Border.all(
                  color: done ? const Color(0xFF5EB7E8) : Colors.grey.shade300,
                  width: active ? 2.5 : 1.5,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                            color: const Color(0xFF5EB7E8).withOpacity(0.35),
                            blurRadius: 8)
                      ]
                    : null,
              ),
              child: Icon(_icons[si],
                  size: active ? 16 : 13,
                  color: done ? Colors.white : Colors.grey.shade400),
            ),
            const SizedBox(height: 4),
            Text(
              _labels[si],
              style: TextStyle(
                fontSize: 9,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: done
                    ? const Color(0xFF0D1B2A)
                    : Colors.grey.shade400,
              ),
            ),
          ],
        );
      }),
    );
  }
}

// ── Items Preview ─────────────────────────────────────────────────────────
class _ItemsPreview extends StatelessWidget {
  const _ItemsPreview({required this.items});
  final List<OrderItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${items.length} item${items.length > 1 ? 's' : ''}',
            style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: Color(0xFF0D1B2A))),
        const SizedBox(height: 10),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: item.image.isNotEmpty
                        ? Image.network(item.image,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _placeholder())
                        : _placeholder(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFF0D1B2A))),
                        const SizedBox(height: 2),
                        Text(
                          'Qty: ${item.quantity}  •  \$${item.price.toStringAsFixed(0)} each',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  Text('\$${item.subtotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Color(0xFF0D1B2A))),
                ],
              ),
            )),
      ],
    );
  }

  Widget _placeholder() => Container(
        width: 56,
        height: 56,
        color: Colors.grey.shade100,
        child: const Icon(Icons.laptop, color: Colors.grey, size: 28),
      );
}

// ── Price Expander ────────────────────────────────────────────────────────
class _PriceExpander extends StatefulWidget {
  const _PriceExpander({required this.order});
  final OrderModel order;

  @override
  State<_PriceExpander> createState() => _PriceExpanderState();
}

class _PriceExpanderState extends State<_PriceExpander> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
              children: [
                Text('Order Total: ',
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey.shade600)),
                Text('\$${widget.order.grandTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: Color(0xFF0D1B2A))),
                const Spacer(),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      size: 20, color: Colors.grey.shade500),
                ),
                Text(_open ? 'Hide' : 'Details',
                    style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5EB7E8),
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: _PriceBreakdown(order: widget.order),
          crossFadeState:
              _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 220),
        ),
      ],
    );
  }
}

class _PriceBreakdown extends StatelessWidget {
  const _PriceBreakdown({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          _bRow('Items total', '\$${order.itemsTotal.toStringAsFixed(2)}'),
          _bRow(
              'Shipping',
              order.shippingFee == 0
                  ? 'FREE'
                  : '\$${order.shippingFee.toStringAsFixed(2)}',
              valueColor: order.shippingFee == 0
                  ? const Color(0xFF15803D)
                  : null),
          _bRow('Tax (6%)', '\$${order.taxAmount.toStringAsFixed(2)}'),
          Divider(height: 16, color: Colors.grey.shade200),
          _bRow('Grand Total',
              '\$${order.grandTotal.toStringAsFixed(2)}',
              bold: true),
        ],
      ),
    );
  }

  Widget _bRow(String label, String value,
      {bool bold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight:
                      bold ? FontWeight.w800 : FontWeight.w500,
                  fontSize: 13,
                  color: bold
                      ? const Color(0xFF0D1B2A)
                      : Colors.grey.shade600)),
          Text(value,
              style: TextStyle(
                  fontWeight:
                      bold ? FontWeight.w900 : FontWeight.w600,
                  fontSize: bold ? 14 : 13,
                  color: valueColor ??
                      (bold
                          ? const Color(0xFF0D1B2A)
                          : Colors.grey.shade700))),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ADMIN ORDER HISTORY  — clean management UI
// ═══════════════════════════════════════════════════════════════════════════
class _AdminOrderHistory extends StatefulWidget {
  const _AdminOrderHistory();

  @override
  State<_AdminOrderHistory> createState() => _AdminOrderHistoryState();
}

class _AdminOrderHistoryState extends State<_AdminOrderHistory> {
  OrderStatus? _filter;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allOrders = context.watch<OrderProvider>().orders;
    final q = _searchCtrl.text.trim().toLowerCase();

    var list = _filter == null
        ? allOrders
        : allOrders.where((o) => o.status == _filter).toList();

    if (q.isNotEmpty) {
      list = list
          .where((o) =>
              o.id.toLowerCase().contains(q) ||
              o.recipientName.toLowerCase().contains(q) ||
              o.userEmail.toLowerCase().contains(q))
          .toList();
    }

    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF111827),
        cardColor: const Color(0xFF1F2937),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF111827),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1F2937),
          title: const Text('All Orders',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: _AdminFilterBar(
              selected: _filter,
              onSelected: (s) => setState(() => _filter = s),
            ),
          ),
        ),
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search by name, email, order ID…',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: const Icon(Icons.search,
                      color: Colors.orange),
                  filled: true,
                  fillColor: const Color(0xFF1F2937),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              child: Row(
                children: [
                  Text('${list.length} orders',
                      style: TextStyle(
                          color: Colors.grey.shade400, fontSize: 13)),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text('No orders found',
                          style: TextStyle(color: Colors.grey.shade500)))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      itemCount: list.length,
                      itemBuilder: (_, i) =>
                          _AdminOrderCard(order: list[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Admin Filter Bar ──────────────────────────────────────────────────────
class _AdminFilterBar extends StatelessWidget {
  const _AdminFilterBar({required this.selected, required this.onSelected});
  final OrderStatus? selected;
  final ValueChanged<OrderStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: const Color(0xFF1F2937),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          _AChip(
              label: 'All',
              active: selected == null,
              color: Colors.orange,
              onTap: () => onSelected(null)),
          ...OrderStatus.values.map((s) => _AChip(
                label: s.displayName,
                active: selected == s,
                color: _statusColor(s),
                onTap: () => onSelected(s),
              )),
        ],
      ),
    );
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.delivered:
        return const Color(0xFF22C55E);
      case OrderStatus.outForDelivery:
        return const Color(0xFF60A5FA);
      case OrderStatus.shipped:
        return const Color(0xFFA78BFA);
      case OrderStatus.packed:
        return const Color(0xFFFBBF24);
      default:
        return const Color(0xFF94A3B8);
    }
  }
}

class _AChip extends StatelessWidget {
  const _AChip(
      {required this.label,
      required this.active,
      required this.color,
      required this.onTap});
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: active ? color : Colors.grey.shade700),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? color : Colors.grey.shade500)),
      ),
    );
  }
}

// ── Admin Order Card ──────────────────────────────────────────────────────
class _AdminOrderCard extends StatefulWidget {
  const _AdminOrderCard({required this.order});
  final OrderModel order;

  @override
  State<_AdminOrderCard> createState() => _AdminOrderCardState();
}

class _AdminOrderCardState extends State<_AdminOrderCard> {
  bool _expanded = false;

  Color get _statusColor {
    switch (widget.order.status) {
      case OrderStatus.delivered:
        return const Color(0xFF22C55E);
      case OrderStatus.outForDelivery:
        return const Color(0xFF60A5FA);
      case OrderStatus.shipped:
        return const Color(0xFFA78BFA);
      case OrderStatus.packed:
        return const Color(0xFFFBBF24);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  IconData get _statusIcon {
    switch (widget.order.status) {
      case OrderStatus.delivered:
        return Icons.check_circle_rounded;
      case OrderStatus.outForDelivery:
        return Icons.local_shipping_rounded;
      case OrderStatus.shipped:
        return Icons.flight_takeoff_rounded;
      case OrderStatus.packed:
        return Icons.inventory_2_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: _statusColor.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child:
                      Icon(_statusIcon, color: _statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.id,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                      const SizedBox(height: 2),
                      Text(o.recipientName,
                          style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(o.status.displayName,
                          style: TextStyle(
                              color: _statusColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 11)),
                    ),
                    const SizedBox(height: 4),
                    Text('\$${o.grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.w800,
                            fontSize: 15)),
                  ],
                ),
              ],
            ),
          ),
          // Sub info
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Row(
              children: [
                Icon(Icons.email_outlined,
                    size: 13, color: Colors.grey.shade500),
                const SizedBox(width: 5),
                Text(o.userEmail,
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade500)),
                const Spacer(),
                Icon(Icons.access_time_rounded,
                    size: 12, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(_fmtDate(o.createdAt),
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
          ),
          // Expand toggle
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: _expanded
                      ? BorderRadius.zero
                      : const BorderRadius.vertical(
                          bottom: Radius.circular(14))),
              child: Row(
                children: [
                  Text(_expanded ? 'Hide Details' : 'View Details',
                      style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Colors.orange, size: 18),
                  ),
                ],
              ),
            ),
          ),
          // Expanded details
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _AdminExpandedDetails(order: o),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime dt) {
    const m = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }
}

// ── Admin Expanded Details ────────────────────────────────────────────────
class _AdminExpandedDetails extends StatelessWidget {
  const _AdminExpandedDetails({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.read<OrderProvider>();

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF111827),
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(14)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: Colors.orange),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                    '${order.shippingAddress}, ${order.city}  •  ${order.phone}',
                    style: TextStyle(
                        color: Colors.grey.shade400, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Items
          Text('Items (${order.items.length})',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
          const SizedBox(height: 8),
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.image.isNotEmpty
                          ? Image.network(item.image,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _adminPlaceholder())
                          : _adminPlaceholder(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                          Text('Qty: ${item.quantity}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                    Text('\$${item.subtotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ],
                ),
              )),
          Divider(color: Colors.grey.shade800),
          // Price rows
          _aRow('Items', '\$${order.itemsTotal.toStringAsFixed(2)}'),
          _aRow(
              'Shipping',
              order.shippingFee == 0
                  ? 'FREE'
                  : '\$${order.shippingFee.toStringAsFixed(2)}'),
          _aRow('Tax', '\$${order.taxAmount.toStringAsFixed(2)}'),
          _aRow('Grand Total', '\$${order.grandTotal.toStringAsFixed(2)}',
              bold: true),
          const SizedBox(height: 14),
          // Status dropdown
          const Text('Update Status',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
          const SizedBox(height: 8),
          DropdownButtonFormField<OrderStatus>(
            value: order.status,
            dropdownColor: const Color(0xFF1F2937),
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1F2937),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade700),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade700),
              ),
            ),
            items: OrderStatus.values
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s.displayName,
                          style: const TextStyle(color: Colors.white)),
                    ))
                .toList(),
            onChanged: (s) async {
              if (s == null) return;
              await orderProvider.updateOrderStatus(order.id, s);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Status → ${s.displayName}'),
                  backgroundColor: Colors.orange,
                  behavior: SnackBarBehavior.floating,
                ));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _adminPlaceholder() => Container(
        width: 44,
        height: 44,
        color: Colors.grey.shade800,
        child: const Icon(Icons.laptop, color: Colors.grey, size: 22),
      );

  Widget _aRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: bold ? Colors.white : Colors.grey.shade500,
                  fontSize: 13,
                  fontWeight:
                      bold ? FontWeight.w800 : FontWeight.w500)),
          Text(value,
              style: TextStyle(
                  color: bold ? Colors.orange : Colors.grey.shade300,
                  fontSize: bold ? 14 : 13,
                  fontWeight:
                      bold ? FontWeight.w900 : FontWeight.w600)),
        ],
      ),
    );
  }
}