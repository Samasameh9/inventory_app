class Product {
  final int? id;
  final String name;
  final double price;
  final int quantity;
  final int minQuantity; // below or equal to this = "low stock"
  final int categoryId;
  final int supplierId;
  final String categoryName; // from JOIN
  final String supplierName; // from JOIN

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.minQuantity,
    required this.categoryId,
    required this.supplierId,
    this.categoryName = '',
    this.supplierName = '',
  });

  bool get isLow => quantity <= minQuantity;

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map['id'] as int,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      minQuantity: map['min_quantity'] as int,
      categoryId: map['category_id'] as int,
      supplierId: map['supplier_id'] as int,
      categoryName: (map['category_name'] as String?) ?? '',
      supplierName: (map['supplier_name'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
      'min_quantity': minQuantity,
      'category_id': categoryId,
      'supplier_id': supplierId,
    };
  }
}
