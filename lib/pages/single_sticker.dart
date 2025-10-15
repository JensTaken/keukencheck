import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/widgets/print/select_and_print.dart';
import 'package:keukencheck/widgets/singlesticker/fields.dart';

class SingleSticker extends StatefulWidget {
  final List<String> employees;
  const SingleSticker({super.key, required this.employees});

  @override
  State<SingleSticker> createState() => _SingleStickerState();
}

class _SingleStickerState extends State<SingleSticker> {
  DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
  final TextEditingController namecontroller = TextEditingController();

  @override
  void initState() {
    super.initState();
    namecontroller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    namecontroller.dispose();
    super.dispose();
  }

  void resetAfterPrint() {
    setState(() {
      namecontroller.clear();
      selectedDate = DateTime.now().add(const Duration(days: 1));
    });
  }

  Future<void> selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (pickedDate != null) {
      if (!mounted) return;
      
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDate),
        builder: (BuildContext context, Widget? child) {
          return Theme(
            data: Theme.of(context).copyWith(
              timePickerTheme: TimePickerThemeData(
                backgroundColor: Colors.white,
                hourMinuteShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey[300]!, width: 2),
                ),
                dayPeriodBorderSide: BorderSide(color: Colors.grey[300]!, width: 2),
                dayPeriodColor: Colors.grey[50],
                dayPeriodTextColor: Colors.black87,
                hourMinuteColor: Colors.grey[50],
                hourMinuteTextColor: Colors.black87,
                dialHandColor: Colors.black87,
                dialBackgroundColor: Colors.grey[100],
                dialTextColor: Colors.black87,
                entryModeIconColor: Colors.black87,
                helpTextStyle: TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                hourMinuteTextStyle: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                dayPeriodTextStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            child: child!,
          );
        },
      );
      
      if (pickedTime != null) {
        final DateTime newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        
        setState(() {
          selectedDate = newDateTime;
        });
      } else {
        final DateTime newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          selectedDate.hour,
          selectedDate.minute,
        );
        
        setState(() {
          selectedDate = newDateTime;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      margin: EdgeInsets.fromLTRB(20, 15, 20, 0),
      child: Padding(
        padding: EdgeInsetsGeometry.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleStickerFields(
              namecontroller: namecontroller,
              onPressedWegOp: selectDate,
              selectedDate: selectedDate,
            ),
            SelectAndPrint(
              title: "Print Sticker",
              employees: widget.employees,
              products: [
                Product(
                  name: namecontroller.text,
                  days: selectedDate.difference(DateTime.now()).inDays,
                  categories: [Category.warm],
                ),
              ],
              onPrintCompleted: resetAfterPrint,
            ),
          ],
        ),
      ),
    );
  }
}
