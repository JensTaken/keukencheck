import 'package:flutter/material.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/classes/taskwithcompleted.dart';
import 'package:keukencheck/functions/fetchers.dart';
import 'package:keukencheck/widgets/haccp/tasks.dart';
import 'package:keukencheck/widgets/haccp/scroller.dart';
import 'package:keukencheck/functions/taskshandler.dart';

class Haccp extends StatefulWidget {
  final List<Task> tasks;
  final List<String> employees;
  const Haccp({super.key, required this.tasks, required this.employees});

  @override
  State<Haccp> createState() => _HaccpState();
}

class _HaccpState extends State<Haccp> {
  List<Task> displayTasks = [];
  bool isLoading = true;
  bool hasInternet = true;
  @override
  void initState() {
    super.initState();
    _loadTasksWithCompletedStatus();
  }

  Future<void> _loadTasksWithCompletedStatus() async {
    final currentDate = DateTime.now();
    final TasksWithDayStatus taskandstatus = await loadTasksWithCompletedStatus(widget.tasks, currentDate);
    hasInternet = await hasInternetConnection();
    setState(() {
      displayTasks = taskandstatus.tasks;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      width: double.infinity,
      child: Stack(
        children: hasInternet ? [ 
          
          Positioned(
            top: 10,
            left: 20,
            right: 20,
            child:  Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
              Text("Takenlijst", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
              Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10)
                ),
                child: Text("Bekijk taken", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),),
              )],),
            ),
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            bottom: 0,
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : TaskScroller(
                    tasks: displayTasks,
                    onTaskToggle: (index) {},
                    enable: false,
                  )
          ),
            
            
          GestureDetector(onTap: () async {
            if (!isLoading) {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => TasksPage(
                employees: widget.employees,
                tasks: widget.tasks,
              )));
              
              _loadTasksWithCompletedStatus();
            }
          },)
        ] : [
          
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!, width: 1),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.wifi_off_rounded,
                        size: 64,
                        color: Colors.orange[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Kon taken niet laden!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Herstart de app wanneer je weer online bent.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

