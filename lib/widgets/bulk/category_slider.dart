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

  
  static const Map<Category, String> _categoryNames = {
    Category.garnering: 'Garnering',
    Category.warm: 'Warm',
    Category.koud: 'Koud',
    Category.bediening: 'Bediening',
    Category.vriezer: 'Vriezer',
    Category.lunch: 'Lunch',
    Category.saladiere: 'Saladière',
  };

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
            label: _categoryNames[category] ?? category.toString(),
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
            color: isSelected ? Colors.white : const Color(0xFF616161), 
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 16,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: const Color(0xFFF5F5F5), 
        selectedColor: const Color(0xFF424242), 
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: isSelected ? const Color(0xFF424242) : const Color(0xFFE0E0E0), 
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
