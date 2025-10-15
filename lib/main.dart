import 'package:flutter/material.dart';
import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/functions/fetchers.dart';
import 'package:keukencheck/pages/bulk_stickers.dart';
import 'package:keukencheck/pages/haccp.dart';
import 'package:keukencheck/pages/single_sticker.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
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
            backgroundColor: Colors.grey[100],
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
  }
}

class Layout extends StatefulWidget {
  const Layout({super.key});

  @override
  State<Layout> createState() => _LayoutState();

}

class _LayoutState extends State<Layout> {

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  init() async {
    final List<String> employees = await fetchEmployees();
    print("Employees loaded!");
    final List<Product> products = await fetchProducts();
    print("Products loaded!");
    final List<Task> tasks = await fetchTasks();
    print("Tasks loaded!");

    return {
      "employees": employees,
      "products": products,
      "tasks": tasks
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              FutureBuilder(
                future: init(),
                builder: (context, snapshot) { 
                  if(snapshot.hasData) {
                    final data = snapshot.data as Map<String, dynamic>;
                    final employees = data["employees"] as List<String>;
                    final products = data["products"] as List<Product>;
                    final tasks = data["tasks"] as List<Task>;
                    return SingleChildScrollView(
                    child: constraints.maxWidth > 850 ?
                    Row(
                      children: [
                      SizedBox(
                      height: constraints.maxHeight,
                      width: constraints.maxWidth/2,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            SingleSticker(employees: employees),
                            Haccp(employees: employees, tasks: tasks,)
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: constraints.maxHeight,
                      width: constraints.maxWidth/2,
                      child: BulkStickers(
                        products: products,
                        employees: employees,
                        onRefresh: () async {
                          setState(() {
                          });
                        },
                      ),
                    )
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
                            onRefresh: () async {
                              setState(() {
                                
                              });
                            },
                          ),
                          ),
                        Haccp(tasks: tasks, employees: employees,),
                       
                      ]
                )
                );
                } else {
                  return Center(child: CircularProgressIndicator(color: Colors.black,));
                }
                
                
          })
          
            ),
      ));
  }
}