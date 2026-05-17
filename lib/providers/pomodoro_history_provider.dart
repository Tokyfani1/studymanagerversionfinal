import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/pomodoro_session.dart';
import '../models/subject_model.dart';

class PomodoroHistoryNotifier extends StateNotifier<List<PomodoroSession>> {
  final Box _sessionsBox;

  PomodoroHistoryNotifier(this._sessionsBox) : super([]) {
    loadSessions();
  }

  void loadSessions() {
    final sessionsMap = _sessionsBox.toMap();
    state = sessionsMap.values
        .map((s) => PomodoroSession.fromMap(Map<String, dynamic>.from(s)))
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime)); // Plus récent d'abord
  }

  Future<PomodoroSession> startSession({
    String? subjectId,
    String? subjectName,
    String? chapterId,
    String? chapterName,
    int durationMinutes = 25,
    bool isBreak = false,
  }) async {
    final session = PomodoroSession(
      id: const Uuid().v4(),
      subjectId: subjectId,
      subjectName: subjectName,
      chapterId: chapterId,
      chapterName: chapterName,
      startTime: DateTime.now(),
      durationMinutes: durationMinutes,
      isBreak: isBreak,
    );
    
    await _sessionsBox.put(session.id, session.toMap());
    state = [session, ...state];
    return session;
  }

  Future<void> completeSession(String sessionId, {int focusScore = 85}) async {
    final index = state.indexWhere((s) => s.id == sessionId);
    if (index == -1) return;

    final session = state[index];
    final updatedSession = PomodoroSession(
      id: session.id,
      subjectId: session.subjectId,
      subjectName: session.subjectName,
      chapterId: session.chapterId,
      chapterName: session.chapterName,
      startTime: session.startTime,
      endTime: DateTime.now(),
      durationMinutes: session.durationMinutes,
      isCompleted: true,
      isBreak: session.isBreak,
      focusScore: focusScore,
    );

    await _sessionsBox.put(sessionId, updatedSession.toMap());
    state = state.map((s) => s.id == sessionId ? updatedSession : s).toList();
  }

  Future<void> cancelSession(String sessionId) async {
    await _sessionsBox.delete(sessionId);
    state = state.where((s) => s.id != sessionId).toList();
  }

  // Statistiques
  int getTotalStudyMinutes() {
    return state
        .where((s) => s.isCompleted && !s.isBreak)
        .fold(0, (sum, s) => sum + s.actualDuration.inMinutes);
  }

  int getTodayStudyMinutes() {
    final today = DateTime.now();
    return state
        .where((s) => 
          s.isCompleted && 
          !s.isBreak &&
          s.startTime.year == today.year &&
          s.startTime.month == today.month &&
          s.startTime.day == today.day)
        .fold(0, (sum, s) => sum + s.actualDuration.inMinutes);
  }

  int getWeeklyStudyMinutes() {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return state
        .where((s) => s.isCompleted && !s.isBreak && s.startTime.isAfter(weekAgo))
        .fold(0, (sum, s) => sum + s.actualDuration.inMinutes);
  }

  Map<String, int> getStudyTimeBySubject() {
    final Map<String, int> timeBySubject = {};
    for (var session in state.where((s) => s.isCompleted && !s.isBreak)) {
      final key = session.subjectName ?? 'Sans matière';
      timeBySubject[key] = (timeBySubject[key] ?? 0) + session.actualDuration.inMinutes;
    }
    return timeBySubject;
  }

  Map<String, int> getStudyTimeByDay() {
    final Map<String, int> timeByDay = {};
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    for (var session in state.where((s) => s.isCompleted && !s.isBreak && s.startTime.isAfter(weekAgo))) {
      final key = '${session.startTime.day}/${session.startTime.month}';
      timeByDay[key] = (timeByDay[key] ?? 0) + session.actualDuration.inMinutes;
    }
    return timeByDay;
  }

  int getCompletedSessions() {
    return state.where((s) => s.isCompleted && !s.isBreak).length;
  }

  int getStreak() {
    if (state.isEmpty) return 0;
    
    int streak = 0;
    DateTime currentDate = DateTime.now();
    
    while (true) {
      final hasSession = state.any((s) =>
        s.isCompleted &&
        !s.isBreak &&
        s.startTime.year == currentDate.year &&
        s.startTime.month == currentDate.month &&
        s.startTime.day == currentDate.day);
      
      if (hasSession) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    
    return streak;
  }

  double getAverageFocusScore() {
    final completedSessions = state.where((s) => s.isCompleted && !s.isBreak).toList();
    if (completedSessions.isEmpty) return 0;
    return completedSessions.fold(0, (sum, s) => sum + s.focusScore) / completedSessions.length;
  }
}

final pomodoroHistoryProvider = StateNotifierProvider<PomodoroHistoryNotifier, List<PomodoroSession>>((ref) {
  final box = Hive.box('pomodoro_sessions');
  return PomodoroHistoryNotifier(box);
});