import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/functions/dutch_dates.dart';

class ProductWidget extends StatefulWidget {
  final Product product;
  final Function(Product) onProductUpdate;

  const ProductWidget({
    super.key,
    required this.product,
    required this.onProductUpdate,
  });

  @override
  State<ProductWidget> createState() => _ProductWidgetState();
}

class _ProductWidgetState extends State<ProductWidget> {
  
  late String _formattedDate;

  @override
  void initState() {
    super.initState();
    _calculateFormattedDate();
  }

  @override
  void didUpdateWidget(ProductWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.product.days != widget.product.days) {
      _calculateFormattedDate();
    }
  }

  void _calculateFormattedDate() {
    final dateWithDaysAdded = DateTime.now().add(Duration(days: widget.product.days));
    final expiryDate = DateTime(
      dateWithDaysAdded.year,
      dateWithDaysAdded.month,
      dateWithDaysAdded.day,
      23,
      59,
      59,
    );
    _formattedDate = formatDutchDate(expiryDate, true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border.fromBorderSide(BorderSide(color: Color(0xFFE0E0E0), width: 1)), 
        borderRadius: BorderRadius.all(Radius.circular(10)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000), 
            spreadRadius: 1,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 6),
          Transform.scale(
            scale: 1.2,
            child: Checkbox(
              value: widget.product.selected,
              onChanged: (bool? value) {
                widget.onProductUpdate(widget.product.copyWith(selected: value ?? false));
              },
              activeColor: Colors.black,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Weg op: $_formattedDate', 
                  style: const TextStyle(fontSize: 12, color: Color(0xFF757575)), 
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
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F5F5), 
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    border: Border.fromBorderSide(BorderSide(color: Color(0xFFE0E0E0), width: 1)), 
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 42,
                        decoration: BoxDecoration(
                          color: widget.product.quantity > 1
                              ? Colors.red
                              : const Color(0xFFE0E0E0), 
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: widget.product.quantity > 1
                              ? () {
                                  widget.onProductUpdate(
                                    widget.product.copyWith(
                                      quantity: widget.product.quantity - 1,
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.remove, size: 20),
                          color: widget.product.quantity > 1
                              ? Colors.white
                              : const Color(0xFF9E9E9E), 
                        ),
                      ),
                      Container(
                        width: 52,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: Colors.white),
                        child: Text(
                          '${widget.product.quantity}',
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
                            widget.onProductUpdate(
                              widget.product.copyWith(quantity: widget.product.quantity + 1),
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