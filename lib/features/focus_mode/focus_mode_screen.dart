import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/focus_provider.dart';

class FocusModeScreen extends ConsumerStatefulWidget {
  const FocusModeScreen({super.key});

  @override
  ConsumerState<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends ConsumerState<FocusModeScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _breatheController;
  late Animation<double> _breatheAnimation;

  final List<String> motivationalQuotes = [
    "La discipline est le pont entre les objectifs et les réalisations.",
    "Chaque minute d'étude vous rapproche de votre succès.",
    "Le succès n'est pas final, l'échec n'est pas fatal.",
    "Croyez en vous et en vos capacités.",
    "La concentration est la clé de l'excellence.",
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _breatheAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _breatheController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    _breatheController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focusState = ref.watch(focusProvider);
    final random = Random();
    final quote = motivationalQuotes[random.nextInt(motivationalQuotes.length)];

    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          CustomPaint(
            painter: WavePainter(_waveController),
            size: MediaQuery.of(context).size,
          ),
          
          // Content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        'Mode Focus',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.music_note, color: Colors.white),
                          onPressed: () {
                            // Toggle ambient music
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // Breathe Animation
                AnimatedBuilder(
                  animation: _breatheAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _breatheAnimation.value,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withOpacity(0.3),
                              Colors.white.withOpacity(0.1),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.self_improvement,
                            color: Colors.white,
                            size: 64,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 20),
                
                // Breathing Text
                Text(
                  focusState.isBreathing ? 'Inspirez...' : 'Expirez...',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                  ),
                ).animate().fadeIn().scale(),
                
                const Spacer(),
                
                // Motivational Quote
                GlassCard(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    width: double.infinity,
                    child: Column(
                      children: [
                        const Icon(
                          Icons.format_quote,
                          color: Colors.white70,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          quote,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const Spacer(),
                
                // Distraction Counter
                if (focusState.distractions > 0)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.warning_amber, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          '${focusState.distractions} distraction${focusState.distractions > 1 ? 's' : ''}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Start Focus Button
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (focusState.isActive) {
                          ref.read(focusProvider.notifier).stopFocus();
                        } else {
                          ref.read(focusProvider.notifier).startFocus();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: focusState.isActive
                            ? AppTheme.accentColor
                            : Colors.white,
                        foregroundColor: focusState.isActive
                            ? Colors.white
                            : AppTheme.primaryColor,
                        elevation: 8,
                        shadowColor: (focusState.isActive
                                ? AppTheme.accentColor
                                : Colors.white)
                            .withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        focusState.isActive
                            ? 'Arrêter le mode focus'
                            : 'Démarrer le mode focus',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  final Animation<double> animation;

  WavePainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Background gradient
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppTheme.primaryColor,
        AppTheme.secondaryColor,
        AppTheme.primaryColor.withBlue(200),
      ],
    );

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    paint.shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    // Waves
    paint.shader = null;
    paint.color = Colors.white.withOpacity(0.1);
    paint.style = PaintingStyle.fill;

    for (int i = 0; i < 3; i++) {
      final path = Path();
      path.moveTo(0, size.height * 0.6);

      for (double x = 0; x <= size.width; x++) {
        final y = size.height * 0.6 +
            sin((x / size.width * 2 * pi) + (animation.value * 2 * pi) + (i * 0.5)) * 50;
        path.lineTo(x, y);
      }

      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();

      paint.color = Colors.white.withOpacity(0.05 + (i * 0.05));
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => true;
}