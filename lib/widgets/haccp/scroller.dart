import 'package:flutter/material.dart';
import 'package:keukencheck/classes/task.dart';

class TaskScroller extends StatelessWidget {
  const TaskScroller({
    super.key, 
    required this.tasks,
    required this.onTaskToggle,
    required this.enable
  });
  final bool enable;
  final List<Task> tasks;
  final Function(int index) onTaskToggle;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Center(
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
              'Geen taken beschikbaar',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: enable ? ScrollPhysics() : NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox positioned at top-left
                Padding(
                  padding: const EdgeInsets.only(top: 0, right: 12),
                  child: Checkbox(
                    value: task.completed,
                    onChanged: (_) => enable ? onTaskToggle(index) : null,
                    activeColor: Colors.green,
                  ),
                ),
                // Content column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          decoration: task.completed 
                              ? TextDecoration.lineThrough 
                              : TextDecoration.none,
                          color: task.completed 
                              ? Colors.grey[600] 
                              : Colors.black87,
                        ),
                      ),
                      if (task.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            task.description.replaceAll(r"\n", "\n"),
                            style: TextStyle(
                              fontSize: 14,
                              color: task.completed 
                                  ? Colors.grey[500] 
                                  : Colors.grey[700],
                            ),
                          ),
                        ),
                      if (task.medewerker.isNotEmpty && task.data["completedAt"] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${task.medewerker} op ${task.data["completedAt"].toString().split(" ").first} om ${task.data["completedAt"].toString().split(" ")[3]}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}