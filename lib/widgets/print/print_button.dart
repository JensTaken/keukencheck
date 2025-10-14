import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';

class PrintButton extends StatelessWidget {
  const PrintButton({
    super.key, 
    required this.employee, 
    required this.products, 
    required this.title,
    required this.isLoading,
    required this.onPrintPressed,
  });
  final String? employee;
  final String title;
  final List<Product> products;
  final bool isLoading;
  final VoidCallback? onPrintPressed;

  @override
  Widget build(BuildContext context) {
    final bool canPrint = employee != null && employee != "" && products.isNotEmpty && 
        products.every((product) => 
            product.name.isNotEmpty) && !isLoading;
    
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: canPrint ? onPrintPressed : null,
        icon: isLoading 
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Icon(Icons.print, size: 18),
        label: Text(
          isLoading ? 'Printing...' : title,
          style: TextStyle(fontSize: 14),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: canPrint ? Colors.black : Colors.grey,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}