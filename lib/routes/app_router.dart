import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/subjects/subjects_screen.dart';
import '../features/planner/planner_screen.dart';
import '../features/pomodoro/pomodoro_screen.dart';
import '../features/statistics/statistics_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/leitner/leitner_review_screen.dart';      // ← AJOUTER
import '../features/leitner/create_flashcard_screen.dart';    // ← AJOUTER
import '../providers/flashcard_provider.dart'; 

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/subjects',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SubjectsScreen(),
            ),
          ),
          GoRoute(
            path: '/planner',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PlannerScreen(),
            ),
          ),
          GoRoute(
            path: '/pomodoro',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PomodoroScreen(),
            ),
          ),
          GoRoute(
            path: '/statistics',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: StatisticsScreen(),
            ),
          ),
        ],
      ),
      // Routes hors shell
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/leitner',  // ← MODIFIÉ
        pageBuilder: (context, state) => const NoTransitionPage(
          child: LeitnerReviewScreen(),
        ),
      ),
      GoRoute(
        path: '/create-flashcard',
        builder: (context, state) => const CreateFlashcardScreen(),
      ),
    ],
  );
});

// Remplacer MainShell par cette version avec ConsumerWidget
class MainShell extends ConsumerWidget {
  final Widget child;
  
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = _getCurrentIndex(context);
    final dueCards = ref.watch(flashcardProvider.notifier).getTotalDueToday();
    
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          height: 65,
          selectedIndex: currentIndex,
          onDestinationSelected: (index) => _onTap(index, context),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          indicatorColor: AppTheme.primaryColor.withOpacity(0.1),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Accueil',
            ),
            const NavigationDestination(
              icon: Icon(Icons.book_outlined),
              selectedIcon: Icon(Icons.book),
              label: 'Matières',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Planning',
            ),
            const NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer),
              label: 'Pomodoro',
            ),
            // Remplacer Stats par un badge avec compteur
            NavigationDestination(
              icon: dueCards > 0
                  ? Badge(
                      label: Text('$dueCards'),
                      child: const Icon(Icons.psychology_outlined),
                    )
                  : const Icon(Icons.psychology_outlined),
              selectedIcon: dueCards > 0
                  ? Badge(
                      label: Text('$dueCards'),
                      child: const Icon(Icons.psychology),
                    )
                  : const Icon(Icons.psychology),
              label: 'Cartes',
            ),
          ],
        ),
      ),
    );
  }

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    switch (location) {
      case '/': return 0;
      case '/subjects': return 1;
      case '/planner': return 2;
      case '/pomodoro': return 3;
      case '/leitner': return 4; // ← MODIFIÉ
      default: return 0;
    }
  }
  
  void _onTap(int index, BuildContext context) {
    switch (index) {
      case 0: context.go('/'); break;
      case 1: context.go('/subjects'); break;
      case 2: context.go('/planner'); break;
      case 3: context.go('/pomodoro'); break;
      case 4: context.go('/leitner'); break; // ← MODIFIÉ
    }
  }
}