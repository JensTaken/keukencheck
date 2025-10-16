import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/functions/fetchers.dart';
import 'package:keukencheck/pages/bulk_stickers.dart';
import 'package:keukencheck/pages/haccp.dart';
import 'package:keukencheck/pages/single_sticker.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keukencheck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          secondary: Colors.grey,
          surface: Colors.white,
          onSurface: Colors.black,
          outline: Colors.grey,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.black,
            backgroundColor: const Color(0xFFF5F5F5), 
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 24, color: Colors.black),
          bodyMedium: TextStyle(fontSize: 18, color: Colors.black),
          bodySmall: TextStyle(fontSize: 12, color: Colors.black),
        ),
      ),
      home: const Layout(),
    );
  }}

class Layout extends StatefulWidget {
  const Layout({super.key});

  @override
  State<Layout> createState() => _LayoutState();

}

class _LayoutState extends State<Layout> {
  
  late Future<Map<String, dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _initializeData();
  }

  Future<Map<String, dynamic>> _initializeData() async {
    try {
      
      final results = await Future.wait([
        fetchEmployees(),
        fetchProducts(),
        fetchTasks(),
      ]);

      print("All data loaded!");
      return {
        "employees": results[0] as List<String>,
        "products": results[1] as List<Product>,
        "tasks": results[2] as List<Task>,
      };
    } catch (e) {
      print("Error loading data: $e");
      
      return {
        "employees": <String>[],
        "products": <Product>[],
        "tasks": <Task>[],
      };
    }
  }

  
  void _refreshData() {
    setState(() {
      _dataFuture = _initializeData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: LayoutBuilder(
          builder: (context, constraints) => FutureBuilder<Map<String, dynamic>>(
            future: _dataFuture,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final data = snapshot.data!;
                final employees = data["employees"] as List<String>;
                final products = data["products"] as List<Product>;
                final tasks = data["tasks"] as List<Task>;
                return SingleChildScrollView(
                  child: constraints.maxWidth > 850
                      ? Row(
                          children: [
                            SizedBox(
                              height: constraints.maxHeight,
                              width: constraints.maxWidth / 2,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    SingleSticker(employees: employees),
                                    Haccp(employees: employees, tasks: tasks),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(
                              height: constraints.maxHeight,
                              width: constraints.maxWidth / 2,
                              child: BulkStickers(
                                products: products,
                                employees: employees,
                                onRefresh: _refreshData,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            SingleSticker(employees: employees),
                            SizedBox(
                              height: 600,
                              child: BulkStickers(
                                products: products,
                                employees: employees,
                                onRefresh: _refreshData,
                              ),
                            ),
                            Haccp(tasks: tasks, employees: employees),
                          ],
                        ),
                );
              } else if (snapshot.hasError) {
                return const Center(
                  child: Text('Error loading data'),
                );
              } else {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.black),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}