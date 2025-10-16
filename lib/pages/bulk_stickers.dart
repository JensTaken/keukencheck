import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/widgets/bulk/product_widget.dart';
import 'package:keukencheck/widgets/bulk/category_slider.dart';
import 'package:keukencheck/widgets/print/select_and_print.dart';

class BulkStickers extends StatefulWidget {
  final List<Product> products;
  final List<String> employees;
  final Function()? onRefresh;
  const BulkStickers({
    super.key,
    required this.products,
    required this.employees,
    this.onRefresh,
  });

  @override
  State<BulkStickers> createState() => _BulkStickersState();
}

class _BulkStickersState extends State<BulkStickers> {
  late List<Product> products;
  late List<Category> categories;
  Category? selectedCategory;
  bool isRefreshing = false;

  @override
  void initState() {
    super.initState();
    products = widget.products.map((product) => product.copyWith()).toList();
    categories = [];
    for (var product in products) {
      categories.addAll(product.categories);
    }
    categories = categories.toSet().toList();
  }

  @override
  void didUpdateWidget(BulkStickers oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.products != widget.products) {
      products = widget.products.map((product) => product.copyWith()).toList();
      categories = [];
      for (var product in products) {
        categories.addAll(product.categories);
      }
      categories = categories.toSet().toList();
    }
  }

  void updateProduct(int index, Product updatedProduct) {
    setState(() {
      products[index] = updatedProduct;
    });
  }

  void onCategoryChanged(Category? category) {
    setState(() {
      selectedCategory = category;
    });
  }

  void resetAllValues() {
    setState(() {
      for (int i = 0; i < products.length; i++) {
        products[i] = products[i].copyWith(selected: false, quantity: 1);
      }
      selectedCategory = null;
    });
  }

  Future<void> _refreshData() async {
    if (widget.onRefresh != null && !isRefreshing) {
      setState(() {
        isRefreshing = true;
      });
      
      try {
        await widget.onRefresh!();
        await Future.delayed(const Duration(milliseconds: 500));
      } finally {
        if (mounted) {
          setState(() {
            isRefreshing = false;
          });
        }
      }
    }
  }

  List<Product> get filteredProducts {
    if (selectedCategory == null) {
      return products;
    }
    return products
        .where((product) => product.categories.contains(selectedCategory))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final selectedProducts = products
        .where((product) => product.selected)
        .toList();
    final selectedCount = products
        .where((product) => product.selected)
        .fold(0, (sum, product) => sum + product.quantity);
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CategorySlider(
                  categories: categories,
                  selectedCategory: selectedCategory,
                  onCategoryChanged: onCategoryChanged,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                width: 48,
                child: IconButton(
                  onPressed: isRefreshing ? null : _refreshData,
                  icon: isRefreshing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF757575), // Static color instead of Colors.grey[600]
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.refresh,
                          color: Color(0xFF616161), // Static color instead of Colors.grey[700]
                          size: 24,
                        ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFF5F5F5), // Static color instead of Colors.grey[100]
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(
                        color: Color(0xFFE0E0E0), // Static color instead of Colors.grey[300]
                        width: 1,
                      ),
                    ),
                  ),
                  tooltip: 'Ververs data',
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final product = filteredProducts[index];
                final originalIndex = products.indexOf(product);
                return ProductWidget(
                  key: ValueKey(product.name), // Stable key for performance
                  product: product,
                  onProductUpdate: (Product updatedProduct) {
                    updateProduct(originalIndex, updatedProduct);
                  },
                );
              },
            ),
          ),
          SelectAndPrint(
            employees: widget.employees,
            products: selectedProducts,
            title: "Print $selectedCount stickers",
            onPrintCompleted: resetAllValues,
          ),
        ],
      ),
    );
  }
}
