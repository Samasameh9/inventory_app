class Supplier {
  final int? id;
  final String name;
  final String phone;

  Supplier({this.id, required this.name, required this.phone});

  factory Supplier.fromMap(Map<String, Object?> map) {
    return Supplier(
      id: map['id'] as int,
      name: map['name'] as String,
      phone: map['phone'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {'name': name, 'phone': phone};
  }
}
