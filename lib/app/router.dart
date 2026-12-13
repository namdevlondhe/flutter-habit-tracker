import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/features/habit/edit_habit_screen.dart';
import 'package:habits/features/habit/habit_detail_screen.dart';
import 'package:habits/features/insights/insights_screen.dart';
import 'package:habits/features/settings/settings_screen.dart';
import 'package:habits/features/today/today_screen.dart';
import 'package:habits/features/workouts/log_workout_screen.dart';
import 'package:habits/features/workouts/timer_screen.dart';
import 'package:habits/features/workouts/workouts_screen.dart';
import 'package:material_ui/material_ui.dart';

final _root = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Four tabs that keep their own back stacks. Editors and the workout timer
/// cover the whole screen.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _root,
    initialLocation: '/today',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (_, _) => const TodayScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _root,
                    builder: (_, _) => const EditHabitScreen(),
                  ),
                  GoRoute(
                    path: 'habit/:id',
                    builder: (_, state) => HabitDetailScreen(id: _id(state)),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: _root,
                        builder: (_, state) => EditHabitScreen(id: _id(state)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/insights', builder: (_, _) => const InsightsScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workouts',
                builder: (_, _) => const WorkoutsScreen(),
                routes: [
                  GoRoute(
                    path: 'timer',
                    parentNavigatorKey: _root,
                    builder: (_, _) => const TimerScreen(),
                  ),
                  GoRoute(
                    path: 'log',
                    parentNavigatorKey: _root,
                    builder: (_, _) => const LogWorkoutScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(path: 'archived', builder: (_, _) => const ArchivedHabitsScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

int _id(GoRouterState state) => int.tryParse(state.pathParameters['id'] ?? '') ?? 0;

/// A bottom navigation bar on phones and a rail on wider screens.
class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  void _go(int index) => shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) => PopScope(
    // Back on another tab returns to Today first, as Android apps with a
    // navigation bar do.
    canPop: shell.currentIndex == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) shell.goBranch(0);
    },
    child: _layout(context),
  );

  Widget _layout(BuildContext context) {
    final l10n = context.l10n;
    final destinations = [
      (Icons.check_circle_outline, Icons.check_circle, l10n.navToday),
      (Icons.insights_outlined, Icons.insights, l10n.navInsights),
      (Icons.fitness_center_outlined, Icons.fitness_center, l10n.navWorkouts),
      (Icons.settings_outlined, Icons.settings, l10n.navSettings),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 640;
    if (!wide) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _go,
          destinations: [
            for (final (icon, selected, label) in destinations)
              NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: label),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _go,
            labelType: NavigationRailLabelType.all,
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('🌱', style: TextStyle(fontSize: 28)),
            ),
            destinations: [
              for (final (icon, selected, label) in destinations)
                NavigationRailDestination(
                  icon: Icon(icon),
                  selectedIcon: Icon(selected),
                  label: Text(label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          // Keep content at a readable width on large screens.
          Expanded(
            child: Center(
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: shell),
            ),
          ),
        ],
      ),
    );
  }
}
