import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart' show RainWaterApp;
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/applications/presentation/applications_screen.dart';
import '../../features/assessment/presentation/assessment_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/verify_email_screen.dart';
import '../../features/compliance/presentation/compliance_screen.dart';
import '../../features/creative_commons/presentation/cc_comparison_screen.dart';
import '../../features/creative_commons/presentation/cc_license_detail_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/knowledge/presentation/knowledge_centre_screen.dart';
import '../../features/learning/presentation/learning_modules_screen.dart';
import '../../features/licenses/presentation/licenses_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/quizzes/presentation/quiz_center_screen.dart';
import '../../features/quizzes/presentation/quiz_runner_screen.dart';
import '../../features/recommendations/presentation/recommendations_screen.dart';
import '../../features/reports/presentation/progress_reports_screen.dart';
import '../../features/saved/presentation/saved_library_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/welcome/presentation/welcome_screen.dart';
import '../widgets/adaptive_shell.dart';
import 'app_routes.dart';

/// Builds the declarative [GoRouter] shared by LICENSIA Android APK and Web Portal.
GoRouter createAppRouter({String initialLocation = AppRoutes.welcome}) {
  return GoRouter(
    initialLocation: initialLocation,
    debugLogDiagnostics: false,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.welcome,
        name: AppRoutes.welcomeName,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        name: AppRoutes.verifyEmailName,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: AppRoutes.profileName,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.ccCompare,
        name: AppRoutes.ccCompareName,
        builder: (context, state) => const CcComparisonScreen(),
      ),
      GoRoute(
        path: AppRoutes.learning,
        name: AppRoutes.learningName,
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Learning Modules')),
          body: const LearningModulesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.quizzes,
        name: AppRoutes.quizzesName,
        builder: (context, state) => const QuizCenterScreen(),
      ),
      GoRoute(
        path: AppRoutes.quizRunner,
        name: AppRoutes.quizRunnerName,
        builder: (context, state) {
          final id = state.pathParameters['quizId'] ?? 'quiz_cc_mastery';
          return QuizRunnerScreen(
            key: ValueKey<String>(id),
            quizId: id,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.assessment,
        name: AppRoutes.assessmentName,
        builder: (context, state) => const AssessmentScreen(),
      ),
      GoRoute(
        path: AppRoutes.recommendations,
        name: AppRoutes.recommendationsName,
        builder: (context, state) => const RecommendationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.knowledge,
        name: AppRoutes.knowledgeName,
        builder: (context, state) => const KnowledgeCentreScreen(),
      ),
      GoRoute(
        path: AppRoutes.saved,
        name: AppRoutes.savedName,
        builder: (context, state) => const SavedLibraryScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: AppRoutes.notificationsName,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        name: AppRoutes.adminName,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.reports,
        name: AppRoutes.reportsName,
        builder: (context, state) => const ProgressReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.ccDetail,
        name: AppRoutes.ccDetailName,
        builder: (context, state) {
          final slug = state.pathParameters['slug'] ?? 'cc-by';
          return CcLicenseDetailScreen(
            key: ValueKey<String>(slug),
            slug: slug,
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdaptiveShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const LicensiaDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.licenses,
                name: AppRoutes.licensesName,
                builder: (context, state) => const LicensesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.applications,
                name: AppRoutes.applicationsName,
                builder: (context, state) => const ApplicationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.compliance,
                name: AppRoutes.complianceName,
                builder: (context, state) => const ComplianceScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settings,
                name: AppRoutes.settingsName,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.legacyRainwater,
        name: AppRoutes.legacyRainwaterName,
        builder: (context, state) => const RainWaterApp(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                'Route "${state.uri}" was not found.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(AppRoutes.dashboard),
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
