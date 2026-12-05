import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/supplier.dart';
import '../widgets/common.dart';

/// Add a new product, or edit an existing one (if [product] is passed)
class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final db = DatabaseHelper.instance;
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController priceController;
  late final TextEditingController quantityController;
  late final TextEditingController minQuantityController;

  List<Category> categories = [];
  List<Supplier> suppliers = [];
  int? selectedCategoryId;
  int? selectedSupplierId;
  bool loading = true;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    nameController = TextEditingController(text: p?.name ?? '');
    priceController =
        TextEditingController(text: p == null ? '' : p.price.toStringAsFixed(2));
    quantityController = TextEditingController(text: p == null ? '' : '${p.quantity}');
    minQuantityController =
        TextEditingController(text: p == null ? '' : '${p.minQuantity}');
    selectedCategoryId = p?.categoryId;
    selectedSupplierId = p?.supplierId;
    loadLists();
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    minQuantityController.dispose();
    super.dispose();
  }

  Future<void> loadLists() async {
    final cats = await db.getCategories();
    final sups = await db.getSuppliers();
    if (!mounted) return;
    setState(() {
      categories = cats;
      suppliers = sups;
      loading = false;
    });
  }

  // Validator for whole numbers that are 0 or more
  String? validateWholeNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final number = int.tryParse(value.trim());
    if (number == null) return 'Enter a whole number';
    if (number < 0) return '$fieldName cannot be negative';
    return null;
  }

  Future<void> save() async {
    // Runs all the validators. Stops if any field is invalid.
    if (!formKey.currentState!.validate()) return;

    final product = Product(
      id: widget.product?.id,
      name: nameController.text.trim(),
      price: double.parse(priceController.text.trim()),
      quantity: int.parse(quantityController.text.trim()),
      minQuantity: int.parse(minQuantityController.text.trim()),
      categoryId: selectedCategoryId!,
      supplierId: selectedSupplierId!,
    );

    if (isEditing) {
      await db.updateProduct(product);
    } else {
      await db.insertProduct(product);
    }
    if (!mounted) return;
    Navigator.pop(context, 'Product saved');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Product' : 'Add Product')),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    // A product needs a category and a supplier (foreign keys)
    if (categories.isEmpty || suppliers.isEmpty) {
      return const EmptyState(
        icon: Icons.info_outline,
        message: 'Add a category and a supplier first',
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: ListView(
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Product name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Price is required';
                }
                final price = double.tryParse(value.trim());
                if (price == null) return 'Enter a valid number';
                if (price < 0) return 'Price cannot be negative';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity in stock',
                border: OutlineInputBorder(),
              ),
              validator: (value) => validateWholeNumber(value, 'Quantity'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: minQuantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minimum quantity (low stock alert)',
                border: OutlineInputBorder(),
              ),
              validator: (value) => validateWholeNumber(value, 'Minimum quantity'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (value) => selectedCategoryId = value,
              validator: (value) => value == null ? 'Choose a category' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: selectedSupplierId,
              decoration: const InputDecoration(
                labelText: 'Supplier',
                border: OutlineInputBorder(),
              ),
              items: suppliers
                  .map((s) => DropdownMenuItem<int>(value: s.id, child: Text(s.name)))
                  .toList(),
              onChanged: (value) => selectedSupplierId = value,
              validator: (value) => value == null ? 'Choose a supplier' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
