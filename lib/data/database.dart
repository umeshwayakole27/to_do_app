import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class ToDoDatabase {
  List<Task> _toDoList = [];
  List<Task> _recycleBin = [];

  // Cache for performance
  List<Task>? _sortedTasksCache;
  bool _cacheInvalid = true;

  // reference our box
  final Box<Task> _tasksBox;
  final Box<Task> _recycleBinBox;

  ToDoDatabase._({
    required Box<Task> tasksBox,
    required Box<Task> recycleBinBox,
  }) : _tasksBox = tasksBox,
       _recycleBinBox = recycleBinBox;

  // Factory constructor for async initialization
  static Future<ToDoDatabase> create() async {
    final tasksBox = await Hive.openBox<Task>('tasks');
    final recycleBinBox = await Hive.openBox<Task>('recycle_bin');

    final database = ToDoDatabase._(
      tasksBox: tasksBox,
      recycleBinBox: recycleBinBox,
    );

    await database._loadData();
    return database;
  }

  // Getters with lazy loading
  List<Task> get toDoList {
    if (_cacheInvalid) {
      _sortedTasksCache = _getSortedTasks();
      _cacheInvalid = false;
    }
    return _sortedTasksCache!;
  }

  List<Task> get recycleBin => List.unmodifiable(_recycleBin);

  // Load data from Hive boxes
  Future<void> _loadData() async {
    try {
      _toDoList = _tasksBox.values.toList();
      _recycleBin = _recycleBinBox.values.toList();

      // Migrate old data format if needed
      await _migrateOldData();

      _invalidateCache();
    } catch (e) {
      // Handle migration or corruption
      print('Error loading data: $e');
      await _createInitialData();
    }
  }

  // Migrate from old List format to Task objects
  Future<void> _migrateOldData() async {
    final oldBox = await Hive.openBox('mybox');

    // Check for old data
    final oldTasks = oldBox.get("TODOLIST");
    final oldRecycleBin = oldBox.get("RECYCLEBIN");

    if (oldTasks != null && _toDoList.isEmpty) {
      for (var taskData in oldTasks) {
        if (taskData is List && taskData.length >= 2) {
          final task = Task.fromList(taskData);
          _toDoList.add(task);
          await _tasksBox.add(task);
        }
      }
    }

    if (oldRecycleBin != null && _recycleBin.isEmpty) {
      for (var taskData in oldRecycleBin) {
        if (taskData is List && taskData.length >= 2) {
          final task = Task.fromList(taskData);
          _recycleBin.add(task);
          await _recycleBinBox.add(task);
        }
      }
    }

    // Clean up old data after successful migration
    if (oldTasks != null || oldRecycleBin != null) {
      await oldBox.clear();
    }
  }

  Future<void> _createInitialData() async {
    _toDoList = [Task(title: "Make Tutorial"), Task(title: "Do Exercise")];
    _recycleBin = [];

    await _saveToHive();
  }

  // Optimized sorting with caching
  List<Task> _getSortedTasks() {
    final sorted = List<Task>.from(_toDoList);
    sorted.sort((a, b) {
      // Primary sort: completion status
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      // Secondary sort: priority (high to low)
      if (a.priority != b.priority) {
        return b.priority.compareTo(a.priority);
      }
      // Tertiary sort: creation date (newest first for incomplete)
      return a.isCompleted
          ? a.completedAt?.compareTo(b.completedAt ?? DateTime.now()) ?? 0
          : b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  void _invalidateCache() {
    _cacheInvalid = true;
  }

  // Batch operations for better performance
  Future<void> _saveToHive() async {
    await Future.wait([
      _tasksBox.clear().then((_) => _tasksBox.addAll(_toDoList)),
      _recycleBinBox.clear().then((_) => _recycleBinBox.addAll(_recycleBin)),
    ]);
  }

  // Add task with optimizations
  Future<void> addTask(String title, {int priority = 0}) async {
    if (title.trim().isEmpty) return;

    final task = Task(title: title.trim(), priority: priority);
    _toDoList.add(task);
    await _tasksBox.add(task);
    _invalidateCache();
  }

  // Toggle task completion
  Future<void> toggleTask(int index) async {
    if (index < 0 || index >= toDoList.length) return;

    final task = toDoList[index];
    task.isCompleted = !task.isCompleted;
    task.completedAt = task.isCompleted ? DateTime.now() : null;

    await task.save(); // Hive auto-save
    _invalidateCache();
  }

  // Move task to recycle bin with better performance
  Future<void> moveToRecycleBin(int index) async {
    if (index < 0 || index >= toDoList.length) return;

    final task = toDoList[index];
    _toDoList.remove(task);
    _recycleBin.add(task);

    await Future.wait([
      task.delete(), // Remove from tasks box
      _recycleBinBox.add(task), // Add to recycle bin
    ]);

    _invalidateCache();
  }

  // Restore from recycle bin
  Future<void> restoreFromRecycleBin(int index) async {
    if (index < 0 || index >= _recycleBin.length) return;

    final task = _recycleBin[index];
    _recycleBin.removeAt(index);
    _toDoList.add(task);

    await Future.wait([_recycleBinBox.deleteAt(index), _tasksBox.add(task)]);

    _invalidateCache();
  }

  // Permanently delete from recycle bin
  Future<void> permanentlyDelete(int index) async {
    if (index < 0 || index >= _recycleBin.length) return;

    _recycleBin.removeAt(index);
    await _recycleBinBox.deleteAt(index);
  }

  // Empty recycle bin efficiently
  Future<void> emptyRecycleBin() async {
    _recycleBin.clear();
    await _recycleBinBox.clear();
  }

  // Cleanup old completed tasks (storage optimization)
  Future<int> cleanupOldCompletedTasks({int daysOld = 30}) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    final tasksToRemove = _toDoList
        .where(
          (task) =>
              task.isCompleted &&
              task.completedAt != null &&
              task.completedAt!.isBefore(cutoffDate),
        )
        .toList();

    for (final task in tasksToRemove) {
      _toDoList.remove(task);
      await task.delete();
    }

    _invalidateCache();
    return tasksToRemove.length;
  }

  // Get statistics for analytics/optimization
  Map<String, dynamic> getStatistics() {
    return {
      'totalTasks': _toDoList.length,
      'completedTasks': _toDoList.where((t) => t.isCompleted).length,
      'pendingTasks': _toDoList.where((t) => !t.isCompleted).length,
      'recycleBinCount': _recycleBin.length,
      'highPriorityTasks': _toDoList
          .where((t) => t.priority == 2 && !t.isCompleted)
          .length,
    };
  }

  // Close database connections
  Future<void> dispose() async {
    await Future.wait([_tasksBox.close(), _recycleBinBox.close()]);
  }
}
