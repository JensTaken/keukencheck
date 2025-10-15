import 'package:keukencheck/classes/task.dart';

class TasksWithDayStatus {
  final List<Task> tasks;
  final bool isDayOpen;
  
  TasksWithDayStatus({required this.tasks, required this.isDayOpen});
}