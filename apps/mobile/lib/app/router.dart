import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/about/about_screen.dart';
import '../features/bills/bills_screen.dart';
import '../features/budgets/budgets_screen.dart';
import '../features/budgets/goals_screen.dart';
import '../features/debts/debts_screen.dart';
import '../features/recurring/recurring_screen.dart';
import '../features/accounts/account_details_screen.dart';
import '../features/accounts/accounts_screen.dart';
import '../features/activity/activity_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/rates/rates_screen.dart';
import '../features/transactions/transaction_details_screen.dart';
import '../features/transactions/transaction_editor_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/trash/trash_screen.dart';

import 'package:mizan_core/mizan_core.dart';

import '../features/common/coming_soon_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/lock/lock_screen.dart';
import '../features/more/more_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/splash/splash_screen.dart';
import '../features/import/import_screen.dart';
import '../features/import/reconcile_screen.dart';
import '../features/advisor/advisor_screen.dart';
import '../features/zakat/zakat_screen.dart';
import '../features/backup/backup_screen.dart';
import '../features/help/help_screen.dart';
import '../features/sync/sync_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/search/search_screen.dart';
import 'background_jobs.dart';
import 'providers.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const lock = '/lock';
  static const home = '/home';
  static const transactions = '/transactions';
  static const budgets = '/budgets';
  static const debts = '/debts';
  static const more = '/more';
  static const accounts = '/more/accounts';
  static const settings = '/more/settings';
  static const about = '/more/about';
  static const categories = '/more/categories';
  static const trash = '/more/trash';
  static const activity = '/more/activity';
  static const rates = '/more/rates';
  static const notifications = '/notifications';
  static const search = '/search';
  static const reports = '/more/reports';
  static const import = '/more/import';
  static const reconcile = '/more/reconcile';
  static const advisor = '/more/advisor';
  static const zakat = '/more/zakat';
  static const backup = '/more/backup';
  static const devices = '/more/devices';
  static const help = '/more/help';
  static String newTx(TxKind kind) => '/tx/new/${kind.name}';
  static String soon(Feature feature) => '/soon/${feature.name}';
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(settingsProvider, (_, _) => refresh.value++);
  ref.listen(lockProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == Routes.splash) return null;
      if (!ref.read(settingsProvider).onboardingDone) {
        return location == Routes.onboarding ? null : Routes.onboarding;
      }
      if (!ref.read(lockProvider)) {
        return location == Routes.lock ? null : Routes.lock;
      }
      if (location == Routes.onboarding || location == Routes.lock) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: Routes.lock, builder: (_, _) => const LockScreen()),
      GoRoute(
        path: '/soon/:feature',
        builder: (_, state) => ComingSoonScreen(
          feature:
              Feature.values.asNameMap()[state.pathParameters['feature']] ??
              Feature.generic,
        ),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
      GoRoute(
        path: '/tx/new/:kind',
        builder: (_, state) => TransactionEditorScreen(
          kind:
              TxKind.values.asNameMap()[state.pathParameters['kind']] ??
              TxKind.expense,
          prefill: state.extra is TxPrefill ? state.extra! as TxPrefill : null,
        ),
      ),
      GoRoute(
        path: '/tx/:id',
        builder: (_, state) =>
            TransactionDetailsScreen(id: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) =>
                TransactionEditorScreen(editId: state.pathParameters['id']),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => BackgroundJobs(child: AppShell(shell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (_, _) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.transactions,
                builder: (_, _) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.budgets,
                builder: (_, _) => const BudgetsScreen(),
                routes: [
                  GoRoute(
                    path: 'goals',
                    builder: (_, _) => const GoalsScreen(),
                  ),
                  GoRoute(
                    path: 'emergency',
                    builder: (_, _) => const EmergencyFundScreen(),
                  ),
                  GoRoute(
                    path: 'can-buy',
                    builder: (_, _) => const CanBuyScreen(),
                  ),
                  GoRoute(
                    path: 'bills',
                    builder: (_, _) => const BillsScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (_, state) =>
                            BillDetailsScreen(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'recurring',
                    builder: (_, _) => const RecurringScreen(),
                  ),
                  GoRoute(
                    path: 'close',
                    builder: (_, _) => const PeriodCloseScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.debts,
                builder: (_, state) => DebtsScreen(
                  key: ValueKey(state.uri.queryParameters['tab']),
                  initialTab: state.uri.queryParameters['tab'] == '1' ? 1 : 0,
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        DebtDetailsScreen(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.more,
                builder: (_, _) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'accounts',
                    builder: (_, _) => const AccountsScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (_, state) => AccountDetailsScreen(
                          id: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'categories',
                    builder: (_, _) => const CategoriesScreen(),
                  ),
                  GoRoute(
                    path: 'trash',
                    builder: (_, _) => const TrashScreen(),
                  ),
                  GoRoute(
                    path: 'activity',
                    builder: (_, _) => const ActivityScreen(),
                  ),
                  GoRoute(
                    path: 'rates',
                    builder: (_, _) => const RatesScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (_, _) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'about',
                    builder: (_, _) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'reports',
                    builder: (_, _) => const ReportsScreen(),
                  ),
                  GoRoute(
                    path: 'import',
                    builder: (_, _) => const ImportScreen(),
                  ),
                  GoRoute(
                    path: 'reconcile',
                    builder: (_, _) => const ReconcileScreen(),
                  ),
                  GoRoute(
                    path: 'advisor',
                    builder: (_, _) => const AdvisorScreen(),
                  ),
                  GoRoute(
                    path: 'zakat',
                    builder: (_, _) => const ZakatScreen(),
                  ),
                  GoRoute(path: 'backup', builder: (_, _) => const BackupScreen()),
                  GoRoute(path: 'devices', builder: (_, _) => const SyncScreen()),
                  GoRoute(path: 'help', builder: (_, _) => const HelpScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
