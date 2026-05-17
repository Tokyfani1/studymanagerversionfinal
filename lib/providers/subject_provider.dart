import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/subject_model.dart';
import '../database/local_database.dart';
import '../providers/local_database_provider.dart';

final subjectProvider = StateNotifierProvider<SubjectNotifier, List<Subject>>((ref) {
  final database = ref.watch(localDatabaseProvider);
  return SubjectNotifier(database);
});

class SubjectNotifier extends StateNotifier<List<Subject>> {
  final LocalDatabase _database;

  SubjectNotifier(this._database) : super([]) {
    loadSubjects();
  }

  // Dans SubjectNotifier, ajoutez :
  Future<void> incrementPomodoro(String subjectId, String chapterId) async {
    final subject = state.firstWhere((s) => s.id == subjectId);
    final chapter = subject.chapters.firstWhere((c) => c.id == chapterId);
    chapter.completedPomodoros++;
    if (chapter.pomodoroSessions == 0) chapter.pomodoroSessions = 1;
    
    // Mettre à jour la progression
    _updateProgress(subject);
    await updateSubject(subject);
  }

  void _updateProgress(Subject subject) {
    if (subject.chapters.isEmpty) {
      subject.progress = 0;
      return;
    }
    
    double totalProgress = 0;
    for (var chapter in subject.chapters) {
      totalProgress += chapter.progress;
    }
    subject.progress = (totalProgress / subject.chapters.length * 100).round();
  }

  Future<void> loadSubjects() async {
    final subjects = await _database.getAllSubjects();
    state = subjects;
  }

  Future<void> addSubject(Subject subject) async {
    await _database.insertSubject(subject);
    state = [...state, subject];
  }

  Future<void> updateSubject(Subject subject) async {
    await _database.updateSubject(subject);
    state = state.map((s) => s.id == subject.id ? subject : s).toList();
  }

  Future<void> deleteSubject(String id) async {
    await _database.deleteSubject(id);
    state = state.where((s) => s.id != id).toList();
  }

  Future<void> addChapter(String subjectId, String chapterName) async {
    final subject = state.firstWhere((s) => s.id == subjectId);
    final chapter = Chapter(
      id: const Uuid().v4(),
      name: chapterName,
    );
    subject.chapters.add(chapter);
    await updateSubject(subject);
  }

  Future<void> toggleChapterCompletion(String subjectId, String chapterId) async {
    final subject = state.firstWhere((s) => s.id == subjectId);
    final chapter = subject.chapters.firstWhere((c) => c.id == chapterId);
    chapter.isCompleted = !chapter.isCompleted;
    chapter.completedAt = chapter.isCompleted ? DateTime.now() : null;
    
    final completedChapters = subject.chapters.where((c) => c.isCompleted).length;
    subject.progress = subject.chapters.isNotEmpty
        ? ((completedChapters / subject.chapters.length) * 100).round()
        : 0;
    
    await updateSubject(subject);
  }

  List<Subject> getUpcomingExams() {
    return state
        .where((s) => s.examDate != null && s.examDate!.isAfter(DateTime.now()))
        .toList()
      ..sort((a, b) => a.examDate!.compareTo(b.examDate!));
  }
}