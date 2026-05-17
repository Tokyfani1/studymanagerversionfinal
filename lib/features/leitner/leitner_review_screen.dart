import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/flashcard_model.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/subject_provider.dart';
import 'create_flashcard_screen.dart';
// PAS d'import de create_flashcard_screen.dart ici

class LeitnerReviewScreen extends ConsumerStatefulWidget {
  final String? subjectId;
  
  const LeitnerReviewScreen({super.key, this.subjectId});

  @override
  ConsumerState<LeitnerReviewScreen> createState() => _LeitnerReviewScreenState();
}

class _LeitnerReviewScreenState extends ConsumerState<LeitnerReviewScreen> {
  List<Flashcard> _dueCards = [];
  int _currentIndex = 0;
  bool _showAnswer = false;

  @override
  void initState() {
    super.initState();
    _loadDueCards();
  }

  void _loadDueCards() {
    final notifier = ref.read(flashcardProvider.notifier);
    _dueCards = notifier.getDueCards(subjectId: widget.subjectId);
    _currentIndex = 0;
    _showAnswer = false;
  }

  void _navigateToCreateCard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateFlashcardScreen(),
      ),
    ).then((_) => _loadDueCards());
  }

  @override
  Widget build(BuildContext context) {
    if (_dueCards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Révision')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 80, color: AppTheme.secondaryColor),
              const SizedBox(height: 20),
              const Text(
                'Toutes les cartes sont à jour ! 🎉',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Revenez plus tard pour réviser',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _navigateToCreateCard,
          icon: const Icon(Icons.add),
          label: const Text('Nouvelle carte'),
          backgroundColor: AppTheme.primaryColor,
        ),
      );
    }

    final card = _dueCards[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Carte ${_currentIndex + 1}/${_dueCards.length}'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getBoxColor(card.currentBox).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Boîte ${card.currentBox.index + 1}',
              style: TextStyle(
                color: _getBoxColor(card.currentBox),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          if (!_showAnswer) {
            setState(() => _showAnswer = true);
          }
        },
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: !_showAnswer
                ? _buildQuestionCard(card)
                : _buildAnswerCard(card),
          ),
        ),
      ),
      bottomNavigationBar: _showAnswer
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ref.read(flashcardProvider.notifier).markIncorrect(card.id);
                          _nextCard();
                        },
                        icon: const Icon(Icons.close),
                        label: const Text('À revoir'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ref.read(flashcardProvider.notifier).markCorrect(card.id);
                          _nextCard();
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Je sais'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.secondaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildQuestionCard(Flashcard card) {
    return GlassCard(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.help_outline, size: 32, color: AppTheme.primaryColor),
            const SizedBox(height: 20),
            Text(
              card.questionText ?? 'Question',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            if (card.hint != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: Colors.amber, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(card.hint!, style: const TextStyle(color: Colors.amber))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Tapez pour voir la réponse',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerCard(Flashcard card) {
    return GlassCard(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: 0.6,
              child: Text(
                card.questionText ?? 'Question',
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            const Divider(height: 32),
            Icon(Icons.check_circle, size: 32, color: AppTheme.secondaryColor),
            const SizedBox(height: 12),
            Text(
              card.answerText ?? 'Réponse',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.secondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _nextCard() {
    if (_currentIndex < _dueCards.length - 1) {
      setState(() {
        _currentIndex++;
        _showAnswer = false;
      });
    } else {
      _loadDueCards();
      setState(() {});
    }
  }

  Color _getBoxColor(LeitnerBox box) {
    switch (box) {
      case LeitnerBox.box1: return AppTheme.accentColor;
      case LeitnerBox.box2: return Colors.orange;
      case LeitnerBox.box3: return Colors.amber;
      case LeitnerBox.box4: return AppTheme.secondaryColor;
      case LeitnerBox.box5: return AppTheme.primaryColor;
    }
  }
}

// Importer CreateFlashcardScreen ici, à la fin
