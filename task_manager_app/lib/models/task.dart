// Define task priority levels
enum TaskPriority { low, medium, high }

// Model class representing a Task item
class Task {
  final String id;
  final String name;
  bool isCompleted;
  TaskPriority priority;

  Task({
    required this.id,
    required this.name,
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
  });

  // Create a Task instance from JSON
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      priority: TaskPriority.values[json['priority'] ?? 1],
    );
  }

  // Convert a Task instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isCompleted': isCompleted,
      'priority': priority.index,
    };
  }

  // Helper method for better UI display
  String get priorityLabel {
    switch (priority) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}