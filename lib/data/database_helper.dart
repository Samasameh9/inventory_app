import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../models/supplier.dart';

/// All database work is here (SQLite using the sqflite package).
///
/// Tables:
///   categories (1) ---- (many) products   -> one-to-many
///   suppliers  (1) ---- (many) products   -> one-to-many
class DatabaseHelper {
  // Singleton: one shared instance in the whole app
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _openDb();
    return _db!;
  }

  Future<Database> _openDb() async {
    final path = join(await getDatabasesPath(), 'inventory.db');
    return openDatabase(
      path,
      version: 1,
      // Foreign keys are OFF by default in SQLite, so we turn them on
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');
        await db.execute('''
          CREATE TABLE suppliers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            price REAL NOT NULL,
            quantity INTEGER NOT NULL,
            min_quantity INTEGER NOT NULL,
            category_id INTEGER NOT NULL,
            supplier_id INTEGER NOT NULL,
            FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT,
            FOREIGN KEY (supplier_id) REFERENCES suppliers (id) ON DELETE RESTRICT
          )
        ''');
      },
    );
  }

  // ---------------- Categories (full CRUD) ----------------

  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'name');
    return rows.map(Category.fromMap).toList();
  }

  Future<void> insertCategory(String name) async {
    final db = await database;
    await db.insert('categories', {'name': name});
  }

  Future<void> updateCategory(int id, String name) async {
    final db = await database;
    await db.update('categories', {'name': name}, where: 'id = ?', whereArgs: [id]);
  }

  // Throws if the category still has products (ON DELETE RESTRICT)
  Future<void> deleteCategory(int id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Suppliers (full CRUD) ----------------

  Future<List<Supplier>> getSuppliers() async {
    final db = await database;
    final rows = await db.query('suppliers', orderBy: 'name');
    return rows.map(Supplier.fromMap).toList();
  }

  Future<void> insertSupplier(Supplier supplier) async {
    final db = await database;
    await db.insert('suppliers', supplier.toMap());
  }

  Future<void> updateSupplier(Supplier supplier) async {
    final db = await database;
    await db.update('suppliers', supplier.toMap(),
        where: 'id = ?', whereArgs: [supplier.id]);
  }

  // Throws if the supplier still has products (ON DELETE RESTRICT)
  Future<void> deleteSupplier(int id) async {
    final db = await database;
    await db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Products (full CRUD + search/filter) ----------------

  // Base query: product + its category name + its supplier name
  static const String _productSelect = '''
    SELECT p.id, p.name, p.price, p.quantity, p.min_quantity,
           p.category_id, p.supplier_id,
           c.name AS category_name, s.name AS supplier_name
    FROM products p
    JOIN categories c ON c.id = p.category_id
    JOIN suppliers s ON s.id = p.supplier_id
  ''';

  Future<List<Product>> getProducts({
    String search = '',
    int? categoryId,
    bool onlyLow = false,
  }) async {
    final db = await database;
    final conditions = <String>[];
    final args = <Object?>[];

    if (search.isNotEmpty) {
      conditions.add('p.name LIKE ?');
      args.add('%$search%');
    }
    if (categoryId != null) {
      conditions.add('p.category_id = ?');
      args.add(categoryId);
    }
    if (onlyLow) {
      conditions.add('p.quantity <= p.min_quantity');
    }
    final whereSql = conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';

    final rows = await db.rawQuery(
      '$_productSelect $whereSql ORDER BY p.name',
      args,
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> getProduct(int id) async {
    final db = await database;
    final rows = await db.rawQuery('$_productSelect WHERE p.id = ?', [id]);
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<void> insertProduct(Product product) async {
    final db = await database;
    await db.insert('products', product.toMap());
  }

  Future<void> updateProduct(Product product) async {
    final db = await database;
    await db.update('products', product.toMap(),
        where: 'id = ?', whereArgs: [product.id]);
  }

  Future<void> deleteProduct(int id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // Add or remove from the stock (the quantity never goes below 0)
  Future<void> changeQuantity(int id, int delta) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE products SET quantity = MAX(quantity + ?, 0) WHERE id = ?',
      [delta, id],
    );
  }

  // ---------------- Summary ----------------

  Future<Map<String, num>> getSummary() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT COUNT(*) AS total,
             COALESCE(SUM(CASE WHEN quantity <= min_quantity THEN 1 ELSE 0 END), 0) AS low,
             COALESCE(SUM(price * quantity), 0) AS value
      FROM products
    ''');
    final row = rows.first;
    return {
      'total': row['total'] as num,
      'low': row['low'] as num,
      'value': row['value'] as num,
    };
  }

  // Number of products in every category (categories with 0 products too)
  Future<List<Map<String, Object?>>> getCategoryCounts() async {
    final db = await database;
    return db.rawQuery('''
      SELECT c.name AS name, COUNT(p.id) AS count
      FROM categories c
      LEFT JOIN products p ON p.category_id = c.id
      GROUP BY c.id
      ORDER BY c.name
    ''');
  }
}
