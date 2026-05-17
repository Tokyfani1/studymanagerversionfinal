import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/subject_model.dart';
import '../../models/task_model.dart';
import '../../providers/subject_provider.dart';
import '../../providers/task_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    final todayTasks = ref.watch(todayTasksProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(context),
            ),
            
            // Message de bienvenue si vide
            if (subjects.isEmpty && todayTasks.isEmpty)
              SliverToBoxAdapter(
                child: _buildEmptyState(context),
              )
            else ...[
              // Stats rapides
              SliverToBoxAdapter(
                child: _buildQuickStats(context, subjects, todayTasks),
              ),
              
              // Tâches du jour
              if (todayTasks.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildTodayTasks(context, todayTasks),
                ),
              
              // Matières
              if (subjects.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSubjects(context, subjects),
                ),
            ],
            
            // Actions rapides (toujours visible)
            SliverToBoxAdapter(
              child: _buildQuickActions(context),
            ),
            
            SliverToBoxAdapter(child: const SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuickAddTask(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter une tâche'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('EEEE d MMMM', 'fr_FR').format(DateTime.now()),
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Mon tableau de bord',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.school,
            size: 80,
            color: AppTheme.primaryColor.withOpacity(0.3),
          ),
          const SizedBox(height: 20),
          Text(
            'Bienvenue sur StudyMaster !',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Commencez par ajouter vos matières et vos tâches pour organiser vos études.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, List<Subject> subjects, List<Task> tasks) {
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final totalSubjects = subjects.length;
    final totalChapters = subjects.fold(0, (sum, s) => sum + s.chapters.length);
    final completedChapters = subjects.fold(0, (sum, s) => sum + s.chapters.where((c) => c.isCompleted).length);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '$completedTasks/${tasks.length}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tâches faites',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '$totalSubjects',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Matières',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '$completedChapters/$totalChapters',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFA726),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chapitres',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayTasks(BuildContext context, List<Task> tasks) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aujourd\'hui',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${tasks.where((t) => t.isCompleted).length}/${tasks.length}',
                style: TextStyle(
                  color: AppTheme.secondaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tasks.map((task) => _buildTaskTile(context, task)),
        ],
      ),
    );
  }

  Widget _buildTaskTile(BuildContext context, Task task) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: GestureDetector(
          onTap: () {
            ref.read(taskProvider.notifier).toggleTaskCompletion(task.id);
          },
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: task.isCompleted ? AppTheme.secondaryColor : Colors.grey.shade400,
                width: 2,
              ),
              color: task.isCompleted ? AppTheme.secondaryColor : Colors.transparent,
            ),
            child: task.isCompleted
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: task.subject != null ? Text(task.subject!) : null,
        trailing: task.priority == 'high'
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Urgent',
                  style: TextStyle(color: AppTheme.accentColor, fontSize: 11),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildSubjects(BuildContext context, List<Subject> subjects) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Matières',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return GlassCard(
                  margin: const EdgeInsets.only(right: 12),
                  onTap: () => context.go('/subjects'),
                  child: Container(
                    width: 150,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Color(subject.color).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.book, color: Color(subject.color)),
                        ),
                        const Spacer(),
                        Text(
                          subject.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: subject.progress / 100,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation(Color(subject.color)),
                          minHeight: 4,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${subject.progress}%',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                icon: Icons.timer,
                label: 'Pomodoro',
                color: AppTheme.primaryColor,
                onTap: () => context.go('/pomodoro'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                icon: Icons.book,
                label: 'Matières',
                color: AppTheme.secondaryColor,
                onTap: () => context.go('/subjects'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12), // ← AJOUTER
        Row(                        // ← AJOUTER
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                icon: Icons.psychology,
                label: 'Flashcards',
                color: const Color(0xFFFFA726),
                onTap: () => context.go('/leitner'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                icon: Icons.add_circle,
                label: 'Nouvelle carte',
                color: const Color(0xFF42A5F5),
                onTap: () => context.go('/create-flashcard'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  void _showQuickAddTask(BuildContext context) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle tâche'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Que devez-vous faire ?',
            prefixIcon: Icon(Icons.task_alt),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final task = Task(
                  id: const Uuid().v4(),
                  title: controller.text,
                  dueDate: DateTime.now(),
                  priority: TaskPriority.high,
                );
                ref.read(taskProvider.notifier).addTask(task);
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}