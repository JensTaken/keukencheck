import 'package:flutter/material.dart';
import 'package:keukencheck/functions/dutch_dates.dart';

class SingleStickerFields extends StatelessWidget {
  final TextEditingController namecontroller;
  final void Function() onPressedWegOp;
  final DateTime selectedDate;
  const SingleStickerFields({
    super.key,
    required this.namecontroller,
    required this.onPressedWegOp,
    required this.selectedDate,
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
        const Text("Weg op:"),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
          child: ElevatedButton(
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
              overlayColor: WidgetStateProperty.resolveWith<Color?>((
                Set<WidgetState> states,
              ) {
                if (states.contains(WidgetState.hovered)) {
                  return Colors.transparent;
                }
                if (states.contains(WidgetState.pressed)) {
                  return const Color(0xFFF5F5F5); 
                }
                return Colors.transparent;
              }),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_month, size: 18, color: Color(0xFF757575)), 
                const SizedBox(width: 8),
                Text(
                  formatDutchDate(selectedDate, true),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
