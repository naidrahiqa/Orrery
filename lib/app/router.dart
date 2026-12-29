import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/orrery_tokens.dart';
import '../features/agenda/presentation/agenda_screen.dart';
import '../features/appearance/presentation/appearance_screen.dart';
import '../features/budget/presentation/bills_screen.dart';
import '../features/budget/presentation/budget_screen.dart';
import '../features/budget/presentation/wishlist_screen.dart';
import '../features/composer/domain/quick_entry_parser.dart';
import '../features/composer/presentation/composer_screen.dart';
import '../features/finance/presentation/finance_screen.dart';
import '../features/focus/presentation/focus_history_screen.dart';
import '../features/focus/presentation/focus_screen.dart';
import '../features/focus/presentation/focus_stats_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/ledger/application/ledger_providers.dart';
import '../features/ledger/presentation/entry_detail_screen.dart';
import '../features/ori/presentation/ori_screen.dart';
import '../features/planning/presentation/debt_screen.dart';
import '../features/planning/presentation/habits_screen.dart';
import '../features/planning/presentation/investments_screen.dart';
import '../features/planning/presentation/savings_screen.dart';
import '../features/planning/presentation/trading_journal_screen.dart';
import '../features/quick_add/presentation/quick_add_route_page.dart';
import '../features/statistics/presentation/statistics_screen.dart';
import '../features/transfer/presentation/transfer_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';
import 'app_shell.dart';

class ProfileRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}

GoRouter createOrreryRouter({
  required ProfileRefreshListenable refresh,
  required DataProfile Function() readProfile,
}) {
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final DataProfile profile = readProfile();
      final String path = state.uri.path;
      final bool atWelcome = path == '/welcome';
      final bool atAppearance = path == '/appearance';
      if (profile == DataProfile.none) {
        if (!atWelcome && !atAppearance) return '/welcome';
        return null;
      }
      if (atWelcome) return '/home';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/welcome',
        builder: (BuildContext context, GoRouterState state) =>
            const WelcomeScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) => AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                builder: (BuildContext context, GoRouterState state) =>
                    const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/finance',
                builder: (BuildContext context, GoRouterState state) =>
                    const FinanceScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/agenda',
                builder: (BuildContext context, GoRouterState state) =>
                    const AgendaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/ori',
                builder: (BuildContext context, GoRouterState state) =>
                    const OriScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/quick-add',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            opaque: false,
            barrierDismissible: false,
            child: const QuickAddRoutePage(),
            transitionDuration: OrreryMotion.sheet,
            reverseTransitionDuration: OrreryMotion.normal,
            transitionsBuilder:
                (
                  BuildContext context,
                  Animation<double> animation,
                  Animation<double> secondaryAnimation,
                  Widget child,
                ) {
                  final bool reduced =
                      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
                  if (reduced) return child;
                  final Animation<double> curved = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );
                  return FadeTransition(
                    opacity: curved,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(curved),
                      child: child,
                    ),
                  );
                },
          );
        },
      ),
      GoRoute(
        path: '/compose/:kind',
        builder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          return ComposerScreen(
            kind: state.pathParameters['kind'] ?? 'expense',
            initialDraft: extra is QuickEntryDraft ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/transfer',
        builder: (BuildContext context, GoRouterState state) =>
            const TransferScreen(),
      ),
      GoRoute(
        path: '/statistics',
        builder: (BuildContext context, GoRouterState state) =>
            const StatisticsScreen(),
      ),
      GoRoute(
        path: '/savings',
        builder: (BuildContext context, GoRouterState state) =>
            const SavingsScreen(),
      ),
      GoRoute(
        path: '/debts',
        builder: (BuildContext context, GoRouterState state) =>
            const DebtsScreen(),
      ),
      GoRoute(
        path: '/habits',
        builder: (BuildContext context, GoRouterState state) =>
            const HabitsScreen(),
      ),
      GoRoute(
        path: '/investments',
        builder: (BuildContext context, GoRouterState state) =>
            const InvestmentsScreen(),
      ),
      GoRoute(
        path: '/trading',
        builder: (BuildContext context, GoRouterState state) =>
            const TradingJournalScreen(),
      ),
      GoRoute(
        path: '/budget',
        builder: (BuildContext context, GoRouterState state) =>
            const BudgetScreen(),
      ),
      GoRoute(
        path: '/bills',
        builder: (BuildContext context, GoRouterState state) =>
            const BillsScreen(),
      ),
      GoRoute(
        path: '/wishlist',
        builder: (BuildContext context, GoRouterState state) =>
            const WishlistScreen(),
      ),
      GoRoute(
        path: '/focus',
        builder: (BuildContext context, GoRouterState state) =>
            const FocusScreen(),
      ),
      GoRoute(
        path: '/focus/history',
        builder: (BuildContext context, GoRouterState state) =>
            const FocusHistoryScreen(),
      ),
      GoRoute(
        path: '/focus/stats',
        builder: (BuildContext context, GoRouterState state) =>
            const FocusStatsScreen(),
      ),
      GoRoute(
        path: '/appearance',
        builder: (BuildContext context, GoRouterState state) =>
            const AppearanceScreen(),
      ),
      GoRoute(
        path: '/entry/:id',
        builder: (BuildContext context, GoRouterState state) =>
            EntryDetailScreen(entryId: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
}
