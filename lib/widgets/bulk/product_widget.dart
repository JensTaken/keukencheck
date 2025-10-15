import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/functions/dutch_dates.dart';

class ProductWidget extends StatelessWidget {
  final Product product;
  final Function(Product) onProductUpdate;

  const ProductWidget({
    super.key,
    required this.product,
    required this.onProductUpdate,
  });

  @override
  Widget build(BuildContext context) {
 
    final datewithdaysadded = DateTime.now().add(Duration(days: product.days));
    final expiryDate = DateTime(datewithdaysadded.year, datewithdaysadded.month, datewithdaysadded.day, 23, 59, 59);
    return Container(
      height: 90,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!, width: 1),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 6),
          Transform.scale(
            scale: 1.2,
            child: Checkbox(
              value: product.selected,
              onChanged: (bool? value) {
                onProductUpdate(product.copyWith(selected: value ?? false));
              },
              activeColor: Colors.black,
            ),
          ),

          SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Weg op: ${formatDutchDate(expiryDate, true)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey[300]!, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 42,
                        decoration: BoxDecoration(
                          color: product.quantity > 1
                              ? Colors.red
                              : Colors.grey[300],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: product.quantity > 1
                              ? () {
                                  onProductUpdate(
                                    product.copyWith(
                                      quantity: product.quantity - 1,
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.remove, size: 20),
                          color: product.quantity > 1
                              ? Colors.white
                              : Colors.grey[500],
                        ),
                      ),

                      Container(
                        width: 52,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: Colors.white),
                        child: Text(
                          '${product.quantity}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),

                      Container(
                        width: 44,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            onProductUpdate(
                              product.copyWith(quantity: product.quantity + 1),
                            );
                          },
                          icon: const Icon(Icons.add, size: 20),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
