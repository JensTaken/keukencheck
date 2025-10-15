import 'package:flutter/material.dart';
import 'package:keukencheck/classes/task.dart';
import 'package:keukencheck/functions/dutch_dates.dart';
import 'package:keukencheck/widgets/print/employee_dropdown.dart';
import 'package:keukencheck/widgets/haccp/scroller.dart';
import 'package:keukencheck/functions/taskshandler.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key, required this.tasks, required this.employees});
  final List<Task> tasks;
  final List<String> employees;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  DateTime currentDate = DateTime.now();
  List<Task> loadedTasks = [];
  String? selectedEmployee;
  bool isOnline = true;
  bool isDayOpen = true;
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final taskandstatus = await loadTasksWithCompletedStatus(widget.tasks, currentDate);
    setState(() {
      loadedTasks = taskandstatus.isDayOpen ? taskandstatus.tasks : [];
      isDayOpen = taskandstatus.isDayOpen;
    });
  }

  void _toggleTask(int index) async {
    final currentTask = loadedTasks[index];
    final newCompleted = !currentTask.completed;
    
    if(newCompleted) {
      currentTask.data["completedAt"] = formatDutchDate(currentDate, true);
    
    final updatedTask = currentTask.copyWith(
      completed: newCompleted,
      medewerker: newCompleted ? (selectedEmployee ?? '') : '',
    );
    
    setState(() {
      loadedTasks[index] = updatedTask;
    });

    await saveAllCompletedTasks(currentDate, loadedTasks, context);}
  }

  void _changeDate(int days) async {
    setState(() {
      currentDate = currentDate.add(Duration(days: days));
    });
    await _loadTasks();
  }

  bool _areAllTasksCompleted() {
    return loadedTasks.isNotEmpty && loadedTasks.every((task) => task.completed);
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        forceMaterialTransparency: true,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        shadowColor: Colors.white,
        title: Text(
          "HACCP Takenlijst",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        elevation: 0.0,
        backgroundColor: Colors.white,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            width: double.infinity,
            height: 160,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatDutchDate(currentDate, false),
                      style: TextStyle(fontSize: 50),
                    ),
                    Spacer(),
                    IconButton(
                      onHover: null,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      icon: const Icon(Icons.chevron_left, size: 60),
                      onPressed: () => _changeDate(-1),
                    ),
                    IconButton(
                      onHover: null,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      icon: const Icon(Icons.chevron_right, size: 60),
                      onPressed: () => _changeDate(1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  flex: 7,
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
                SizedBox(width: 20,),
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDayOpen ? Colors.green[50] : Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDayOpen ? Colors.green[300]! : Colors.red[300]!,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isDayOpen ? Icons.lock_open : Icons.lock,
                              color: isDayOpen ? Colors.green[700] : Colors.red[700],
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isDayOpen ? 'Open' : 'Gesloten',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDayOpen ? Colors.green[700] : Colors.red[700],
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: isDayOpen,
                          onChanged: (bool value) async {
                            await switchOpenClose(currentDate);
                            setState(() {
                              isDayOpen = !isDayOpen;
                            });
                          },
                          activeColor: Colors.green,
                          inactiveThumbColor: Colors.red,
                          inactiveTrackColor: Colors.red[200],
                        ),
                      ],
                    ),
                  ),
                ),
               ],
            ),
          ),
          SizedBox(height: 20,),
          Expanded(
            child: isDayOpen ? loadedTasks.isEmpty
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
                    : _areAllTasksCompleted()
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_circle,
                                size: 80,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Alle taken voltooid!',
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Goed werk! Alle taken voor vandaag zijn afgerond.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                      : TaskScroller(
                        enable: true,
                        tasks: loadedTasks,
                        onTaskToggle: selectedEmployee != null ? _toggleTask : (index) {}
                      ) : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(Icons.lock, size: 64, color: Colors.grey[400],),
                          Center(child: Text("Deze dag is gesloten", style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500,),)),
                        ],
                      ),
              
          ),
        ],
      ),
    );
  }
}
