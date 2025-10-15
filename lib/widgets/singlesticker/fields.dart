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
            hintStyle: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.grey[300]!,
            ),
          ),
        ),
        Divider(color: Colors.grey[300]!),
        Text("Weg op:"),
        Padding(
          padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
          child: ElevatedButton(
            onPressed: onPressedWegOp,
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all(Colors.grey[300]!),
              foregroundColor: WidgetStateProperty.all(Colors.black87),
              elevation: WidgetStateProperty.all(0),
              padding: WidgetStateProperty.all(
                EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey[300]!, width: 1),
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
                  return Colors.grey[100];
                }
                return Colors.transparent;
              }),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_month, size: 18, color: Colors.grey[600]),
                SizedBox(width: 8),
                Text(
                  formatDutchDate(selectedDate, true),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
