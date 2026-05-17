import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import 'pomodoro_history_provider.dart'; 
import '../core/services/notification_service.dart';

class PomodoroState {
  final String? currentSessionId;
  final bool isRunning;
  final bool isBreak;
  final int totalSeconds;
  final int remainingSeconds;
  final int completedSessions;
  final int focusScore;
  final int streak;
  final String formattedTime;
  final String? subjectName;
  final String? chapterName;

  const PomodoroState({
    this.currentSessionId,
    this.isRunning = false,
    this.isBreak = false,
    this.totalSeconds = 25 * 60,
    this.remainingSeconds = 25 * 60,
    this.completedSessions = 0,
    this.focusScore = 85,
    this.streak = 7,
    this.formattedTime = '25:00',
    this.subjectName,
    this.chapterName,
  });

  PomodoroState copyWith({
    String? currentSessionId,
    bool? isRunning,
    bool? isBreak,
    int? totalSeconds,
    int? remainingSeconds,
    int? completedSessions,
    int? focusScore,
    int? streak,
    String? formattedTime,
    String? subjectName,
    String? chapterName,
  }) {
    return PomodoroState(
      currentSessionId: currentSessionId ?? this.currentSessionId,
      isRunning: isRunning ?? this.isRunning,
      isBreak: isBreak ?? this.isBreak,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      completedSessions: completedSessions ?? this.completedSessions,
      focusScore: focusScore ?? this.focusScore,
      streak: streak ?? this.streak,
      formattedTime: formattedTime ?? this.formattedTime,
      subjectName: subjectName ?? this.subjectName,
      chapterName: chapterName ?? this.chapterName,
    );
  }
}

class PomodoroNotifier extends StateNotifier<PomodoroState> {
  Timer? _timer;
  final Ref _ref;

  PomodoroNotifier(this._ref) : super(const PomodoroState());

  Future<void> startWithSubject({
    String? subjectId,
    String? subjectName,
    String? chapterId,
    String? chapterName,
    int minutes = 25,
  }) async {
    // Démarrer une session dans l'historique
    final historyNotifier = _ref.read(pomodoroHistoryProvider.notifier);
    final session = await historyNotifier.startSession(
      subjectId: subjectId,
      subjectName: subjectName,
      chapterId: chapterId,
      chapterName: chapterName,
      durationMinutes: minutes,
    );

    state = state.copyWith(
      currentSessionId: session.id,
      isRunning: true,
      isBreak: false,
      totalSeconds: minutes * 60,
      remainingSeconds: minutes * 60,
      formattedTime: _formatTime(minutes * 60),
      subjectName: subjectName,
      chapterName: chapterName,
    );

    _startTimer();
  }

  void start() {
    state = state.copyWith(isRunning: true);
    _startTimer();
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void reset() {
    _timer?.cancel();
    
    // Annuler la session en cours dans l'historique
    if (state.currentSessionId != null) {
      _ref.read(pomodoroHistoryProvider.notifier).cancelSession(state.currentSessionId!);
    }
    
    state = state.copyWith(
      currentSessionId: null,
      isRunning: false,
      remainingSeconds: state.totalSeconds,
      formattedTime: _formatTime(state.totalSeconds),
      subjectName: null,
      chapterName: null,
    );
  }

  void nextSession() {
    _timer?.cancel();
    
    // Compléter la session en cours
    if (state.currentSessionId != null && !state.isBreak) {
      _ref.read(pomodoroHistoryProvider.notifier).completeSession(
        state.currentSessionId!,
        focusScore: state.focusScore,
      );
      
      // Notification de fin
      if (!kIsWeb) {
        NotificationService.showPomodoroEnd(id: DateTime.now().millisecondsSinceEpoch % 100000);
      }
    }
    
    final newIsBreak = !state.isBreak;
    final newMinutes = newIsBreak ? 5 : 25;
    final newCompleted = state.isBreak ? state.completedSessions : state.completedSessions + 1;
    
    state = state.copyWith(
      currentSessionId: null,
      isRunning: false,
      isBreak: newIsBreak,
      totalSeconds: newMinutes * 60,
      remainingSeconds: newMinutes * 60,
      formattedTime: _formatTime(newMinutes * 60),
      completedSessions: newCompleted,
      subjectName: null,
      chapterName: null,
    );
  }

  void setSessionType(int minutes, bool isFocus) {
    _timer?.cancel();
    state = state.copyWith(
      isRunning: false,
      isBreak: !isFocus,
      totalSeconds: minutes * 60,
      remainingSeconds: minutes * 60,
      formattedTime: _formatTime(minutes * 60),
    );
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(
          remainingSeconds: state.remainingSeconds - 1,
          formattedTime: _formatTime(state.remainingSeconds - 1),
        );
      } else {
        timer.cancel();
        nextSession();
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    
    // Sauvegarder la session en cours si elle existe
    if (state.currentSessionId != null && !state.isBreak && state.remainingSeconds < state.totalSeconds) {
      _ref.read(pomodoroHistoryProvider.notifier).completeSession(
        state.currentSessionId!,
        focusScore: state.focusScore,
      );
    }
    
    super.dispose();
  }
}

final pomodoroProvider = StateNotifierProvider<PomodoroNotifier, PomodoroState>((ref) {
  return PomodoroNotifier(ref);
});