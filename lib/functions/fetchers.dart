import 'package:flutter/foundation.dart' hide Category;
import 'package:keukencheck/classes/product.dart' show Product, Category;
import 'package:keukencheck/classes/task.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

final productid = "keukencheck-732e2";
final apiKey = "AIzaSyAPDhGrzdD4Ztetk-k0dQofpgRDrbQpSVU";

Future<List<Product>> fetchProducts() async {
  final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/products?key=$apiKey";

  try {
    final response = await http.get(Uri.parse(endpoint));
    
    if (response.statusCode != 200) {
      if (kDebugMode) {
        print("Failed to fetch products: ${response.statusCode} ${response.body}");
      }
      return <Product>[];
    }

    final Map<String, dynamic> data = json.decode(response.body);
    
    if (!data.containsKey('fields') || data['fields'] == null) {
      return <Product>[];
    }

    final fields = data['fields'] as Map<String, dynamic>;
    if (!fields.containsKey('items') || fields['items'] == null) {
      return <Product>[];
    }

    final items = fields['items']['arrayValue']['values'] as List<dynamic>;
    List<Product> returnval = items
        .map((e) => _safeCreateProduct(e['mapValue']['fields'] as Map<String, dynamic>))
        .where((product) => product != null)
        .cast<Product>()
        .toList();
    returnval.sort((a, b) => a.name.compareTo(b.name));
    return returnval;
  } catch (e) {
    if (kDebugMode) {
      print("Error fetching products: $e");
    }
    return <Product>[];
  }
}

Product? _safeCreateProduct(Map<String, dynamic> json) {
  try {
    // Extract values from Firebase REST API format
    final nameField = json['name']?['stringValue'];
    final daysField = json['days']?['integerValue'];
    final categoriesField = json['categories']?['arrayValue']?['values'];

    if (nameField == null || daysField == null || categoriesField == null) {
      if (kDebugMode) {
        print("Product missing required fields: $json");
      }
      return null;
    }

    final name = nameField as String;
    final days = int.tryParse(daysField.toString());
    final categoriesJson = categoriesField as List<dynamic>;

    if (name.trim().isEmpty || days == null || days <= 0 || categoriesJson.isEmpty) {
      if (kDebugMode) {
        print("Product has invalid values: $json");
      }
      return null;
    }

    final validCategories = <Category>[];
    for (final categoryItem in categoriesJson) {
      final categoryStr = categoryItem['stringValue'];
      if (categoryStr != null) {
        try {
          final category = Category.values.firstWhere(
            (cat) => cat.toString().toLowerCase().split('.').last == categoryStr.toString().toLowerCase(),
          );
          validCategories.add(category);
        } catch (e) {
          if (kDebugMode) {
            print("Product has invalid category '$categoryStr': $json");
          }
          return null;
        }
      }
    }

    if (validCategories.isEmpty) {
      if (kDebugMode) {
        print("Product has no valid categories: $json");
      }
      return null;
    }

    return Product(
      name: name.trim(),
      days: days,
      categories: validCategories,
    );
  } catch (e) {
    if (kDebugMode) {
      print("Error creating product from JSON: $json, Error: $e");
    }
    return null;
  }
}

Future<List<String>> fetchEmployees() async {
  final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/employees?key=$apiKey";

  try {
    final response = await http.get(Uri.parse(endpoint));
    
    if (response.statusCode != 200) {
      if (kDebugMode) {
        print("Failed to fetch employees: ${response.statusCode} ${response.body}");
      }
      return <String>[];
    }

    final Map<String, dynamic> data = json.decode(response.body);
    
    if (!data.containsKey('fields') || data['fields'] == null) {
      return <String>[];
    }

    final fields = data['fields'] as Map<String, dynamic>;
    if (!fields.containsKey('employees') || fields['employees'] == null) {
      return <String>[];
    }

    final employeesArray = fields['employees']['arrayValue']['values'] as List<dynamic>;
    final employees = employeesArray
        .map((e) => e['stringValue']?.toString() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();
    
    return employees;
  } catch (e) {
    if (kDebugMode) {
      print("Error fetching employees: $e");
    }
    return <String>[];
  }
}

Future<List<Task>> fetchTasks() async {
  final String endpoint = "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/tasks?key=$apiKey";

  try {
    final response = await http.get(Uri.parse(endpoint));
    
    if (response.statusCode != 200) {
      if (kDebugMode) {
        print("Failed to fetch tasks: ${response.statusCode} ${response.body}");
      }
      return <Task>[];
    }

    final Map<String, dynamic> data = json.decode(response.body);
    
    if (!data.containsKey('fields') || data['fields'] == null) {
      return <Task>[];
    }

    final fields = data['fields'] as Map<String, dynamic>;
    if (!fields.containsKey('tasks') || fields['tasks'] == null) {
      return <Task>[];
    }

    final tasksArray = fields['tasks']['arrayValue']['values'] as List<dynamic>;
    return tasksArray
        .map((e) => _safeCreateTask(e['mapValue']['fields'] as Map<String, dynamic>))
        .where((task) => task != null)
        .cast<Task>()
        .toList();
  } catch (e) {
    if (kDebugMode) {
      print("Error fetching tasks: $e");
    }
    return <Task>[];
  }
}

Task? _safeCreateTask(Map<String, dynamic> json) {
  try {
    // Extract values from Firebase REST API format
    final titleField = json['title']?['stringValue'];
    final descriptionField = json['description']?['stringValue'];
    final weekdaysField = json['weekdays']?['arrayValue']?['values'];
    final completedField = json['completed']?['booleanValue'];
    final medewerkerField = json['medewerker']?['stringValue'];
    final dataField = json['data']?['mapValue']?['fields'];

    if (titleField == null || descriptionField == null || weekdaysField == null) {
      return null;
    }

    final title = titleField as String;
    final description = descriptionField as String;
    final weekdaysJson = weekdaysField as List<dynamic>;

    if (title.trim().isEmpty || weekdaysJson.isEmpty) {
      return null;
    }

    final weekdays = <int>[];
    for (final dayItem in weekdaysJson) {
      final dayValue = dayItem['integerValue'];
      if (dayValue != null) {
        final day = int.tryParse(dayValue.toString());
        if (day != null && day >= 1 && day <= 7) {
          weekdays.add(day);
        }
      }
    }

    if (weekdays.isEmpty) {
      return null;
    }

    // Convert data field from Firebase format to Map<String, dynamic>
    final data = <String, dynamic>{};
    if (dataField != null) {
      final dataMap = dataField as Map<String, dynamic>;
      for (final entry in dataMap.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          if (value.containsKey('stringValue')) {
            data[entry.key] = value['stringValue'];
          } else if (value.containsKey('integerValue')) {
            data[entry.key] = int.tryParse(value['integerValue'].toString()) ?? 0;
          } else if (value.containsKey('booleanValue')) {
            data[entry.key] = value['booleanValue'] as bool;
          }
        }
      }
    }

    return Task(
      title: title.trim(),
      description: description.trim(),
      weekdays: weekdays,
      completed: completedField as bool? ?? false,
      medewerker: medewerkerField as String? ?? '',
      data: data,
    );
  } catch (e) {
    if (kDebugMode) {
      print("Error creating task from JSON: $json, Error: $e");
    }
    return null;
  }
}
