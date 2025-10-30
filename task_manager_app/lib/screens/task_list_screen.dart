import 'package:flutter/material.dart';
import '../models/task.dart'; // uses TaskPriority + isCompleted
import '../widgets/task_tile.dart';
import '../services/persistence_service.dart';

class TaskListScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const TaskListScreen({
    Key? key,
    required this.onToggleTheme,
  }) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _controller = TextEditingController();
  final PersistenceService _persistence = PersistenceService();

  List<Task> _tasks = [];
  TaskPriority _selectedPriority = TaskPriority.medium;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final loaded = await _persistence.loadTasks();
      setState(() {
        _tasks = loaded;
        _sortTasks();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveTasks() async {
    await _persistence.saveTasks(_tasks);
  }

  void _addTask(String name) {
    final text = name.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task name can’t be empty')),
      );
      return;
    }
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: text,
      priority: _selectedPriority,
    );

    setState(() {
      _tasks.add(newTask);
      _sortTasks();
    });
    _controller.clear();
    _saveTasks();
  }

  void _toggleTask(String id) {
    setState(() {
      final t = _tasks.firstWhere((task) => task.id == id);
      t.isCompleted = !t.isCompleted;
      _sortTasks();
    });
    _saveTasks();
  }

  void _deleteTask(String id) {
    Task? removed;
    int? removedIndex;

    setState(() {
      removedIndex = _tasks.indexWhere((t) => t.id == id);
      if (removedIndex != -1) {
        removed = _tasks.removeAt(removedIndex!);
      }
    });
    _saveTasks();

    if (removed != null && removedIndex != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted “${removed!.name}”'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                _tasks.insert(removedIndex!, removed!);
                _sortTasks();
              });
              _saveTasks();
            },
          ),
        ),
      );
    }
  }

  void _changePriority(String id, TaskPriority newPriority) {
    setState(() {
      final t = _tasks.firstWhere((task) => task.id == id);
      t.priority = newPriority;
      _sortTasks();
    });
    _saveTasks();
  }

  void _sortTasks() {
    // Incomplete first, then by priority (high→low), then by name
    _tasks.sort((a, b) {
      final byDone = (a.isCompleted ? 1 : 0).compareTo(b.isCompleted ? 1 : 0);
      if (byDone != 0) return byDone;
      final byPriority = b.priority.index.compareTo(a.priority.index);
      if (byPriority != 0) return byPriority;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  }

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.amber;
      case TaskPriority.high:
        return Colors.red;
    }
  }

  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.onToggleTheme,
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: Column(
        children: [
          // Add Task Section
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _addTask,
                    decoration: InputDecoration(
                      hintText: 'Add a new task…',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.add_task),
                      suffixIcon: (_controller.text.isEmpty)
                          ? null
                          : IconButton(
                              onPressed: () => _controller.clear(),
                              icon: const Icon(Icons.clear),
                              tooltip: 'Clear',
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<TaskPriority>(
                  value: _selectedPriority,
                  underline: const SizedBox.shrink(),
                  items: TaskPriority.values.map((p) {
                    return DropdownMenuItem(
                      value: p,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: _priorityColor(p),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(_priorityLabel(p)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (p) {
                    if (p != null) {
                      setState(() => _selectedPriority = p);
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _addTask(_controller.text),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),

          // List / Empty state
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadTasks,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _tasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inbox, size: 54, color: theme.hintColor),
                              const SizedBox(height: 8),
                              const Text(
                                'No tasks yet',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Add your first task above',
                                style: TextStyle(color: theme.hintColor),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 12),
                          itemCount: _tasks.length,
                          itemBuilder: (context, index) {
                            final t = _tasks[index];
                            return Dismissible(
                              key: ValueKey(t.id),
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              secondaryBackground: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              onDismissed: (_) => _deleteTask(t.id),
                              child: TaskTile(
                                task: t,
                                // Make sure your TaskTile uses:
                                // - task.isCompleted instead of task.done
                                // - TaskPriority instead of Priority
                                onToggle: () => _toggleTask(t.id),
                                onDelete: () => _deleteTask(t.id),
                                onPriorityChanged: (newP) => _changePriority(t.id, newP),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}