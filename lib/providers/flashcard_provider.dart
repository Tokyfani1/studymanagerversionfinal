import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/flashcard_model.dart';

class FlashcardNotifier extends StateNotifier<List<Flashcard>> {
  final Box _flashcardBox;

  FlashcardNotifier(this._flashcardBox) : super([]) {
    loadCards();
  }

  void loadCards() {
    final cardsMap = _flashcardBox.toMap();
    state = cardsMap.values
        .map((c) => Flashcard.fromMap(Map<String, dynamic>.from(c)))
        .toList();
  }

  Future<void> addCard(Flashcard card) async {
    await _flashcardBox.put(card.id, card.toMap());
    state = [...state, card];
  }

  Future<void> updateCard(Flashcard card) async {
    await _flashcardBox.put(card.id, card.toMap());
    state = state.map((c) => c.id == card.id ? card : c).toList();
  }

  Future<void> deleteCard(String id) async {
    await _flashcardBox.delete(id);
    state = state.where((c) => c.id != id).toList();
  }

  void markCorrect(String cardId) {
    final card = state.firstWhere((c) => c.id == cardId);
    card.markCorrect();
    _flashcardBox.put(cardId, card.toMap());
    state = [...state];
  }

  void markIncorrect(String cardId) {
    final card = state.firstWhere((c) => c.id == cardId);
    card.markIncorrect();
    _flashcardBox.put(cardId, card.toMap());
    state = [...state];
  }

  // Récupérer les cartes à réviser aujourd'hui
  List<Flashcard> getDueCards({String? subjectId}) {
    var cards = state.where((c) => c.isDue && !c.isMastered).toList();
    if (subjectId != null) {
      cards = cards.where((c) => c.subjectId == subjectId).toList();
    }
    // Mélanger pour varier
    cards.shuffle();
    return cards;
  }

  // Statistiques par matière
  Map<String, Map<String, int>> getStatsBySubject() {
    final stats = <String, Map<String, int>>{};
    for (var card in state) {
      if (!stats.containsKey(card.subjectId)) {
        stats[card.subjectId] = {
          'total': 0,
          'mastered': 0,
          'correct': 0,
          'incorrect': 0,
          'dueToday': 0,
        };
      }
      stats[card.subjectId]!['total'] = (stats[card.subjectId]!['total'] ?? 0) + 1;
      if (card.isMastered) {
        stats[card.subjectId]!['mastered'] = (stats[card.subjectId]!['mastered'] ?? 0) + 1;
      }
      if (card.isDue) {
        stats[card.subjectId]!['dueToday'] = (stats[card.subjectId]!['dueToday'] ?? 0) + 1;
      }
      stats[card.subjectId]!['correct'] = (stats[card.subjectId]!['correct'] ?? 0) + card.correctCount;
      stats[card.subjectId]!['incorrect'] = (stats[card.subjectId]!['incorrect'] ?? 0) + card.incorrectCount;
    }
    return stats;
  }

  int getTotalDueToday() {
    return state.where((c) => c.isDue && !c.isMastered).length;
  }
}

final flashcardProvider = StateNotifierProvider<FlashcardNotifier, List<Flashcard>>((ref) {
  final box = Hive.box('flashcards');
  return FlashcardNotifier(box);
});