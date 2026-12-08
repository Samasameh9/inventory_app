import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../widgets/common.dart';
import 'product_details_screen.dart';
import 'product_form_screen.dart';

/// Main screen 1: list of products with search + filters
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final db = DatabaseHelper.instance;
  final searchController = TextEditingController();

  List<Product> products = [];
  List<Category> categories = [];
  int? selectedCategoryId; // null = all categories
  bool onlyLow = false; // filter: low stock only
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final cats = await db.getCategories();
    final result = await db.getProducts(
      search: searchController.text.trim(),
      categoryId: selectedCategoryId,
      onlyLow: onlyLow,
    );
    if (!mounted) return;
    setState(() {
      categories = cats;
      products = result;
      loading = false;
    });
  }

  // Opens another screen, and always reloads the list when we come back
  Future<void> openScreen(Widget screen) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    await loadData();
    if (message != null && mounted) {
      showMessage(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openScreen(const ProductFormScreen()),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Search box
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'Search products',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => loadData(),
            ),
          ),
          // Filters: category + low stock
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<int?>(
                    isExpanded: true,
                    value: selectedCategoryId,
                    hint: const Text('All categories'),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All categories'),
                      ),
                      ...categories.map(
                        (c) => DropdownMenuItem<int?>(
                            value: c.id, child: Text(c.name)),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => selectedCategoryId = value);
                      loadData();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                FilterChip(
                  label: const Text('Low stock'),
                  selected: onlyLow,
                  onSelected: (value) {
                    setState(() => onlyLow = value);
                    loadData();
                  },
                ),
              ],
            ),
          ),
          Expanded(child: buildList()),
        ],
      ),
    );
  }

  Widget buildList() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (products.isEmpty) {
      return const EmptyState(icon: Icons.inventory_2, message: 'No products found');
    }
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
            leading: IconBadge(
              icon: product.isLow
                  ? Icons.warning_amber_rounded
                  : Icons.inventory_2_outlined,
              color: product.isLow ? AppColors.low : AppColors.primary,
            ),
            title: Text(product.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              '${product.categoryName} • ${product.supplierName}\n'
              'Price: ${product.price.toStringAsFixed(2)}',
              style: const TextStyle(color: AppColors.muted, height: 1.4),
            ),
            isThreeLine: true,
            trailing: QtyBadge(quantity: product.quantity, low: product.isLow),
            // Pass the selected product to the details screen
            onTap: () => openScreen(ProductDetailsScreen(product: product)),
          ),
        );
      },
    );
  }
}