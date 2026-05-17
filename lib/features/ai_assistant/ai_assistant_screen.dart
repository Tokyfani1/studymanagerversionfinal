import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/subject_provider.dart';
import '../../providers/statistics_provider.dart';

class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  bool _isTyping = false;

  final List<String> _suggestions = [
    'Analyser ma progression',
    'Générer planning optimisé',
    'Identifier mes points faibles',
    'Prédire ma charge de travail',
    'Conseils pour mes examens',
  ];

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    _messages.add({
      'role': 'assistant',
      'message': 'Bonjour ! Je suis votre assistant d\'études intelligent. '
          'Je peux vous aider à optimiser votre planning, analyser votre progression '
          'et vous donner des conseils personnalisés. Comment puis-je vous aider ?',
      'time': DateTime.now(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    final statistics = ref.watch(statisticsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.psychology, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assistant IA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Votre coach d\'études personnel',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Messages
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isTyping && index == _messages.length) {
                    return _buildTypingIndicator();
                  }
                  return _buildMessage(_messages[index]);
                },
              ),
            ),

            // Suggestions
            if (_messages.length <= 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _suggestions.map((suggestion) {
                    return GestureDetector(
                      onTap: () => _handleSuggestion(suggestion),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          suggestion,
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

            // Input
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Posez votre question...',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () => _sendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(Map<String, dynamic> message) {
    final isUser = message['role'] == 'user';
    
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isUser ? AppTheme.primaryGradient : null,
          color: isUser ? null : Colors.grey.shade100,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message['message'],
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message['time']),
              style: TextStyle(
                color: isUser ? Colors.white60 : Colors.grey,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.2, end: 0);
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDot().animate(onPlay: (controller) => controller.repeat())
                .scale(duration: 600.ms, begin: const Offset(1, 1), end: const Offset(1.3, 1.3)),
            const SizedBox(width: 4),
            _buildDot().animate(onPlay: (controller) => controller.repeat(reverse: true))
                .scale(duration: 600.ms, begin: const Offset(1, 1), end: const Offset(1.3, 1.3)),
            const SizedBox(width: 4),
            _buildDot().animate(onPlay: (controller) => controller.repeat())
                .scale(duration: 600.ms, begin: const Offset(1, 1), end: const Offset(1.3, 1.3)),
          ],
        ),
      ),
    );
  }

  Widget _buildDot() {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppTheme.primaryColor,
        shape: BoxShape.circle,
      ),
    );
  }

  void _sendMessage() {
    if (_controller.text.isEmpty) return;

    setState(() {
      _messages.add({
        'role': 'user',
        'message': _controller.text,
        'time': DateTime.now(),
      });
      _isTyping = true;
    });

    _controller.clear();

    // Simulate AI response
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isTyping = false;
        _messages.add({
          'role': 'assistant',
          'message': _generateResponse(_messages.last['message']),
          'time': DateTime.now(),
        });
      });
    });
  }

  void _handleSuggestion(String suggestion) {
    setState(() {
      _messages.add({
        'role': 'user',
        'message': suggestion,
        'time': DateTime.now(),
      });
      _isTyping = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isTyping = false;
        _messages.add({
          'role': 'assistant',
          'message': _generateResponse(suggestion),
          'time': DateTime.now(),
        });
      });
    });
  }

  String _generateResponse(String query) {
    final subjects = ref.read(subjectProvider);
    final statistics = ref.read(statisticsProvider);
    final random = Random();

    if (query.contains('progression') || query.contains('analyser')) {
      return 'Voici l\'analyse de votre progression :\n\n'
          '📊 Progression hebdomadaire : ${statistics.weeklyProgress}%\n'
          '⏱️ Temps étudié aujourd\'hui : ${statistics.todayMinutes} minutes\n'
          '✅ Tâches complétées : ${statistics.completedTasks}/${statistics.totalTasks}\n'
          '🔥 Série de jours : ${statistics.streak} jours\n\n'
          'Vous êtes sur la bonne voie ! Continuez comme ça.';
    } else if (query.contains('planning') || query.contains('optimiser')) {
      final upcomingExams = subjects.where((s) => s.examDate != null).toList();
      if (upcomingExams.isEmpty) {
        return 'Je ne vois pas d\'examens à venir. Ajoutez des dates d\'examen à vos matières pour que je puisse vous aider à planifier.';
      }
      return 'Voici un planning optimisé basé sur vos examens à venir :\n\n'
          '${upcomingExams.map((s) => '📚 ${s.name} : ${s.examDate!.difference(DateTime.now()).inDays} jours restants - Priorité ${s.priority}/5').join('\n')}\n\n'
          'Je recommande de concentrer vos efforts sur les matières avec le moins de jours restants.';
    } else if (query.contains('point') || query.contains('faible')) {
      final weakSubjects = subjects.where((s) => s.progress < 30).toList();
      if (weakSubjects.isEmpty) {
        return 'Félicitations ! Vous n\'avez pas de points faibles majeurs. Continuez votre bon travail !';
      }
      return 'Voici les matières qui nécessitent plus d\'attention :\n\n'
          '${weakSubjects.map((s) => '⚠️ ${s.name} : ${s.progress}% complété - ${s.chapters.where((c) => !c.isCompleted).length} chapitres restants').join('\n')}\n\n'
          'Je suggère d\'augmenter le temps d\'étude pour ces matières.';
    } else if (query.contains('examen') || query.contains('conseil')) {
      return 'Conseils pour vos examens :\n\n'
          '1. 📅 Commencez à réviser au moins 2 semaines à l\'avance\n'
          '2. 📝 Faites des fiches de révision\n'
          '3. ⏱️ Utilisez la technique Pomodoro (25 min étude, 5 min pause)\n'
          '4. 🧠 Alternez les matières pour mieux retenir\n'
          '5. 💤 Dormez suffisamment la veille\n\n'
          'Voulez-vous que je génère un planning de révision spécifique ?';
    } else {
      final responses = [
        'Je comprends votre question. Laissez-moi analyser vos données pour vous donner une réponse personnalisée.',
        'C\'est une excellente question ! Voici ce que je recommande basé sur votre profil d\'étude.',
        'Je peux vous aider avec ça. Donnez-moi un instant pour examiner vos statistiques.',
      ];
      return responses[random.nextInt(responses.length)];
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}