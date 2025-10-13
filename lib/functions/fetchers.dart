import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:keukencheck/classes/product.dart' show Product, Category;
import 'package:keukencheck/classes/task.dart';

Future<List<Product>> fetchProducts() {
  return FirebaseFirestore.instance.collection("v1").doc("products").get().then((doc) {
    if (!doc.exists || doc.data() == null) {
      return <Product>[];
    }

    final items = doc.data()!['items'] as List<dynamic>;
    List<Product> returnval = items
        .map((e) => _safeCreateProduct(e as Map<String, dynamic>))
        .where((product) => product != null)
        .cast<Product>()
        .toList();
    returnval.sort((a, b) => a.name.compareTo(b.name));
    return returnval;
    
  })
  .catchError((e) {
    return <Product>[];
  });
}

Product? _safeCreateProduct(Map<String, dynamic> json) {
  try {
    final validCategories = <Category>[];
    for (final categoryStr in json['categories']) {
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
    if (!json.containsKey('name') || json['name'] == null
        || !json.containsKey('days') || json['days'] == null
        || !json.containsKey('categories') || json['categories'] == null
        || json['name'] is! String || json['name'].trim().isEmpty
        || json['days'] is! int || json['days'] <= 0
        || json['categories'] is! List || json['categories'].isEmpty
        || validCategories.isEmpty
      ) {
      if (kDebugMode) {
        print("Product missing name field: $json");
      }
      return null;
      }
    // Create product with validated data
    return Product(
      name: json["name"].trim(),
      days: json["days"],
      categories: validCategories,
    );
  } catch (e) {
    if (kDebugMode) {
      print("Error creating product from JSON: $json, Error: $e");
    }
    return null;
  }
}

Future<List<String>> fetchEmployees() async{
  return await FirebaseFirestore.instance.collection("v1").doc("employees").get().then((doc) {
      if (!doc.exists || doc.data() == null) {
        return [] as List<String>;
      }

      final employees = (doc.data()!["employees"] as List<dynamic>)
          .map((e) => e.toString())
          .toList();
      return employees;
    }).catchError((e) {
          if (kDebugMode) {
      print("Error fetching employees: $e");
    }
    return [] as List<String>;
    });
  
}

Future<List<Task>> fetchTasks() async {
  return FirebaseFirestore.instance.collection("v1").doc("tasks").get().then((doc) {
    if (!doc.exists || doc.data() == null) {
      return <Task>[];
    }

    final items = doc.data()!['tasks'] as List<dynamic>;
    return items
        .map((e) => _safeCreateTask(e as Map<String, dynamic>))
        .where((task) => task != null)
        .cast<Task>()
        .toList();
  })
  .catchError((e) {
    return <Task>[];
  });
}

Task? _safeCreateTask(Map<String, dynamic> json) {
  try {
    if (!json.containsKey('title') || json['title'] == null ||
        !json.containsKey('description') || json['description'] == null ||
        !json.containsKey('weekdays') || json['weekdays'] == null ||
        json['title'] is! String || json['title'].trim().isEmpty ||
        json['description'] is! String ||
        json['weekdays'] is! List || json['weekdays'].isEmpty) {
      return null;
    }

    final weekdays = (json['weekdays'] as List).cast<int>();
    if (weekdays.any((day) => day < 1 || day > 7)) {
      return null;
    }

    return Task(
      title: json['title'].trim(),
      description: json['description'].trim(),
      weekdays: weekdays,
      completed: json['completed'] ?? false,
      medewerker: json['medewerker'] ?? '',
      data: json['data'] ?? {},
    );
  } catch (e) {
    return null;
  }
}
