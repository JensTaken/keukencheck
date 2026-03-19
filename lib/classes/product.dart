class Product {
  final String name;
  final int days;
  final List<Category> categories;
  final bool selected;
  final int quantity;
  final DateTime? expiryDateTime;
  
  Product({
    this.selected = false,
    this.quantity = 1,
    required this.name,
    required this.days,
    required this.categories,
    this.expiryDateTime,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final cats = (json['categories'] as List<dynamic>? ?? [])
        .map((c) => Category.values.firstWhere(
              (cat) => cat.toString().toLowerCase().split('.').last == c.toString().toLowerCase(),
            ))
        .toList();

    return Product(
      name: json['name'] as String,
      days: json['days'] as int,
      categories: cats,
    );
  }

  Product copyWith({
    String? name,
    int? days,
    List<Category>? categories,
    bool? selected,
    int? quantity,
    DateTime? expiryDateTime,
  }) {
    return Product(
      name: name ?? this.name,
      days: days ?? this.days,
      categories: categories ?? this.categories,
      selected: selected ?? this.selected,
      quantity: quantity ?? this.quantity,
      expiryDateTime: expiryDateTime ?? this.expiryDateTime,
    );
  }

  // Map<String, dynamic> toJson() {
  //   return {
  //     'name': name,
  //     'days': days,
  //     'categories': categories.map((c) => c.toString().toUpperCase().split('.').last).toList(),
  //   };
  // }
}

enum Category {warm, koud, bediening, vriezer, lunch, saladiere, garnering}