// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../models/product_model.dart';
// import '../providers/catalog_provider.dart';
// import 'admin_add_edit_product_screen.dart';

// /// Product management for admin: list, add, edit, toggle featured/stock, delete.
// class AdminCatalogTab extends StatefulWidget {
//   const AdminCatalogTab({super.key});

//   @override
//   State<AdminCatalogTab> createState() => _AdminCatalogTabState();
// }

// class _AdminCatalogTabState extends State<AdminCatalogTab> {
//   final TextEditingController _search = TextEditingController();

//   @override
//   void dispose() {
//     _search.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final catalog = context.watch<CatalogProvider>();
//     final q = _search.text.trim().toLowerCase();
//     var list = catalog.products;
//     if (q.isNotEmpty) {
//       list = list
//           .where(
//             (p) =>
//                 p.name.toLowerCase().contains(q) ||
//                 p.brand.toLowerCase().contains(q) ||
//                 p.category.toLowerCase().contains(q),
//           )
//           .toList();
//     }
//     list = List<Product>.from(list)..sort((a, b) => a.name.compareTo(b.name));

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         TextField(
//           controller: _search,
//           onChanged: (_) => setState(() {}),
//           decoration: const InputDecoration(
//             labelText: 'Search catalog',
//             prefixIcon: Icon(Icons.search),
//           ),
//         ),
//         const SizedBox(height: 10),
//         Row(
//           children: [
//             Text('${list.length} products', style: Theme.of(context).textTheme.titleSmall),
//             const Spacer(),
//             FilledButton.icon(
//               onPressed: () async {
//                 final ok = await Navigator.push<bool>(
//                   context,
//                   MaterialPageRoute(builder: (_) => const AdminAddEditProductScreen()),
//                 );
//                 if (ok == true && context.mounted) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Catalog updated')),
//                   );
//                 }
//               },
//               icon: const Icon(Icons.add_rounded),
//               label: const Text('Add product'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 8),
//         Expanded(
//           child: list.isEmpty
//               ? Center(
//                   child: Padding(
//                     padding: const EdgeInsets.all(24),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.inventory_2_outlined, size: 56, color: Colors.grey.shade400),
//                         const SizedBox(height: 12),
//                         const Text(
//                           'No products yet',
//                           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           'Tap Add product to upload image, price, and details.',
//                           textAlign: TextAlign.center,
//                           style: TextStyle(color: Colors.grey.shade600),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               : ListView.separated(
//                   itemCount: list.length,
//                   separatorBuilder: (_, __) => const SizedBox(height: 8),
//                   itemBuilder: (context, i) {
//                     final p = list[i];
//                     return Card(
//                       child: Padding(
//                         padding: const EdgeInsets.all(10),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: BorderRadius.circular(12),
//                                   child: SizedBox(
//                                     width: 72,
//                                     height: 72,
//                                     child: p.image.isNotEmpty
//                                         ? Image.network(p.image, fit: BoxFit.cover)
//                                         : const ColoredBox(color: Color(0xFFE3F0FA)),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         p.name,
//                                         style: const TextStyle(fontWeight: FontWeight.w800),
//                                       ),
//                                       Text(
//                                         '${p.brand} • ${p.category}',
//                                         style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         '\$${p.price.toStringAsFixed(0)}',
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.w900,
//                                           color: Color(0xFF1B3A5C),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//                             Wrap(
//                               spacing: 8,
//                               runSpacing: 4,
//                               children: [
//                                 FilterChip(
//                                   label: Text(p.inStock ? 'In stock' : 'Out of stock'),
//                                   selected: p.inStock,
//                                   onSelected: (_) => _toggleField(p, 'inStock', !p.inStock),
//                                 ),
//                                 FilterChip(
//                                   label: const Text('Featured'),
//                                   selected: p.isFeatured,
//                                   onSelected: (_) => _toggleField(p, 'isFeatured', !p.isFeatured),
//                                 ),
//                               ],
//                             ),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.end,
//                               children: [
//                                 TextButton.icon(
//                                   onPressed: () async {
//                                     final ok = await Navigator.push<bool>(
//                                       context,
//                                       MaterialPageRoute(
//                                         builder: (_) => AdminAddEditProductScreen(existing: p),
//                                       ),
//                                     );
//                                     if (ok == true && context.mounted) {
//                                       ScaffoldMessenger.of(context).showSnackBar(
//                                         const SnackBar(content: Text('Product updated')),
//                                       );
//                                     }
//                                   },
//                                   icon: const Icon(Icons.edit_outlined, size: 18),
//                                   label: const Text('Edit'),
//                                 ),
//                                 TextButton.icon(
//                                   onPressed: () => _confirmDelete(p),
//                                   icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
//                                   label: const Text('Delete', style: TextStyle(color: Colors.red)),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//         ),
//       ],
//     );
//   }

//   Future<void> _toggleField(Product p, String field, bool value) async {
//     await FirebaseFirestore.instance.collection('products').doc(p.id).set(
//       {field: value},
//       SetOptions(merge: true),
//     );
//   }

//   Future<void> _confirmDelete(Product p) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete product'),
//         content: Text('Remove "${p.name}" from the store?'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
//           FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
//         ],
//       ),
//     );
//     if (ok != true) return;
//     await FirebaseFirestore.instance.collection('products').doc(p.id).delete();
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product removed')));
//   }
// }
