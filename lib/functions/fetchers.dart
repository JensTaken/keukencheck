import 'package:keukencheck/classes/product.dart' show Product, Category;
import 'package:keukencheck/classes/task.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

final productid = "keukencheck-732e2";
final apiKey = "AIzaSyAPDhGrzdD4Ztetk-k0dQofpgRDrbQpSVU";

const String _productsKey = 'cached_products';
const String _employeesKey = 'cached_employees';

Future<void> _saveToCache(String key, String data) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(key, data);

}

Future<String?> _loadFromCache(String key) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  } catch (e) {
    return null;
  }
}

Future<bool> hasInternetConnection() async {
  try {
    final response = await http
        .get(
          Uri.parse('https://www.google.com'),
          headers: {'User-Agent': 'Flutter'},
        )
        .timeout(const Duration(seconds: 5));
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}

Future<List<Product>> fetchProducts() async {
  final String endpoint =
      "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/products?key=$apiKey";

  final hasInternet = await hasInternetConnection();

  if (!hasInternet) {
    return productsFromCache();
  }

  try {
    final response = await http
        .get(Uri.parse(endpoint))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      final cachedData = await _loadFromCache(
        _productsKey,
      );
      if (cachedData != null) {
        final Map<String, dynamic> data = json.decode(cachedData);
        final fields = data['fields'] as Map<String, dynamic>;
        final items = fields['items']['arrayValue']['values'] as List<dynamic>;
        List<Product> returnval = items
            .map((e) {
              final fields = e['mapValue']?['fields'] as Map<String, dynamic>?;
              if (fields == null) return null;
              
              final name = fields['name']?['stringValue'] as String?;
              final days = int.tryParse(fields['days']?['integerValue']?.toString() ?? '');
              final categoriesJson = fields['categories']?['arrayValue']?['values'] as List<dynamic>?;
              
              if (name == null || days == null || categoriesJson == null || name.trim().isEmpty) return null;
              
              final validCategories = <Category>[];
              for (final categoryItem in categoriesJson) {
                final categoryStr = categoryItem['stringValue'] as String?;
                if (categoryStr != null) {
                  try {
                    final category = Category.values.firstWhere(
                      (cat) => cat.toString().toLowerCase().split('.').last == categoryStr.toLowerCase(),
                    );
                    validCategories.add(category);
                  } catch (e) {
                    return null;
                  }
                }
              }
              
              if (validCategories.isEmpty) return null;
              
              return Product(name: name.trim(), days: days, categories: validCategories);
            })
            .where((product) => product != null)
            .cast<Product>()
            .toList();
        returnval.sort((a, b) => a.name.compareTo(b.name));
        return returnval;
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

    await _saveToCache(_productsKey, response.body);

    final items = fields['items']['arrayValue']['values'] as List<dynamic>;
    List<Product> returnval = items
        .map((e) {
          final fields = e['mapValue']?['fields'] as Map<String, dynamic>?;
          if (fields == null) return null;
          
          final name = fields['name']?['stringValue'] as String?;
          final days = int.tryParse(fields['days']?['integerValue']?.toString() ?? '');
          final categoriesJson = fields['categories']?['arrayValue']?['values'] as List<dynamic>?;
          
          if (name == null || days == null || categoriesJson == null || name.trim().isEmpty) return null;
          
          final validCategories = <Category>[];
          for (final categoryItem in categoriesJson) {
            final categoryStr = categoryItem['stringValue'] as String?;
            if (categoryStr != null) {
              try {
                final category = Category.values.firstWhere(
                  (cat) => cat.toString().toLowerCase().split('.').last == categoryStr.toLowerCase(),
                );
                validCategories.add(category);
              } catch (e) {
                return null;
              }
            }
          }
          
          if (validCategories.isEmpty) return null;
          
          return Product(name: name.trim(), days: days, categories: validCategories);
        })
        .where((product) => product != null)
        .cast<Product>()
        .toList();
    returnval.sort((a, b) => a.name.compareTo(b.name));
    print(returnval.length);
    return returnval;
  } catch (e) {
    return productsFromCache();
  }
}

Future<List<String>> fetchEmployees() async {
  final String endpoint =
      "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/employees?key=$apiKey";

  final hasInternet = await hasInternetConnection();

  if (!hasInternet) {
    return employeesFromCache();
  }

  try {
    final response = await http
        .get(Uri.parse(endpoint))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      final cachedData = await _loadFromCache(
        _employeesKey,
      );
      if (cachedData != null) {
        final Map<String, dynamic> data = json.decode(cachedData);
        final fields = data['fields'] as Map<String, dynamic>;
        final employeesArray =
            fields['employees']['arrayValue']['values'] as List<dynamic>;
        final employees = employeesArray
            .map((e) => e['stringValue']?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();

        return employees;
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

    await _saveToCache(_employeesKey, response.body);

    final employeesArray =
        fields['employees']['arrayValue']['values'] as List<dynamic>;
    final employees = employeesArray
        .map((e) => e['stringValue']?.toString() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();

    return employees;
  } catch (e) {
    return employeesFromCache();
  }
}

Future<List<Task>> fetchTasks() async {
  final String endpoint =
      "https://firestore.googleapis.com/v1/projects/$productid/databases/(default)/documents/v1/tasks?key=$apiKey";

  final hasInternet = await hasInternetConnection();
  print(hasInternet);
  if(!hasInternet) {
    print("here!");
    return <Task>[];
  }

  try {
    final response = await http
        .get(Uri.parse(endpoint))
        .timeout(const Duration(seconds: 10));

    final Map<String, dynamic> data = json.decode(response.body);

    if (!data.containsKey('fields') || data['fields'] == null) {
      return <Task>[];
    }

    final fields = data['fields'] as Map<String, dynamic>;
    if (!fields.containsKey('tasks') || fields['tasks'] == null) {
      return <Task>[];
    }
    final tasksArray = fields['tasks']['arrayValue']['values'] as List<dynamic>;
    final tasks = tasksArray
        .map((e) {
          final fields = e['mapValue']?['fields'] as Map<String, dynamic>?;
          if (fields == null) return null;
          
          final title = fields['title']?['stringValue'] as String?;
          final description = fields['description']?['stringValue'] as String?;
          final weekdaysJson = fields['weekdays']?['arrayValue']?['values'] as List<dynamic>?;
          
          if (title == null || description == null || weekdaysJson == null || title.trim().isEmpty) return null;
          
          final weekdays = <int>[];
          for (final dayItem in weekdaysJson) {
            final day = int.tryParse(dayItem['integerValue']?.toString() ?? '');
            if (day != null && day >= 1 && day <= 7) {
              weekdays.add(day);
            }
          }
          
          if (weekdays.isEmpty) return null;
          
          final data = <String, dynamic>{};
          final dataField = fields['data']?['mapValue']?['fields'] as Map<String, dynamic>?;
          if (dataField != null) {
            for (final entry in dataField.entries) {
              final value = entry.value as Map<String, dynamic>?;
              if (value != null) {
                if (value.containsKey('stringValue')) {
                  data[entry.key] = value['stringValue'];
                } else if (value.containsKey('integerValue')) {
                  data[entry.key] = int.tryParse(value['integerValue']?.toString() ?? '') ?? 0;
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
            completed: fields['completed']?['booleanValue'] as bool? ?? false,
            medewerker: fields['medewerker']?['stringValue'] as String? ?? '',
            data: data,
          );
        })
        .where((task) => task != null)
        .cast<Task>()
        .toList();

    tasks.sort((a, b) => a.title.compareTo(b.title));

    return tasks;
  } catch (e) {
    return <Task>[];
  }
}

Future<List<String>> employeesFromCache() async{
   final cachedData = await _loadFromCache(
      _employeesKey,
    );
    if (cachedData != null) {
      try {
        final Map<String, dynamic> data = json.decode(cachedData);
        final fields = data['fields'] as Map<String, dynamic>;
        final employeesArray =
            fields['employees']['arrayValue']['values'] as List<dynamic>;
        final employees = employeesArray
            .map((e) => e['stringValue']?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();

        return employees;
      } catch (cacheError) {}
    }
    return ["Standaard"];
}

Future<List<Product>> productsFromCache() async {
    final cachedData = await _loadFromCache(_productsKey);
    if (cachedData != null) {
      try {
        final Map<String, dynamic> data = json.decode(cachedData);
        if (data.containsKey('fields') && data['fields'] != null) {
          final fields = data['fields'] as Map<String, dynamic>;
          if (fields.containsKey('items') && fields['items'] != null) {
            final items =
                fields['items']['arrayValue']['values'] as List<dynamic>;
            List<Product> returnval = items
                .map((e) {
                  final fields = e['mapValue']?['fields'] as Map<String, dynamic>?;
                  if (fields == null) return null;
                  
                  final name = fields['name']?['stringValue'] as String?;
                  final days = int.tryParse(fields['days']?['integerValue']?.toString() ?? '');
                  final categoriesJson = fields['categories']?['arrayValue']?['values'] as List<dynamic>?;
                  
                  if (name == null || days == null || categoriesJson == null || name.trim().isEmpty) return null;
                  
                  final validCategories = <Category>[];
                  for (final categoryItem in categoriesJson) {
                    final categoryStr = categoryItem['stringValue'] as String?;
                    if (categoryStr != null) {
                      try {
                        final category = Category.values.firstWhere(
                          (cat) => cat.toString().toLowerCase().split('.').last == categoryStr.toLowerCase(),
                        );
                        validCategories.add(category);
                      } catch (e) {
                        return null;
                      }
                    }
                  }
                  if (validCategories.isEmpty) return null;
                  
                  return Product(name: name.trim(), days: days, categories: validCategories);
                })
                .where((product) => product != null)
                .cast<Product>()
                .toList();
            returnval.sort((a, b) => a.name.compareTo(b.name));

            return returnval;
          }
        }
      } catch (e) {
        return <Product>[];
      }
    } else {
      return <Product>[];
    }
    return <Product>[]; 
}