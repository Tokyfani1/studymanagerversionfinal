import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});

class DashboardState {
  final bool isLoading;
  final int todayMinutes;
  final int completedTasks;
  final int totalTasks;
  final double weeklyProgress;

  const DashboardState({
    this.isLoading = true,
    this.todayMinutes = 0,
    this.completedTasks = 0,
    this.totalTasks = 0,
    this.weeklyProgress = 0,
  });

  DashboardState copyWith({
    bool? isLoading,
    int? todayMinutes,
    int? completedTasks,
    int? totalTasks,
    double? weeklyProgress,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      todayMinutes: todayMinutes ?? this.todayMinutes,
      completedTasks: completedTasks ?? this.completedTasks,
      totalTasks: totalTasks ?? this.totalTasks,
      weeklyProgress: weeklyProgress ?? this.weeklyProgress,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(const DashboardState()) {
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));
    state = state.copyWith(
      isLoading: false,
      todayMinutes: 145,
      completedTasks: 8,
      totalTasks: 12,
      weeklyProgress: 72,
    );
  }
}