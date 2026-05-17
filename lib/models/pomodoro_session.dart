class PomodoroSession {
  final String id;
  final String? subjectId;
  final String? subjectName;
  final String? chapterId;
  final String? chapterName;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationMinutes;
  final bool isCompleted;
  final bool isBreak;
  final int focusScore;

  PomodoroSession({
    required this.id,
    this.subjectId,
    this.subjectName,
    this.chapterId,
    this.chapterName,
    required this.startTime,
    this.endTime,
    required this.durationMinutes,
    this.isCompleted = false,
    this.isBreak = false,
    this.focusScore = 0,
  });

  Duration get actualDuration {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return Duration(minutes: durationMinutes);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'chapterId': chapterId,
      'chapterName': chapterName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationMinutes': durationMinutes,
      'isCompleted': isCompleted,
      'isBreak': isBreak,
      'focusScore': focusScore,
    };
  }

  factory PomodoroSession.fromMap(Map<String, dynamic> map) {
    return PomodoroSession(
      id: map['id'],
      subjectId: map['subjectId'],
      subjectName: map['subjectName'],
      chapterId: map['chapterId'],
      chapterName: map['chapterName'],
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      durationMinutes: map['durationMinutes'] ?? 25,
      isCompleted: map['isCompleted'] ?? false,
      isBreak: map['isBreak'] ?? false,
      focusScore: map['focusScore'] ?? 0,
    );
  }
}