class Product {
  final String name;
  final int days;
  final List<Category> categories;
  final bool selected;
  final int quantity;
  
  Product({
    this.selected = false,
    this.quantity = 1,
    required this.name,
    required this.days,
    required this.categories,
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
  }) {
    return Product(
      name: name ?? this.name,
      days: days ?? this.days,
      categories: categories ?? this.categories,
      selected: selected ?? this.selected,
      quantity: quantity ?? this.quantity,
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

enum Category {warm, koud, bediening, vries, lunch, saladiere, garnering}