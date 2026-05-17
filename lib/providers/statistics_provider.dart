import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/statistics_model.dart';
import '../database/local_database.dart';
import '../providers/local_database_provider.dart';

final statisticsProvider = StateNotifierProvider<StatisticsNotifier, StatisticsData>((ref) {
  final database = ref.watch(localDatabaseProvider);
  return StatisticsNotifier(database);
});

class StatisticsNotifier extends StateNotifier<StatisticsData> {
  final LocalDatabase _database;

  StatisticsNotifier(this._database) : super(StatisticsData()) {
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    final stats = await _database.getStatistics();
    state = stats;
  }

  Future<void> updateTodayMinutes(int minutes) async {
    state = StatisticsData(
      todayMinutes: state.todayMinutes + minutes,
      completedTasks: state.completedTasks,
      totalTasks: state.totalTasks,
      weeklyProgress: state.weeklyProgress,
      weeklyHours: state.weeklyHours,
      subjectHours: state.subjectHours,
      streak: state.streak,
      productivityScore: state.productivityScore,
    );
    await _database.updateStatistics(state);
  }

  Future<void> incrementCompletedTasks() async {
    state = StatisticsData(
      todayMinutes: state.todayMinutes,
      completedTasks: state.completedTasks + 1,
      totalTasks: state.totalTasks,
      weeklyProgress: state.weeklyProgress,
      weeklyHours: state.weeklyHours,
      subjectHours: state.subjectHours,
      streak: state.streak,
      productivityScore: state.productivityScore,
    );
    await _database.updateStatistics(state);
  }
}