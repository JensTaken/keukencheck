import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/widgets/print/employee_dropdown.dart';
import 'package:keukencheck/widgets/print/print_button.dart';
import 'package:keukencheck/functions/printer.dart';

class SelectAndPrint extends StatefulWidget {
  final List<String> employees;
  final List<Product> products;
  final String title;
  final VoidCallback? onPrintCompleted;
  const SelectAndPrint({
    super.key,
    required this.employees,
    required this.products,
    required this.title,
    this.onPrintCompleted,
  });

  @override
  State<SelectAndPrint> createState() => _SelectAndPrintState();
}

class _SelectAndPrintState extends State<SelectAndPrint> {
  String? selectedEmployee;
  bool isLoading = false;

  void onEmployeeChanged(String? value) {
    setState(() {
      selectedEmployee = value;
    });
  }

  Future<void> handlePrint() async {
    if (selectedEmployee == null ||
        selectedEmployee!.isEmpty ||
        widget.products.isEmpty) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    final bool printSuccess = await printStickers(
      selectedEmployee!,
      widget.products,
    );
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      isLoading = false;
    });

    if (printSuccess) {
      setState(() {
        selectedEmployee = null;
      });
      if (widget.onPrintCompleted != null) {
        widget.onPrintCompleted!();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Printen mislukt...'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        EmployeeDropdown(
          employee: selectedEmployee,
          employees: widget.employees,
          onChanged: onEmployeeChanged,
        ),
        const SizedBox(height: 16),
        PrintButton(
          title: widget.title,
          employee: selectedEmployee,
          products: widget.products,
          isLoading: isLoading,
          onPrintPressed: handlePrint,
        ),
      ],
    );
  }
}
