import 'package:flutter/material.dart';

class SingleStickerFields extends StatelessWidget {
  final TextEditingController namecontroller;
  final void Function() onPressedWegOp;
  final DateTime selectedDate;
  final int quantity;
  final void Function(int) onQuantityChanged;
  
  const SingleStickerFields({
    super.key,
    required this.namecontroller,
    required this.onPressedWegOp,
    required this.selectedDate,
    required this.quantity,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: namecontroller,
          autofocus: true,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          enableInteractiveSelection: true,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: 'Productnaam...',
            hintStyle: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE0E0E0), 
            ),
          ),
        ),
        const Divider(color: Color(0xFFE0E0E0)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Weg op:"),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: onPressedWegOp,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(const Color(0xFFE0E0E0)),
                      foregroundColor: WidgetStateProperty.all(Colors.black87),
                      elevation: WidgetStateProperty.all(0),
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
                        ),
                      ),
                      splashFactory: NoSplash.splashFactory,
                      overlayColor: WidgetStateProperty.resolveWith<Color?>(
                        (Set<WidgetState> states) {
                          if (states.contains(WidgetState.hovered)) {
                            return Colors.transparent;
                          }
                          if (states.contains(WidgetState.pressed)) {
                            return const Color(0xFFF5F5F5);
                          }
                          return Colors.transparent;
                        },
                      ),
                    ),
                    child: SizedBox(
                      height: 36,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_month, size: 18, color: Color(0xFF757575)),
                          const SizedBox(width: 8),
                          Text(
                            "${selectedDate.day.toString().padLeft(2, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.year} ${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}",
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Aantal Stickers:"),
                const SizedBox(height: 8),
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
                          color: quantity > 1 ? Colors.red : const Color(0xFFE0E0E0),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: quantity > 1 ? () => onQuantityChanged(quantity - 1) : null,
                          icon: const Icon(Icons.remove, size: 20),
                          color: quantity > 1 ? Colors.white : const Color(0xFF9E9E9E),
                        ),
                      ),
                      Container(
                        width: 52,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: Colors.white),
                        child: Text(
                          '$quantity',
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
                          onPressed: () => onQuantityChanged(quantity + 1),
                          icon: const Icon(Icons.add, size: 20),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
