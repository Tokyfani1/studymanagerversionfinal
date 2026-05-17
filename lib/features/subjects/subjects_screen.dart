import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/subject_model.dart';
import '../../providers/subject_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../leitner/leitner_review_screen.dart';
import '../leitner/create_flashcard_screen.dart';


class SubjectsScreen extends ConsumerStatefulWidget {
  const SubjectsScreen({super.key});

  @override
  ConsumerState<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends ConsumerState<SubjectsScreen> {
  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);

    return Scaffold(
      body: SafeArea(
        child: subjects.isEmpty
            ? _buildEmptyState()
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    floating: true,
                    title: Text(
                      'Mes matières',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    actions: [
                      Container(
                        margin: const EdgeInsets.only(right: 16),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.add, color: Colors.white),
                          onPressed: _showAddSubjectDialog,
                        ),
                      ),
                    ],
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildSubjectCard(subjects[index]),
                        childCount: subjects.length,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: const SizedBox(height: 100)),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            const Text(
              'Aucune matière',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Ajoutez vos matières pour commencer',
              style: TextStyle(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddSubjectDialog,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter une matière'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectCard(Subject subject) {
    final completedChapters = subject.chapters.where((c) => c.isCompleted).length;
    final totalPomodoros = subject.chapters.fold(0, (sum, c) => sum + c.completedPomodoros);
    
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      onTap: () => _showSubjectDetail(subject),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Color(subject.color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.book, color: Color(subject.color), size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _buildInfoChip(Icons.menu_book, '${subject.chapters.length} chap.'),
                          const SizedBox(width: 8),
                          _buildInfoChip(Icons.timer, '$totalPomodoros pomo.'),
                          const SizedBox(width: 8),
                          _buildInfoChip(Icons.straighten, 'Coeff. ${subject.coefficient}'),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '${subject.progress}%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(subject.color),
                      ),
                    ),
                    const Text('fait', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: subject.progress / 100,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(Color(subject.color)),
                minHeight: 10,
              ),
            ),
            if (subject.examDate != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.event, size: 16, color: AppTheme.accentColor),
                  const SizedBox(width: 6),
                  Text(
                    'Examen : ${DateFormat('d MMM yyyy', 'fr_FR').format(subject.examDate!)}',
                    style: const TextStyle(color: AppTheme.accentColor, fontSize: 13),
                  ),
                  const Spacer(),
                  Text(
                    'J-${subject.examDate!.difference(DateTime.now()).inDays}',
                    style: const TextStyle(
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  void _showAddSubjectDialog() {
    final nameController = TextEditingController();
    final coeffController = TextEditingController(text: '1.0');
    DateTime? examDate;
    int difficulty = 1;
    int priority = 1;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nouvelle matière'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la matière',
                    prefixIcon: Icon(Icons.book),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: coeffController,
                  decoration: const InputDecoration(
                    labelText: 'Coefficient',
                    prefixIcon: Icon(Icons.straighten),
                    hintText: 'Ex: 2.5',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _buildDifficultySelector(difficulty, (val) => setDialogState(() => difficulty = val)),
                const SizedBox(height: 16),
                _buildPrioritySelector(priority, (val) => setDialogState(() => priority = val)),
                const SizedBox(height: 16),
                _buildDateSelector(examDate, (date) => setDialogState(() => examDate = date)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  final colors = [0xFF6C63FF, 0xFF00BFA6, 0xFFFFA726, 0xFFFF6B6B, 0xFF42A5F5];
                  final subject = Subject(
                    id: const Uuid().v4(),
                    name: nameController.text,
                    difficulty: difficulty,
                    priority: priority,
                    coefficient: double.tryParse(coeffController.text) ?? 1.0,
                    color: colors[(difficulty - 1) % colors.length],
                    examDate: examDate,
                  );
                  ref.read(subjectProvider.notifier).addSubject(subject);
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultySelector(int current, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Difficulté', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(
          children: List.generate(5, (i) => GestureDetector(
            onTap: () => onChanged(i + 1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              child: Icon(
                i < current ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 32,
              ),
            ),
          )),
        ),
      ],
    );
  }

  Widget _buildPrioritySelector(int current, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Priorité', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(
          children: List.generate(5, (i) => GestureDetector(
            onTap: () => onChanged(i + 1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: i < current ? AppTheme.accentColor.withOpacity(0.2) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: i < current ? AppTheme.accentColor : Colors.grey.shade300,
                ),
              ),
              child: Text('${i + 1}'),
            ),
          )),
        ),
      ],
    );
  }

  Widget _buildDateSelector(DateTime? current, Function(DateTime?) onChanged) {
    return Row(
      children: [
        const Text('Date d\'examen :', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: current ?? DateTime.now().add(const Duration(days: 30)),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) onChanged(date);
            },
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(
              current != null 
                ? DateFormat('d MMM yyyy', 'fr_FR').format(current)
                : 'Choisir',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  void _showSubjectDetail(Subject subject) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SubjectDetailScreen(subject: subject),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ÉCRAN DE DÉTAIL D'UNE MATIÈRE
// ═══════════════════════════════════════════════════════════════

class SubjectDetailScreen extends ConsumerStatefulWidget {
  final Subject subject;
  
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  ConsumerState<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends ConsumerState<SubjectDetailScreen> {
  late Subject _subject;
  final _chapterController = TextEditingController();
  final _subChapterController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _subject = widget.subject;
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    _subject = subjects.firstWhere((s) => s.id == widget.subject.id, orElse: () => widget.subject);

    return Scaffold(
      appBar: AppBar(
        title: Text(_subject.name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Stats globales
          _buildGlobalStats(),
          const SizedBox(height: 20),
          
          // Barre de progression
          _buildProgressBar(),
          
          // ═══════════════════════════════════════════
          // BOUTON FLASHCARDS
          // ═══════════════════════════════════════════
          const SizedBox(height: 16),
          
          // Bouton Flashcards pour cette matière
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LeitnerReviewScreen(subjectId: _subject.id),
                  ),
                );
              },
              icon: const Icon(Icons.psychology),
              label: Text('Réviser les flashcards de ${_subject.name}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFA726),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Bouton Créer une flashcard
                    // Bouton Créer une flashcard
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                final subjectId = _subject.id; // Stocker dans une variable locale
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateFlashcardScreen(  // SANS const
                      preSelectedSubjectId: subjectId,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_circle),
              label: const Text('Créer une nouvelle flashcard'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
          
          // Chapitres
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Chapitres',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
                onPressed: () => _showAddChapterDialog(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          ..._subject.chapters.map((chapter) => _buildChapterCard(chapter)),
          
          // Notes rapides
          const SizedBox(height: 24),
          _buildNotesSection(),
          
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildGlobalStats() {
    final totalPomodoros = _subject.chapters.fold(0, (sum, c) => sum + c.completedPomodoros);
    final totalHours = _subject.chapters.fold(0, (sum, c) => sum + c.estimatedHours);
    final completedChapters = _subject.chapters.where((c) => c.isCompleted).length;
    
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(Icons.timer, '$totalPomodoros', 'Pomodoros'),
            _buildStatItem(Icons.hourglass_bottom, '${totalHours}h', 'Estimé'),
            _buildStatItem(Icons.check_circle, '$completedChapters/${_subject.chapters.length}', 'Chapitres'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Progression globale', style: TextStyle(fontWeight: FontWeight.w600)),
            Text(
              '${_subject.progress}%',
              style: TextStyle(
                color: Color(_subject.color),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _subject.progress / 100,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(Color(_subject.color)),
            minHeight: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildChapterCard(Chapter chapter) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        leading: GestureDetector(
          onTap: () {
            ref.read(subjectProvider.notifier).toggleChapterCompletion(
              _subject.id,
              chapter.id,
            );
            setState(() {});
          },
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: chapter.isCompleted ? AppTheme.secondaryColor : Colors.grey,
                width: 2,
              ),
              color: chapter.isCompleted ? AppTheme.secondaryColor : Colors.transparent,
            ),
            child: chapter.isCompleted
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        ),
        title: Text(
          chapter.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: chapter.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${chapter.subChapters.length} sous-chapitres • ${chapter.completedPomodoros}/${chapter.pomodoroSessions} pomodoros',
          style: const TextStyle(fontSize: 12),
        ),
        children: [
          // Sous-chapitres
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                ...chapter.subChapters.map((sub) => ListTile(
                  dense: true,
                  leading: Checkbox(
                    value: sub.isCompleted,
                    onChanged: (val) {
                      sub.isCompleted = val!;
                      ref.read(subjectProvider.notifier).updateSubject(_subject);
                      setState(() {});
                    },
                    activeColor: AppTheme.secondaryColor,
                  ),
                  title: Text(sub.name, style: const TextStyle(fontSize: 14)),
                )),
                TextButton.icon(
                  onPressed: () => _showAddSubChapterDialog(chapter),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajouter sous-chapitre'),
                ),
              ],
            ),
          ),
          
          // Pomodoro rapide
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(pomodoroProvider.notifier).setSessionType(25, true);
                      ref.read(pomodoroProvider.notifier).start();
                      chapter.completedPomodoros++;
                      chapter.pomodoroSessions = chapter.pomodoroSessions == 0 ? 1 : chapter.pomodoroSessions;
                      ref.read(subjectProvider.notifier).updateSubject(_subject);
                      setState(() {});
                      context.go('/pomodoro');
                    },
                    icon: const Icon(Icons.timer, size: 18),
                    label: const Text('Démarrer 25min'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(pomodoroProvider.notifier).setSessionType(50, true);
                      ref.read(pomodoroProvider.notifier).start();
                      chapter.completedPomodoros += 2;
                      chapter.pomodoroSessions = chapter.pomodoroSessions == 0 ? 2 : chapter.pomodoroSessions;
                      ref.read(subjectProvider.notifier).updateSubject(_subject);
                      setState(() {});
                      context.go('/pomodoro');
                    },
                    icon: const Icon(Icons.timer, size: 18),
                    label: const Text('Démarrer 50min'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Notes du chapitre
          if (chapter.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Notes :', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ...chapter.notes.map((note) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.note, size: 16, color: Colors.amber),
                        const SizedBox(width: 8),
                        Expanded(child: Text(note.content, style: const TextStyle(fontSize: 13))),
                        GestureDetector(
                          onTap: () {
                            chapter.notes.remove(note);
                            ref.read(subjectProvider.notifier).updateSubject(_subject);
                            setState(() {});
                          },
                          child: const Icon(Icons.close, size: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          
          // Ajouter une note
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: 'Ajouter une note...',
                prefixIcon: const Icon(Icons.note_add),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    if (_noteController.text.isNotEmpty) {
                      chapter.notes.add(Note(
                        id: const Uuid().v4(),
                        content: _noteController.text,
                      ));
                      ref.read(subjectProvider.notifier).updateSubject(_subject);
                      _noteController.clear();
                      setState(() {});
                    }
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    final allNotes = <Note>[];
    for (var chapter in _subject.chapters) {
      allNotes.addAll(chapter.notes);
    }
    
    if (allNotes.isEmpty) return const SizedBox();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Toutes les notes',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...allNotes.take(5).map((note) => ListTile(
          dense: true,
          leading: const Icon(Icons.note, color: Colors.amber),
          title: Text(note.content, style: const TextStyle(fontSize: 14)),
          subtitle: Text(
            DateFormat('d MMM à HH:mm', 'fr_FR').format(note.createdAt),
            style: const TextStyle(fontSize: 11),
          ),
        )),
      ],
    );
  }

  void _showAddChapterDialog() {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un chapitre'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nom du chapitre',
            hintText: 'Ex: Algèbre linéaire',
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
                ref.read(subjectProvider.notifier).addChapter(
                  _subject.id,
                  controller.text,
                );
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showAddSubChapterDialog(Chapter chapter) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un sous-chapitre'),
        content: TextField(
          controller: _subChapterController,
          decoration: const InputDecoration(labelText: 'Nom'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_subChapterController.text.isNotEmpty) {
                chapter.subChapters.add(SubChapter(
                  id: const Uuid().v4(),
                  name: _subChapterController.text,
                ));
                ref.read(subjectProvider.notifier).updateSubject(_subject);
                _subChapterController.clear();
                setState(() {});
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