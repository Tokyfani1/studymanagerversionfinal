import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../database/local_database.dart';
import '../models/task_model.dart';
import '../providers/local_database_provider.dart';

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  final database = ref.watch(localDatabaseProvider);
  return TaskNotifier(database);
});

final todayTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(taskProvider);
  final today = DateTime.now();
  return tasks.where((task) {
    if (task.dueDate == null) return false;
    return task.dueDate!.year == today.year &&
        task.dueDate!.month == today.month &&
        task.dueDate!.day == today.day;
  }).toList();
});

class TaskNotifier extends StateNotifier<List<Task>> {
  final LocalDatabase _database;

  TaskNotifier(this._database) : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    final tasks = await _database.getAllTasks();
    state = tasks;
  }

  Future<void> addTask(Task task) async {
    await _database.insertTask(task);
    state = [...state, task];
  }

  Future<void> updateTask(Task task) async {
    await _database.updateTask(task);
    state = state.map((t) => t.id == task.id ? task : t).toList();
  }

  Future<void> deleteTask(String id) async {
    await _database.deleteTask(id);
    state = state.where((t) => t.id != id).toList();
  }

  Future<void> toggleTaskCompletion(String id) async {
    final task = state.firstWhere((t) => t.id == id);
    task.isCompleted = !task.isCompleted;
    await updateTask(task);
  }
}