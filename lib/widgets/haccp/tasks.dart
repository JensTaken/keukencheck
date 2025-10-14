import 'package:flutter/material.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/widgets/print/employee_dropdown.dart';
import 'package:keukencheck/widgets/haccp/scroller.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({
    super.key,
    required this.tasks,
    required this.employees,
  });

  final List<Task> tasks;
  final List<String> employees;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  DateTime currentDate = DateTime.now();
  List<Task> filteredTasks = [];
  String? selectedEmployee;

  @override
  void initState() {
    super.initState();
    _filterTasks();
  }

  void _filterTasks() {
    final currentWeekday = currentDate.weekday;
    filteredTasks = widget.tasks.where((task) {
      return task.weekdays.contains(currentWeekday);
    }).toList();

    setState(() {});
  }

  void _toggleTask(int index) {
    final currentTask = filteredTasks[index];
    final newCompleted = !currentTask.completed;
    
    setState(() {
      filteredTasks[index] = currentTask.copyWith(
        completed: newCompleted,
        medewerker: newCompleted ? (selectedEmployee ?? '') : '',
      );
    });
    
    // TODO: Save task completion status to API
  }

  void _changeDate(int days) {
    setState(() {
      currentDate = currentDate.add(Duration(days: days));
    });
    _filterTasks();
  }

  void _goToToday() {
    setState(() {
      currentDate = DateTime.now();
    });
    _filterTasks();
  }



  String _formatDateTitle() {
    const dutchDays = [
      'Maandag', 'Dinsdag', 'Woensdag', 'Donderdag', 
      'Vrijdag', 'Zaterdag', 'Zondag'
    ];
    const dutchMonths = [
      'januari', 'februari', 'maart', 'april', 'mei', 'juni',
      'juli', 'augustus', 'september', 'oktober', 'november', 'december'
    ];
    
    final dayName = dutchDays[currentDate.weekday - 1];
    final day = currentDate.day;
    final month = dutchMonths[currentDate.month - 1];
    
    return '$dayName $day $month';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _formatDateTitle(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // Previous day button
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeDate(-1),
            tooltip: 'Vorige dag',
          ),
          // Today button
          TextButton(
            onPressed: _goToToday,
            child: const Text(
              'Vandaag',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Next day button
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeDate(1),
            tooltip: 'Volgende dag',
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black87,
      ),
      body: Column(
              children: [
                // Employee dropdown
                Container(
                  padding: const EdgeInsets.all(16),
                  child: EmployeeDropdown(
                    employee: selectedEmployee,
                    employees: widget.employees,
                    onChanged: (String? newEmployee) {
                      setState(() {
                        selectedEmployee = newEmployee;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: filteredTasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.task_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Geen taken voor deze dag',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : TaskScroller(
                        enable: true,
                          tasks: filteredTasks,
                          onTaskToggle: _toggleTask,
                        ),
                ),
              ],
            ),
    );
  }
}
