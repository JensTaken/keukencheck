import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';

class CategorySlider extends StatelessWidget {
  final List<Category> categories;
  final Category? selectedCategory;
  final Function(Category?) onCategoryChanged;

  const CategorySlider({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 0, right: 0),
        itemCount: categories.length + 1, 
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildCategoryChip(
              label: 'Alle',
              isSelected: selectedCategory == null,
              onTap: () => onCategoryChanged(null),
            );
          }
          
          final category = categories[index - 1];
          return _buildCategoryChip(
            label: _getCategoryDisplayName(category),
            isSelected: selectedCategory == category,
            onTap: () => onCategoryChanged(category),
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 16,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: Colors.grey[100],
        selectedColor: Colors.grey[800],
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: isSelected ? Colors.grey[800]! : Colors.grey[300]!,
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  String _getCategoryDisplayName(Category category) {
    switch (category) {
      case Category.garnering:
        return 'Garnering';
      case Category.warm:
        return 'Warm';
      case Category.koud:
        return 'Koud';
      case Category.bediening:
        return 'Bediening';
      case Category.vries:
        return 'Vries';
      case Category.lunch:
        return 'Lunch';
      case Category.saladiere:
        return 'Saladière';
    }
  }
}
