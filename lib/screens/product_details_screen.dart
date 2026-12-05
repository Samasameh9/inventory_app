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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: edit,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            onPressed: delete,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text('Category: ${product.categoryName}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Supplier: ${product.supplierName}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Price: ${product.price.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Minimum quantity: ${product.minQuantity}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            const Text('Stock', style: TextStyle(fontSize: 18)),
            Row(
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.remove),
                  onPressed: product.quantity > 0 ? () => changeQuantity(-1) : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    '${product.quantity}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: product.isLow ? Colors.red : Colors.green,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  onPressed: () => changeQuantity(1),
                ),
              ],
            ),
            if (product.isLow)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Low stock!',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
