import 'package:go_router/go_router.dart';

import '../../features/alerts/presentation/pages/alerts_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/verification/domain/entities/verification_result_entity.dart';
import '../../features/verification/presentation/pages/landing_page.dart';
import '../../features/verification/presentation/pages/result_page.dart';
import '../../features/verification/presentation/pages/scan_page.dart';
import '../../features/verification/presentation/pages/warning_page.dart';

abstract final class AppRoutes {
  static const String landing = '/';
  static const String scan = '/scan';
  static const String result = '/result';
  static const String warning = '/warning';
  static const String history = '/history';
  static const String alerts = '/alerts';
  static const String settings = '/settings';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.landing,
  routes: [
    GoRoute(
      path: AppRoutes.landing,
      builder: (context, state) => const LandingPage(),
    ),
    GoRoute(
      path: AppRoutes.scan,
      builder: (context, state) => const ScanPage(),
    ),
    GoRoute(
      path: AppRoutes.result,
      builder: (context, state) {
        final result = state.extra as VerificationResultEntity;
        return ResultPage(result: result);
      },
    ),
    GoRoute(
      path: AppRoutes.warning,
      builder: (context, state) {
        final result = state.extra as VerificationResultEntity;
        return WarningPage(result: result);
      },
    ),
    GoRoute(
      path: AppRoutes.history,
      builder: (context, state) => const HistoryPage(),
    ),
    GoRoute(
      path: AppRoutes.alerts,
      builder: (context, state) => const AlertsPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);
