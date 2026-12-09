import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/supplier.dart';
import '../widgets/common.dart';

/// Main screen 3: suppliers (full CRUD)
class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final db = DatabaseHelper.instance;
  List<Supplier> suppliers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final result = await db.getSuppliers();
    if (!mounted) return;
    setState(() {
      suppliers = result;
      loading = false;
    });
  }

  // One dialog used for both Add (supplier == null) and Edit
  Future<void> showSupplierDialog([Supplier? supplier]) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: supplier?.name ?? '');
    final phoneController = TextEditingController(text: supplier?.phone ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(supplier == null ? 'Add Supplier' : 'Edit Supplier'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Phone is required';
                  }
                  // digits only, between 10 and 15 digits
                  if (!RegExp(r'^[0-9]{10,15}$').hasMatch(value.trim())) {
                    return 'Enter a valid phone number (digits only)';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved != true) return;

    final newSupplier = Supplier(
      id: supplier?.id,
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
    );
    if (supplier == null) {
      await db.insertSupplier(newSupplier);
    } else {
      await db.updateSupplier(newSupplier);
    }
    await loadData();
    if (!mounted) return;
    showMessage(context, 'Supplier saved');
  }

  Future<void> deleteSupplier(Supplier supplier) async {
    final confirmed = await confirmDelete(context, supplier.name);
    if (!confirmed) return;

    try {
      await db.deleteSupplier(supplier.id!);
      await loadData();
      if (!mounted) return;
      showMessage(context, 'Supplier deleted');
    } catch (e) {
      // The foreign key (RESTRICT) blocks deleting a supplier that has products
      if (!mounted) return;
      showMessage(context, 'Cannot delete: this supplier has products',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suppliers')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showSupplierDialog(),
        child: const Icon(Icons.add),
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (suppliers.isEmpty) {
      return const EmptyState(icon: Icons.local_shipping, message: 'No suppliers yet');
    }
    return ListView.builder(
      itemCount: suppliers.length,
      itemBuilder: (context, index) {
        final supplier = suppliers[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: const IconBadge(icon: Icons.local_shipping_outlined, color: AppColors.primary),
            title: Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(supplier.phone, style: const TextStyle(color: AppColors.muted)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => showSupplierDialog(supplier),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                  onPressed: () => deleteSupplier(supplier),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
