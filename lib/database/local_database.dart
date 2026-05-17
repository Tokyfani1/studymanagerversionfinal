import 'package:hive_flutter/hive_flutter.dart';
import '../models/subject_model.dart';
import '../models/task_model.dart';
import '../models/statistics_model.dart';

class LocalDatabase {
  Box? _subjectsBox;
  Box? _tasksBox;
  Box? _statisticsBox;
  Box? _settingsBox;

  LocalDatabase() {
    _initBoxes();
  }

  void _initBoxes() {
    try {
      _subjectsBox = Hive.box('subjects');
      _tasksBox = Hive.box('tasks');
      _statisticsBox = Hive.box('statistics');
      _settingsBox = Hive.box('settings');
    } catch (e) {
      print('Error initializing boxes: $e');
    }
  }

  // Subjects
  List<Subject> getAllSubjects() {
    if (_subjectsBox == null) return [];
    final subjectsMap = _subjectsBox!.toMap();
    return subjectsMap.values
        .map((s) => Subject.fromMap(Map<String, dynamic>.from(s)))
        .toList();
  }

  Future<void> insertSubject(Subject subject) async {
    await _subjectsBox?.put(subject.id, subject.toMap());
  }

  Future<void> updateSubject(Subject subject) async {
    await _subjectsBox?.put(subject.id, subject.toMap());
  }

  Future<void> deleteSubject(String id) async {
    await _subjectsBox?.delete(id);
  }

  // Tasks
  List<Task> getAllTasks() {
    if (_tasksBox == null) return [];
    final tasksMap = _tasksBox!.toMap();
    return tasksMap.values
        .map((t) => Task.fromMap(Map<String, dynamic>.from(t)))
        .toList();
  }

  Future<void> insertTask(Task task) async {
    await _tasksBox?.put(task.id, task.toMap());
  }

  Future<void> updateTask(Task task) async {
    await _tasksBox?.put(task.id, task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _tasksBox?.delete(id);
  }

  // Statistics
  StatisticsData getStatistics() {
    if (_statisticsBox == null) return StatisticsData();
    final statsMap = _statisticsBox!.get('current');
    if (statsMap != null) {
      return StatisticsData.fromMap(Map<String, dynamic>.from(statsMap));
    }
    return StatisticsData();
  }

  Future<void> updateStatistics(StatisticsData statistics) async {
    await _statisticsBox?.put('current', statistics.toMap());
  }

  // Settings
  dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox?.get(key, defaultValue: defaultValue) ?? defaultValue;
  }

  Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox?.put(key, value);
  }
}