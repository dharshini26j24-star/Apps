import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/app.dart';
import 'package:licensia/core/router/app_router.dart';
import 'package:licensia/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Viewport profiles matching real target devices:
/// - Android Phone (360 x 800)
/// - Mobile Browser (390 x 844)
/// - Tablet (768 x 1024)
/// - Desktop Web (1440 x 900)
const Map<String, Size> kTargetViewports = <String, Size>{
  'Android Phone (360x800)': Size(360, 800),
  'Mobile Browser (390x844)': Size(390, 844),
  'Tablet (768x1024)': Size(768, 1024),
  'Desktop (1440x900)': Size(1440, 900),
};

const List<String> kAllAppRoutes = <String>[
  AppRoutes.welcome,
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
  AppRoutes.verifyEmail,
  AppRoutes.dashboard,
  AppRoutes.licenses,
  '/cc/cc-by',
  AppRoutes.ccCompare,
  AppRoutes.applications,
  AppRoutes.compliance,
  AppRoutes.quizzes,
  '/quizzes/quiz_cc_mastery',
  AppRoutes.assessment,
  AppRoutes.recommendations,
  AppRoutes.knowledge,
  AppRoutes.saved,
  AppRoutes.notifications,
  AppRoutes.reports,
  AppRoutes.profile,
  AppRoutes.settings,
  AppRoutes.admin,
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  for (final viewportEntry in kTargetViewports.entries) {
    testWidgets(
      'All ${kAllAppRoutes.length} routes render cleanly without overflow or crash on ${viewportEntry.key}',
      (tester) async {
        tester.view.physicalSize = viewportEntry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final router = createAppRouter(initialLocation: AppRoutes.welcome);
        addTearDown(router.dispose);

        await tester.pumpWidget(LicensiaApp(router: router));
        await tester.pumpAndSettle();

        for (final route in kAllAppRoutes) {
          router.go(route);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason:
                'Unexpected exception on route "$route" at ${viewportEntry.key}',
          );
        }
      },
    );
  }

  testWidgets(
    'Unknown routes render Page Not Found and recover cleanly back to Dashboard',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = createAppRouter(initialLocation: '/nonexistent-deep-link');
      addTearDown(router.dispose);

      await tester.pumpWidget(LicensiaApp(router: router));
      await tester.pumpAndSettle();

      expect(find.text('Page Not Found'), findsOneWidget);
      await tester.tap(find.text('Back to Dashboard'));
      await tester.pumpAndSettle();

      expect(find.text('Active Licenses'), findsOneWidget);
    },
  );

  testWidgets(
    'Deep-linked standalone screens safely handle AppBar back without GoError',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final deepRoute in const <String>[
        AppRoutes.saved,
        AppRoutes.notifications,
        AppRoutes.reports,
        AppRoutes.knowledge,
        AppRoutes.profile,
        AppRoutes.admin,
      ]) {
        final router = createAppRouter(initialLocation: deepRoute);
        await tester.pumpWidget(
          LicensiaApp(key: ValueKey<String>(deepRoute), router: router),
        );
        await tester.pumpAndSettle();

        final backBtn = find.byIcon(Icons.arrow_back_rounded);
        expect(
          backBtn,
          findsOneWidget,
          reason: 'Expected AppBar back button on $deepRoute',
        );
        await tester.tap(backBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('Active Licenses'),
          findsOneWidget,
          reason: 'Deep-linked back on $deepRoute should fall back to Dashboard',
        );
        router.dispose();
      }
    },
  );
}
