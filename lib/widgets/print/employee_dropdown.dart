import 'package:flutter/material.dart';

class EmployeeDropdown extends StatefulWidget {
  const EmployeeDropdown({
    super.key,
    required this.employee,
    required this.employees,
    required this.onChanged,
  });

  final String? employee;
  final List<String> employees;
  final Function(String?) onChanged;

  @override
  State<EmployeeDropdown> createState() => _EmployeeDropdownState();
}

class _EmployeeDropdownState extends State<EmployeeDropdown> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      child: DropdownButtonFormField<String>(
        initialValue: widget.employee,
        isExpanded: true,
        menuMaxHeight: 200,

        borderRadius: BorderRadius.circular(12),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5), 
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF9E9E9E), width: 2), 
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5), 
          ),
          filled: true,
          fillColor: Colors.white,
          hintText: 'Selecteer medewerker...',
          hintStyle: const TextStyle(
            fontSize: 16,
            color: Color(0xFF9E9E9E), 
            fontWeight: FontWeight.w400,
          ),
        ),

        items: [
          ...widget.employees.map((String employee) {
            return DropdownMenuItem<String>(
              value: employee,
              child: Text(
                employee,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            );
          }),
        ],
        onChanged: (String? newValue) {
          widget.onChanged(newValue);
        },
      ),
    );
  }
}
