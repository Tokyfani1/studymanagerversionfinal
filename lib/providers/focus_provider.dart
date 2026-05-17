import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

class FocusState {
  final bool isActive;
  final bool isBreathing;
  final int distractions;
  final int focusMinutes;
  final DateTime? startTime;

  const FocusState({
    this.isActive = false,
    this.isBreathing = true,
    this.distractions = 0,
    this.focusMinutes = 0,
    this.startTime,
  });

  FocusState copyWith({
    bool? isActive,
    bool? isBreathing,
    int? distractions,
    int? focusMinutes,
    DateTime? startTime,
  }) {
    return FocusState(
      isActive: isActive ?? this.isActive,
      isBreathing: isBreathing ?? this.isBreathing,
      distractions: distractions ?? this.distractions,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      startTime: startTime ?? this.startTime,
    );
  }
}

class FocusNotifier extends StateNotifier<FocusState> {
  Timer? _distractionTimer;

  FocusNotifier() : super(const FocusState());

  void startFocus() {
    state = state.copyWith(
      isActive: true,
      isBreathing: false,
      startTime: DateTime.now(),
      distractions: 0,
      focusMinutes: 0,
    );
  }

  void stopFocus() {
    _distractionTimer?.cancel();
    
    if (state.startTime != null) {
      final minutes = DateTime.now().difference(state.startTime!).inMinutes;
      state = state.copyWith(
        isActive: false,
        focusMinutes: minutes,
      );
    } else {
      state = state.copyWith(isActive: false);
    }
  }

  void recordDistraction() {
    state = state.copyWith(
      distractions: state.distractions + 1,
    );

    // Auto-stop after 5 distractions
    if (state.distractions >= 5) {
      stopFocus();
    }
  }

  void toggleBreathing() {
    state = state.copyWith(isBreathing: !state.isBreathing);
  }

  @override
  void dispose() {
    _distractionTimer?.cancel();
    super.dispose();
  }
}

final focusProvider = StateNotifierProvider<FocusNotifier, FocusState>((ref) {
  return FocusNotifier();
});