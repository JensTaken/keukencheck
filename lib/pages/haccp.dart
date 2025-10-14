import 'package:flutter/material.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/widgets/haccp/tasks.dart';
import 'package:keukencheck/widgets/haccp/scroller.dart';

class Haccp extends StatefulWidget {
  final List<Task> tasks;
  final List<String> employees;
  const Haccp({super.key, required this.tasks, required this.employees});

  @override
  State<Haccp> createState() => _HaccpState();
}

class _HaccpState extends State<Haccp> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 380,
      width: double.infinity,
      child: Stack(
        children: [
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
            child: TaskScroller(tasks: widget.tasks, onTaskToggle: (index) {
            }, enable: false,)
          ),
            
            //navigate to taskpage
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TasksPage(
                  employees: widget.employees,
                  tasks: widget.tasks,
                
                ),)),)
        ],
      ),
    );
  }
}

