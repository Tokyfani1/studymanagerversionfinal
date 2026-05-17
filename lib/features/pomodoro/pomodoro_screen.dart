import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/pomodoro_history_provider.dart';
import '../../providers/pomodoro_provider.dart';

class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key});

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _progressController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(minutes: 25),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pomodoroState = ref.watch(pomodoroProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculer la taille du timer selon l'espace disponible
            final timerSize = (constraints.maxHeight * 0.35).clamp(150.0, 300.0);
            
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Timer Display
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: pomodoroState.isRunning ? _pulseAnimation.value : 1.0,
                            child: Container(
                              width: timerSize,
                              height: timerSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppTheme.primaryGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withOpacity(0.3),
                                    blurRadius: 30,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CircularProgressIndicator(
                                    value: pomodoroState.isRunning ? 0.7 : 1.0,
                                    backgroundColor: Colors.white.withOpacity(0.2),
                                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                                    strokeWidth: 6,
                                  ),
                                  Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          pomodoroState.formattedTime,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: timerSize * 0.2,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: timerSize * 0.03),
                                        Text(
                                          pomodoroState.isBreak ? 'Pause ☕' : 'Focus 🎯',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: timerSize * 0.07,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      
                      // Session Info
                      // Session Info
                      GlassCard(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: _buildSessionInfo(
                                  icon: Icons.timer,
                                  label: 'Sessions',
                                  value: '${pomodoroState.completedSessions}',
                                ),
                              ),
                              Expanded(
                                child: _buildSessionInfo(
                                  icon: Icons.psychology,
                                  label: 'Focus\nScore',
                                  value: '${pomodoroState.focusScore}%',
                                ),
                              ),
                              Expanded(
                                child: _buildSessionInfo(
                                  icon: Icons.local_fire_department,
                                  label: 'Streak',
                                  value: '${pomodoroState.streak}j',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildControlButton(
                            icon: Icons.skip_previous,
                            onPressed: () {
                              ref.read(pomodoroProvider.notifier).reset();
                            },
                          ),
                          const SizedBox(width: 30),
                          GestureDetector(
                            onTap: () {
                              if (pomodoroState.isRunning) {
                                _progressController.stop();
                                ref.read(pomodoroProvider.notifier).pause();
                              } else {
                                _progressController.forward();
                                ref.read(pomodoroProvider.notifier).start();
                              }
                            },
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: pomodoroState.isRunning
                                    ? AppTheme.warningGradient
                                    : AppTheme.primaryGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: (pomodoroState.isRunning
                                            ? AppTheme.accentColor
                                            : AppTheme.primaryColor)
                                        .withOpacity(0.3),
                                    blurRadius: 15,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                pomodoroState.isRunning ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          ),
                          const SizedBox(width: 30),
                          _buildControlButton(
                            icon: Icons.skip_next,
                            onPressed: () {
                              ref.read(pomodoroProvider.notifier).nextSession();
                            },
                          ),
                        ],
                      ),
                      
                      // Session Type Selection
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildSessionTypeChip('Focus', 25, true),
                          _buildSessionTypeChip('Pause courte', 5, false),
                          _buildSessionTypeChip('Focus long', 50, true),
                          _buildSessionTypeChip('Pause longue', 15, false),
                        ],
                      ),
                      
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSessionInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 22), // Réduit de 28 à 22
        const SizedBox(height: 4), // Réduit de 8 à 4
        Text(
          value,
          style: const TextStyle(
            fontSize: 16, // Réduit de 20 à 16
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center, // Centre le texte multiligne
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 11, // Réduit de 12 à 11
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 28),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildSessionTypeChip(String label, int minutes, bool isFocus) {
    final isSelected = false; // À implémenter avec l'état
    
    return GestureDetector(
      onTap: () {
        ref.read(pomodoroProvider.notifier).startWithSubject(
        subjectName: 'Session focus', // ou la matière sélectionnée
        minutes: minutes,
      );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Theme.of(context).brightness == Brightness.light
              ? Colors.grey.shade100
              : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFocus ? Icons.psychology : Icons.coffee,
              size: 18,
              color: isSelected ? Colors.white : AppTheme.primaryColor,
            ),
            const SizedBox(width: 8),
            Text(
              '$label • ${minutes}min',
              style: TextStyle(
                color: isSelected ? Colors.white : null,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}