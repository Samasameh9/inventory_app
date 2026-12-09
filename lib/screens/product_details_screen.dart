import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/product.dart';
import '../widgets/common.dart';
import 'product_form_screen.dart';

/// Shows one product (data is passed from the list).
/// Change the stock with + / -, edit, or delete.
class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final db = DatabaseHelper.instance;
  late Product product;

  @override
  void initState() {
    super.initState();
    product = widget.product;
  }

  Future<void> changeQuantity(int delta) async {
    await db.changeQuantity(product.id!, delta);
    final updated = await db.getProduct(product.id!);
    if (!mounted || updated == null) return;
    setState(() => product = updated);
  }

  Future<void> edit() async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
    if (message != null && mounted) {
      Navigator.pop(context, message); // go back to the list and refresh it
    }
  }

  Future<void> delete() async {
    final confirmed = await confirmDelete(context, product.name);
    if (!confirmed || !mounted) return;

    try {
      await db.deleteProduct(product.id!);
      if (!mounted) return;
      Navigator.pop(context, 'Product deleted');
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Could not delete the product', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stockColor = product.isLow ? AppColors.low : AppColors.ok;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product'),
        actions: [
          IconButton(
              icon: const Icon(Icons.edit_outlined), tooltip: 'Edit', onPressed: edit),
          IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.danger),
              tooltip: 'Delete',
              onPressed: delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Main info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    Chip(
                        avatar: const Icon(Icons.category_outlined, size: 18),
                        label: Text(product.categoryName)),
                    Chip(
                        avatar: const Icon(Icons.local_shipping_outlined, size: 18),
                        label: Text(product.supplierName)),
                  ]),
                  const SizedBox(height: 16),
                  Text(product.price.toStringAsFixed(2),
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                  const Text('Price', style: TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Stock control
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('In stock',
                      style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        iconSize: 28,
                        icon: const Icon(Icons.remove),
                        onPressed: product.quantity > 0 ? () => changeQuantity(-1) : null,
                      ),
                      SizedBox(
                        width: 120,
                        child: Text('${product.quantity}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 44, fontWeight: FontWeight.w800, color: stockColor)),
                      ),
                      IconButton.filled(
                        iconSize: 28,
                        style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                        icon: const Icon(Icons.add),
                        onPressed: () => changeQuantity(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Reorder at ${product.minQuantity} or less',
                      style: const TextStyle(color: AppColors.muted)),
                  if (product.isLow) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.low.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.low),
                          SizedBox(width: 6),
                          Text('Low stock',
                              style: TextStyle(
                                  color: AppColors.low, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}