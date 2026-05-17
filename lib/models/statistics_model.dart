class StatisticsData {
  final int todayMinutes;
  final int completedTasks;
  final int totalTasks;
  final double weeklyProgress;
  final List<int> weeklyHours;
  final Map<String, int> subjectHours;
  final int streak;
  final double productivityScore;

  StatisticsData({
    this.todayMinutes = 0,
    this.completedTasks = 0,
    this.totalTasks = 0,
    this.weeklyProgress = 0,
    List<int>? weeklyHours,
    Map<String, int>? subjectHours,
    this.streak = 0,
    this.productivityScore = 0,
  })  : weeklyHours = weeklyHours ?? List.filled(7, 0),
        subjectHours = subjectHours ?? {};

  Map<String, dynamic> toMap() {
    return {
      'todayMinutes': todayMinutes,
      'completedTasks': completedTasks,
      'totalTasks': totalTasks,
      'weeklyProgress': weeklyProgress,
      'weeklyHours': weeklyHours,
      'subjectHours': subjectHours,
      'streak': streak,
      'productivityScore': productivityScore,
    };
  }

  factory StatisticsData.fromMap(Map<String, dynamic> map) {
    return StatisticsData(
      todayMinutes: map['todayMinutes'] ?? 0,
      completedTasks: map['completedTasks'] ?? 0,
      totalTasks: map['totalTasks'] ?? 0,
      weeklyProgress: (map['weeklyProgress'] ?? 0).toDouble(),
      weeklyHours: List<int>.from(map['weeklyHours'] ?? []),
      subjectHours: Map<String, int>.from(map['subjectHours'] ?? {}),
      streak: map['streak'] ?? 0,
      productivityScore: (map['productivityScore'] ?? 0).toDouble(),
    );
  }
}