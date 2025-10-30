import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

/// Handles local persistence of tasks using SharedPreferences.
class PersistenceService {
  static const _storageKey = 'tasks_v1';

  /// Saves the given list of [tasks] to SharedPreferences as JSON.
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encodedTasks = tasks.map((task) => jsonEncode(task.toJson())).toList();
    await prefs.setStringList(_storageKey, encodedTasks);
  }

  /// Loads all saved tasks from SharedPreferences.
  /// Returns an empty list if nothing is saved.
  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = prefs.getStringList(_storageKey) ?? [];

    // Convert each JSON string back into a Task object
    return storedList.map((jsonStr) {
      try {
        return Task.fromJson(jsonDecode(jsonStr));
      } catch (_) {
        return Task(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: 'Invalid Task',
          isCompleted: false,
          priority: TaskPriority.low,
        );
      }
    }).toList();
  }

  /// Clears all stored tasks (useful for reset or testing).
  Future<void> clearTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}