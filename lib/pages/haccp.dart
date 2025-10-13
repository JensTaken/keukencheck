import 'package:flutter/material.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/widgets/haccp/task_scroller.dart';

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
    return Container(
      height: 380,
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(20, 15, 20, 0),
      child: Stack(
        children: [
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child:  Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
              Text("HACCP", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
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
            child: TaskScroller(
                  employees: widget.employees,
                  tasks: widget.tasks,
                  preview: true,
                ),
          ),
            
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HaccpFullPage(
                  employees: widget.employees,
                  tasks: widget.tasks,
                ),)),)
        ],
      ),
    );
  }
}

class HaccpFullPage extends StatefulWidget {
  final List<Task> tasks;
  final List<String> employees;
  
  const HaccpFullPage({super.key, required this.tasks, required this.employees});

  @override
  State<HaccpFullPage> createState() => _HaccpFullPageState();
}

class _HaccpFullPageState extends State<HaccpFullPage> {
  final GlobalKey<TaskScrollerState> _taskScrollerKey = GlobalKey<TaskScrollerState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(),
        title: Text("HACCP Taken"),
        actions: [
          IconButton(
            onPressed: () => _taskScrollerKey.currentState?.goToPreviousDay(),
            icon: Icon(Icons.arrow_back_ios),
            tooltip: "Vorige dag",
          ),
          IconButton(
            onPressed: () => _taskScrollerKey.currentState?.goToToday(),
            icon: Icon(Icons.today),
            tooltip: "Vandaag",
          ),
          IconButton(
            onPressed: () => _taskScrollerKey.currentState?.goToNextDay(),
            icon: Icon(Icons.arrow_forward_ios),
            tooltip: "Volgende dag",
          ),
        ],
      ),
      body: TaskScroller(
        key: _taskScrollerKey,
        preview: false,
        employees: widget.employees,
        tasks: widget.tasks,
      ),
    );
  }
}
