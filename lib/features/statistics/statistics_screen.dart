import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/pomodoro_history_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/pomodoro_history_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(pomodoroHistoryProvider);
    final historyNotifier = ref.read(pomodoroHistoryProvider.notifier);
    final tasks = ref.watch(taskProvider);

    final totalMinutes = historyNotifier.getTotalStudyMinutes();
    final totalHours = (totalMinutes / 60).toStringAsFixed(1);
    final todayMinutes = historyNotifier.getTodayStudyMinutes();
    final completedSessions = historyNotifier.getCompletedSessions();
    final streak = historyNotifier.getStreak();
    final avgFocus = historyNotifier.getAverageFocusScore();
    final timeBySubject = historyNotifier.getStudyTimeBySubject();
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final totalTasks = tasks.length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Statistiques',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Stats principales
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.timer,
                        value: '${totalHours}h',
                        label: 'Total étudié',
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.local_fire_department,
                        value: '$streak j',
                        label: 'Série',
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(child: const SizedBox(height: 12)),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.check_circle,
                        value: '$completedSessions',
                        label: 'Pomodoros',
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.task_alt,
                        value: '$completedTasks/$totalTasks',
                        label: 'Tâches',
                        color: const Color(0xFFFFA726),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(child: const SizedBox(height: 20)),

            // Graphique par matière
            if (timeBySubject.isNotEmpty)
              SliverToBoxAdapter(
                child: _buildSubjectChart(timeBySubject)
                    .animate().fadeIn().slideX(),
              ),

            SliverToBoxAdapter(child: const SizedBox(height: 20)),

            // Historique récent
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Sessions récentes',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final session = history
                        .where((s) => s.isCompleted && !s.isBreak)
                        .toList()[index];
                    return _buildSessionCard(session)
                        .animate()
                        .fadeIn(duration: Duration(milliseconds: 400 + (index * 100)));
                  },
                  childCount: history.where((s) => s.isCompleted && !s.isBreak).length > 10
                      ? 10
                      : history.where((s) => s.isCompleted && !s.isBreak).length,
                ),
              ),
            ),

            SliverToBoxAdapter(child: const SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectChart(Map<String, int> timeBySubject) {
    final total = timeBySubject.values.fold(0, (a, b) => a + b);
    final colors = [0xFF6C63FF, 0xFF00BFA6, 0xFFFFA726, 0xFFFF6B6B, 0xFF42A5F5];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Temps par matière',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ...timeBySubject.entries.toList().asMap().entries.map((entry) {
                final index = entry.key;
                final subjectEntry = entry.value;
                final percentage = total > 0
                    ? (subjectEntry.value / total * 100).round()
                    : 0;
                final hours = (subjectEntry.value / 60).toStringAsFixed(1);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(subjectEntry.key, style: const TextStyle(fontWeight: FontWeight.w500)),
                          Text(
                            '${hours}h ($percentage%)',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation(
                            Color(colors[index % colors.length]),
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionCard(dynamic session) {
    final duration = session.actualDuration;
    final minutes = duration.inMinutes;
    final hours = (minutes / 60).toStringAsFixed(1);

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.timer, color: AppTheme.primaryColor, size: 20),
        ),
        title: Text(
          session.subjectName ?? 'Session d\'étude',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          '${session.startTime.day}/${session.startTime.month} - ${session.startTime.hour}h${session.startTime.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${hours}h',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              'Focus: ${session.focusScore}%',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}