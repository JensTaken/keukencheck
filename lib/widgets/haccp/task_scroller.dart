import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/widgets/employee_dropdown.dart';

class TaskScroller extends StatefulWidget {
  final List<Task> tasks;
  final List<String> employees;
  final bool preview;

  const TaskScroller({
    super.key,
    required this.tasks,
    required this.employees,
    required this.preview,
  });

  @override
  TaskScrollerState createState() => TaskScrollerState();
}

// Make the state class public so it can be accessed from other files
class TaskScrollerState extends State<TaskScroller> {
  List<Task> allTasks = [];
  List<Task> todayTasks = [];
  Map<String, dynamic> taskData = {};
  bool hasOverdueTasks = false;
  DateTime selectedDate = DateTime.now();
  String? selectedEmployee;
  bool isDayClosed = false;

  @override
  void initState() {
    super.initState();
    loadTasks();
    checkOverdueTasks();
  }

  Future<void> loadTasks() async {
    final tasks = widget.tasks;
    final weekday = selectedDate.weekday;
    final dateKey =
        "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";

    // Check if day is marked as closed
    try {
      final statusDoc = await FirebaseFirestore.instance
          .collection("v1")
          .doc("tasks")
          .collection("status")
          .doc(dateKey)
          .get();

      if (statusDoc.exists) {
        final statusData = statusDoc.data() as Map<String, dynamic>;
        isDayClosed = statusData['closed'] == true;
      } else {
        isDayClosed = false;
      }
    } catch (e) {
      isDayClosed = false;
    }

    setState(() {
      allTasks = tasks;
      todayTasks = tasks
          .where((task) => task.weekdays.contains(weekday))
          .toList();
      todayTasks.sort((a, b) => a.completed ? 1 : (b.completed ? -1 : 0));
    });
  }

