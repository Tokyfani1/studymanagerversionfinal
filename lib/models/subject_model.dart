class Subject {
  final String id;
  String name;
  int color;
  int difficulty;
  int priority;
  int progress;
  double coefficient;
  DateTime? examDate;
  List<Chapter> chapters;
  DateTime createdAt;
  DateTime updatedAt;

  Subject({
    required this.id,
    required this.name,
    this.color = 0xFF6C63FF,
    this.difficulty = 1,
    this.priority = 1,
    this.progress = 0,
    this.coefficient = 1.0,
    this.examDate,
    List<Chapter>? chapters,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : chapters = chapters ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'difficulty': difficulty,
      'priority': priority,
      'progress': progress,
      'coefficient': coefficient,
      'examDate': examDate?.toIso8601String(),
      'chapters': chapters.map((c) => c.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'],
      name: map['name'],
      color: map['color'],
      difficulty: map['difficulty'],
      priority: map['priority'],
      progress: map['progress'],
      coefficient: map['coefficient']?.toDouble() ?? 1.0,
      examDate: map['examDate'] != null ? DateTime.parse(map['examDate']) : null,
      chapters: (map['chapters'] as List?)
          ?.map((c) => Chapter.fromMap(Map<String, dynamic>.from(c)))
          .toList() ?? [],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }
}

class Chapter {
  final String id;
  String name;
  bool isCompleted;
  int estimatedHours;
  int pomodoroSessions;
  int completedPomodoros;
  List<SubChapter> subChapters;
  List<Note> notes;
  DateTime? completedAt;

  Chapter({
    required this.id,
    required this.name,
    this.isCompleted = false,
    this.estimatedHours = 2,
    this.pomodoroSessions = 0,
    this.completedPomodoros = 0,
    List<SubChapter>? subChapters,
    List<Note>? notes,
    this.completedAt,
  })  : subChapters = subChapters ?? [],
        notes = notes ?? [];

  double get progress {
    if (subChapters.isEmpty) {
      return isCompleted ? 1.0 : (completedPomodoros / (pomodoroSessions == 0 ? 1 : pomodoroSessions));
    }
    final completed = subChapters.where((s) => s.isCompleted).length;
    return completed / subChapters.length;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isCompleted': isCompleted,
      'estimatedHours': estimatedHours,
      'pomodoroSessions': pomodoroSessions,
      'completedPomodoros': completedPomodoros,
      'subChapters': subChapters.map((s) => s.toMap()).toList(),
      'notes': notes.map((n) => n.toMap()).toList(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      id: map['id'],
      name: map['name'],
      isCompleted: map['isCompleted'] ?? false,
      estimatedHours: map['estimatedHours'] ?? 2,
      pomodoroSessions: map['pomodoroSessions'] ?? 0,
      completedPomodoros: map['completedPomodoros'] ?? 0,
      subChapters: (map['subChapters'] as List?)
          ?.map((s) => SubChapter.fromMap(Map<String, dynamic>.from(s)))
          .toList() ?? [],
      notes: (map['notes'] as List?)
          ?.map((n) => Note.fromMap(Map<String, dynamic>.from(n)))
          .toList() ?? [],
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
    );
  }
}

class SubChapter {
  final String id;
  String name;
  bool isCompleted;

  SubChapter({
    required this.id,
    required this.name,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isCompleted': isCompleted,
    };
  }

  factory SubChapter.fromMap(Map<String, dynamic> map) {
    return SubChapter(
      id: map['id'],
      name: map['name'],
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

class Note {
  final String id;
  String content;
  DateTime createdAt;

  Note({
    required this.id,
    required this.content,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}