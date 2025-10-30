import 'package:flutter/material.dart';
import '../models/task.dart';

/// A single task item tile with checkbox, priority dropdown, and delete action.
class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final ValueChanged<TaskPriority> onPriorityChanged;

  const TaskTile({
    Key? key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onPriorityChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = task.isCompleted
        ? theme.textTheme.bodyLarge?.copyWith(
            decoration: TextDecoration.lineThrough,
            color: theme.hintColor,
          )
        : theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          );

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggle(),
          activeColor: _priorityColor(task.priority),
        ),
        title: Text(task.name, style: textStyle),
        subtitle: Row(
          children: [
            const Text(
              'Priority: ',
              style: TextStyle(fontSize: 14),
            ),
            DropdownButton<TaskPriority>(
              value: task.priority,
              underline: const SizedBox.shrink(),
              items: TaskPriority.values.map((p) {
                return DropdownMenuItem(
                  value: p,
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: _priorityColor(p),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        _priorityLabel(p),
                        style: TextStyle(
                          color: _priorityColor(p),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (p) {
                if (p != null) onPriorityChanged(p);
              },
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete),
          color: Colors.red.shade400,
          tooltip: 'Delete Task',
          onPressed: onDelete,
        ),
      ),
    );
  }

  // Maps priority level to color for UI cues
  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return Colors.redAccent;
      case TaskPriority.medium:
        return Colors.amber;
      case TaskPriority.low:
        return Colors.green;
    }
  }

  // Text label for dropdown
  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }
}