  void changeDay(int dayOffset) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: dayOffset));
    });
    loadTasks();
  }

  void goToToday() {
    setState(() {
      selectedDate = DateTime.now();
    });
    loadTasks();
  }

  void goToPreviousDay() {
    changeDay(-1);
  }

  void goToNextDay() {
    changeDay(1);
  }

  String get formattedSelectedDate {
    return "${selectedDate.day.toString().padLeft(2, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.year}";
  }

  Future<void> toggleDayStatus() async {
    final dateKey =
        "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";

    try {
      await FirebaseFirestore.instance
          .collection("v1")
          .doc("tasks")
          .collection("status")
          .doc(dateKey)
          .set({
            'closed': !isDayClosed,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      setState(() {
        isDayClosed = !isDayClosed;
      });

      // Re-check overdue tasks as closing a day might clear the alert
      checkOverdueTasks();
    } catch (e) {
      print('Error toggling day status: $e');
    }
  }

  Future<void> checkOverdueTasks() async {
    bool hasOverdue = false;

    // Only check the previous 2 days
    for (int i = 1; i <= 2; i++) {
      final checkDate = DateTime.now().subtract(Duration(days: i));
      final dateKey =
          "${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}";

      try {
        // First check if the day was marked as closed
        final statusDoc = await FirebaseFirestore.instance
            .collection("v1")
            .doc("tasks")
            .collection("status")
            .doc(dateKey)
            .get();

        bool dayWasClosed = false;
        if (statusDoc.exists && statusDoc.data() != null) {
          dayWasClosed = statusDoc.data()!['closed'] == true;
        }

        // If day was closed, skip checking for overdue tasks
        if (dayWasClosed) {
          continue;
        }

        // Get required tasks for this day
        final requiredTasks = widget.tasks
            .where((task) => task.weekdays.contains(checkDate.weekday))
            .toList();

        // If no tasks required for this day, continue
        if (requiredTasks.isEmpty) {
          continue;
        }

        // Check if all required tasks were completed
        final doc = await FirebaseFirestore.instance
            .collection("v1")
            .doc("tasks")
            .collection("completed")
            .doc(dateKey)
            .get();

        if (!doc.exists) {
          // No completion document means no tasks completed
          hasOverdue = true;
          break;
        } else {
          final completedTasks = doc.data() as Map<String, dynamic>;

          // Check if all required tasks are completed
          for (final requiredTask in requiredTasks) {
            if (!completedTasks.containsKey(requiredTask.title)) {
              hasOverdue = true;
              break;
            }
          }
          if (hasOverdue) break;
        }
      } catch (e) {
        // Skip this day on error
        continue;
      }
    }

    setState(() {
      hasOverdueTasks = hasOverdue;
    });
  }

  Future<void> completeTask(
    Task task,
    Map<String, dynamic> additionalData,
  ) async {
    final today = DateTime.now();
    final dateKey =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    await FirebaseFirestore.instance
        .collection("v1")
        .doc("tasks")
        .collection("completed")
        .doc(dateKey)
        .set({
          task.title: {
            'completed': true,
            'medewerker': additionalData['medewerker'] ?? '',
            'completedAt': FieldValue.serverTimestamp(),
            'data': additionalData,
          },
        }, SetOptions(merge: true));

    setState(() {
      final index = todayTasks.indexWhere((t) => t.title == task.title);
      if (index != -1) {
        todayTasks[index] = task.copyWith(
          completed: true,
          medewerker: additionalData['medewerker'] ?? '',
        );
        todayTasks.sort((a, b) => a.completed ? 1 : (b.completed ? -1 : 0));
      }
    });
    checkOverdueTasks();
  }

  @override
  Widget build(BuildContext context) {
    return 
      Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
        child: Column(
        children: widget.preview
            ? [
                Expanded(
                  child: ListView.builder(
                    itemCount: todayTasks.length,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final task = todayTasks[index];
                      return TaskCard(
                        task: task,
                        employees: widget.employees,
                        selectedEmployee: selectedEmployee,
                        onComplete: (additionalData) =>
                            completeTask(task, additionalData),
                      );
                    },
                  ),
                ),
              ]
            : [
                if (hasOverdueTasks)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(8),
                    margin: EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      border: Border.all(color: Colors.red),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red, size: 16),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Onvoltooide taken!",
                            style: TextStyle(
                              color: Colors.red[800],
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
        
                Row(
                  children: [
                    Expanded(
                      child: EmployeeDropdown(
                        employee: selectedEmployee,
                        employees: widget.employees,
                        onChanged: (String? value) {
                          setState(() {
                            selectedEmployee = value;
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 12),
                    GestureDetector(
                      onTap: toggleDayStatus,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDayClosed ? Colors.red : Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isDayClosed ? "Gesloten" : "Open",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        
                SizedBox(height: 16),
        
                if (isDayClosed)
                  Expanded(
                    child: Center(
                      child: Text(
                        "Restaurant is gesloten - geen taken beschikbaar",
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: todayTasks.length,
                      itemBuilder: (context, index) {
                        final task = todayTasks[index];
                        return TaskCard(
                          task: task,
                          employees: widget.employees,
                          selectedEmployee: selectedEmployee,
                          onComplete: (additionalData) =>
                              completeTask(task, additionalData),
                        );
                      },
                    ),
                  ),
              ],
            ),
      );
  }
}

class TaskCard extends StatefulWidget {
  final Task task;
  final List<String> employees;
  final String? selectedEmployee;
  final Function(Map<String, dynamic>) onComplete;

  const TaskCard({
    super.key,
    required this.task,
    required this.employees,
    this.selectedEmployee,
    required this.onComplete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  String product = '';
  String startTemp = '';
  String temp2h = '';
  String temp5h = '';
  String fridge1 = '';
  String fridge2 = '';
  String fridge3 = '';

  bool get canComplete {
    if (widget.task.completed) return false;

    if (widget.selectedEmployee?.trim().isEmpty ?? true) return false;

    if (widget.task.title.contains("Terugkoelen")) {
      return product.trim().isNotEmpty &&
          startTemp.trim().isNotEmpty &&
          temp2h.trim().isNotEmpty &&
          temp5h.trim().isNotEmpty;
    }

    if (widget.task.title.contains("Fridgetemps")) {
      return fridge1.trim().isNotEmpty &&
          fridge2.trim().isNotEmpty &&
          fridge3.trim().isNotEmpty;
    }

    return true;
  }

  void completeTask() {
    if (!canComplete) return;

    Map<String, dynamic> data = {'medewerker': widget.selectedEmployee ?? ''};

    if (widget.task.title.contains("Terugkoelen")) {
      data['terugkoelen'] = {
        'product': product,
        'start': startTemp,
        '2u': temp2h,
        '5u': temp5h,
      };
    } else if (widget.task.title.contains("Fridgetemps")) {
      data['fridgetemps'] = {
        'fridge1': fridge1,
        'fridge2': fridge2,
        'fridge3': fridge3,
      };
    }

    widget.onComplete(data);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.task.completed ? Colors.green[50] : Colors.white,
        border: Border.all(
          color: widget.task.completed ? Colors.green : Colors.grey[300]!,
          width: widget.task.completed ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: canComplete ? completeTask : null,
            child: Container(
              margin: EdgeInsets.only(top: 4, right: 16),
              child: Icon(
                widget.task.completed
                    ? Icons.check_box
                    : Icons.check_box_outline_blank,
                color: widget.task.completed
                    ? Colors.green
                    : (canComplete ? Colors.black : Colors.grey),
                size: 24,
              ),
            ),
          ),
          Expanded(
            child: (widget.task.title.contains("Terugkoelen") || 
                    widget.task.title.contains("Fridgetemps")) && 
                    !widget.task.completed
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and description column
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.task.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: widget.task.completed
                                    ? Colors.green[800]
                                    : Colors.black,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              widget.task.description,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16),
                      // Fields in a row
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            if (widget.task.title.contains("Terugkoelen")) 
                              ..._buildTerugkoelenFields(),
                            if (widget.task.title.contains("Fridgetemps"))
                              ..._buildFridgeFields(),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.task.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: widget.task.completed
                              ? Colors.green[800]
                              : Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        widget.task.description,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTerugkoelenFields() {
    return [
      Row(
        children: [
          Flexible(
            flex: 2,
            child: SizedBox(
              height: 50,
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Product",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  isDense: true,
                ),
                onChanged: (value) => setState(() => product = value),
              ),
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            flex: 1,
            child: SizedBox(
              height: 50,
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Start °C",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => startTemp = value),
              ),
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            flex: 1,
            child: SizedBox(
              height: 50,
              child: TextField(
                decoration: InputDecoration(
                  labelText: "2u °C",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => temp2h = value),
              ),
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            flex: 1,
            child: SizedBox(
              height: 50,
              child: TextField(
                decoration: InputDecoration(
                  labelText: "5u °C",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => temp5h = value),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildFridgeFields() {
    return [
      Row(
        children: [
          Flexible(
            child: SizedBox(
              height: 50,
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Koelkast 1 °C",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => fridge1 = value),
              ),
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            child: SizedBox(
              height: 50,
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Koelkast 2 °C",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => fridge2 = value),
              ),
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            child: SizedBox(
              height: 50,
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Koelkast 3 °C",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => fridge3 = value),
              ),
            ),
          ),
        ],
      ),
    ];
  }
}
