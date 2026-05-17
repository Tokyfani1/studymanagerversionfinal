import 'dart:math';
import 'dart:ui'; // ← AJOUTER pour ImageFilter

enum CardType {
  text,
  imageToText,
  textToImage,
  codeCompletion,
  blurredImage,
  audio,
}

enum LeitnerBox {
  box1,
  box2,
  box3,
  box4,
  box5;

  int get intervalDays {
    switch (this) {
      case LeitnerBox.box1: return 1;
      case LeitnerBox.box2: return 2;
      case LeitnerBox.box3: return 4;
      case LeitnerBox.box4: return 7;
      case LeitnerBox.box5: return 14;
    }
  }

  LeitnerBox get nextBox {
    switch (this) {
      case LeitnerBox.box1: return LeitnerBox.box2;
      case LeitnerBox.box2: return LeitnerBox.box3;
      case LeitnerBox.box3: return LeitnerBox.box4;
      case LeitnerBox.box4: return LeitnerBox.box5;
      case LeitnerBox.box5: return LeitnerBox.box5;
    }
  }
}

class Flashcard {
  final String id;
  String subjectId;
  String? chapterId;
  CardType type;
  
  String? questionText;
  String? questionImagePath;
  String? questionAudioPath;
  String? questionCode;
  
  String? answerText;
  String? answerImagePath;
  String? answerAudioPath;
  String? answerCode;
  
  String? hint;
  double blurIntensity;
  
  LeitnerBox currentBox;
  DateTime lastReviewed;
  DateTime nextReview;
  int correctCount;
  int incorrectCount;
  bool isMastered;
  
  DateTime createdAt;
  double easeFactor;

  Flashcard({
    required this.id,
    required this.subjectId,
    this.chapterId,
    required this.type,
    this.questionText,
    this.questionImagePath,
    this.questionAudioPath,
    this.questionCode,
    this.answerText,
    this.answerImagePath,
    this.answerAudioPath,
    this.answerCode,
    this.hint,
    this.blurIntensity = 5.0,
    this.currentBox = LeitnerBox.box1,
    DateTime? lastReviewed,
    DateTime? nextReview,
    this.correctCount = 0,
    this.incorrectCount = 0,
    this.isMastered = false,
    DateTime? createdAt,
    this.easeFactor = 2.5,
  })  : lastReviewed = lastReviewed ?? DateTime.now(),
        nextReview = nextReview ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  bool get isDue => DateTime.now().isAfter(nextReview) || 
      DateTime.now().day == nextReview.day;

  void markCorrect() {
    correctCount++;
    currentBox = currentBox.nextBox;
    lastReviewed = DateTime.now();
    nextReview = DateTime.now().add(Duration(days: currentBox.intervalDays));
    easeFactor = min(easeFactor + 0.1, 3.0);
    
    if (correctCount >= 5 && currentBox == LeitnerBox.box5) {
      isMastered = true;
    }
  }

  void markIncorrect() {
    incorrectCount++;
    currentBox = LeitnerBox.box1;
    lastReviewed = DateTime.now();
    nextReview = DateTime.now().add(const Duration(days: 1));
    easeFactor = max(easeFactor - 0.2, 1.3);
  }

  double get successRate {
    final total = correctCount + incorrectCount;
    return total == 0 ? 0 : correctCount / total;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectId': subjectId,
      'chapterId': chapterId,
      'type': type.index,
      'questionText': questionText,
      'questionImagePath': questionImagePath,
      'questionAudioPath': questionAudioPath,
      'questionCode': questionCode,
      'answerText': answerText,
      'answerImagePath': answerImagePath,
      'answerAudioPath': answerAudioPath,
      'answerCode': answerCode,
      'hint': hint,
      'blurIntensity': blurIntensity,
      'currentBox': currentBox.index,
      'lastReviewed': lastReviewed.toIso8601String(),
      'nextReview': nextReview.toIso8601String(),
      'correctCount': correctCount,
      'incorrectCount': incorrectCount,
      'isMastered': isMastered,
      'createdAt': createdAt.toIso8601String(),
      'easeFactor': easeFactor,
    };
  }

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'],
      subjectId: map['subjectId'],
      chapterId: map['chapterId'],
      type: CardType.values[map['type'] ?? 0],
      questionText: map['questionText'],
      questionImagePath: map['questionImagePath'],
      questionAudioPath: map['questionAudioPath'],
      questionCode: map['questionCode'],
      answerText: map['answerText'],
      answerImagePath: map['answerImagePath'],
      answerAudioPath: map['answerAudioPath'],
      answerCode: map['answerCode'],
      hint: map['hint'],
      blurIntensity: (map['blurIntensity'] ?? 5.0).toDouble(),
      currentBox: LeitnerBox.values[map['currentBox'] ?? 0],
      lastReviewed: DateTime.parse(map['lastReviewed']),
      nextReview: DateTime.parse(map['nextReview']),
      correctCount: map['correctCount'] ?? 0,
      incorrectCount: map['incorrectCount'] ?? 0,
      isMastered: map['isMastered'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      easeFactor: (map['easeFactor'] ?? 2.5).toDouble(),
    );
  }
}