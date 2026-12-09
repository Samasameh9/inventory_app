import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/category.dart';
import '../widgets/common.dart';

/// Main screen 2: categories (full CRUD)
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final db = DatabaseHelper.instance;
  List<Category> categories = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final result = await db.getCategories();
    if (!mounted) return;
    setState(() {
      categories = result;
      loading = false;
    });
  }

  // One dialog used for both Add (category == null) and Edit
  Future<void> showCategoryDialog([Category? category]) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: category?.name ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(category == null ? 'Add Category' : 'Edit Category'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Category name'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Name is required';
              }
              return null;
            },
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
    final name = controller.text.trim();

    try {
      if (category == null) {
        await db.insertCategory(name);
      } else {
        await db.updateCategory(category.id!, name);
      }
      await loadData();
      if (!mounted) return;
      showMessage(context, 'Category saved');
    } catch (e) {
      // name column is UNIQUE, so a duplicate name throws an error
      if (!mounted) return;
      showMessage(context, 'This category already exists', isError: true);
    }
  }

  Future<void> deleteCategory(Category category) async {
    final confirmed = await confirmDelete(context, category.name);
    if (!confirmed) return;

    try {
      await db.deleteCategory(category.id!);
      await loadData();
      if (!mounted) return;
      showMessage(context, 'Category deleted');
    } catch (e) {
      // The foreign key (RESTRICT) blocks deleting a category that has products
      if (!mounted) return;
      showMessage(context, 'Cannot delete: this category has products',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCategoryDialog(),
        child: const Icon(Icons.add),
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (categories.isEmpty) {
      return const EmptyState(icon: Icons.category, message: 'No categories yet');
    }
    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: const IconBadge(icon: Icons.category_outlined, color: AppColors.primary),
            title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => showCategoryDialog(category),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                  onPressed: () => deleteCategory(category),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}