import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:inai_matrimony_admin/core/models/admin_models.dart';
import 'package:inai_matrimony_admin/core/providers/admin_providers.dart';
import 'package:inai_matrimony_admin/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Desktop-width guard blocks viewport < 900px with Desktop Browser Required notice',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(640, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: InaiAdminApp()));
      await tester.pumpAndSettle();

      expect(find.text('Desktop Browser Required'), findsOneWidget);
      expect(
        find.textContaining(
          'Admin Portal requires a desktop browser (minimum width 900px)',
        ),
        findsOneWidget,
      );
      expect(find.text('Admin Sign In'), findsNothing);
    },
  );

  testWidgets(
    'Admin Login screen renders at desktop width (1280x800)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: InaiAdminApp()));
      await tester.pumpAndSettle();

      expect(find.text('Desktop Browser Required'), findsNothing);
      expect(find.text('Admin Sign In'), findsOneWidget);
      expect(find.text('Sign In to Admin Portal'), findsOneWidget);
      expect(find.text('SUPER_ADMIN'), findsOneWidget);
      expect(find.text('MODERATOR'), findsOneWidget);
      expect(find.text('SUPPORT_AGENT'), findsOneWidget);
    },
  );

  testWidgets(
    'Executive Dashboard renders KPI cards and Twilio Verification status at desktop width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      const mockAdminSession = AdminSession(
        token: 'test-token',
        email: 'superadmin@inaimatrimony.in',
        fullName: 'Lakshmi Narayanan',
        role: 'SUPER_ADMIN',
        isMockSession: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialAdminSessionProvider.overrideWithValue(mockAdminSession),
          ],
          child: const InaiAdminApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Shell & Header status indicators
      expect(find.text('Executive Overview'), findsOneWidget);
      expect(find.text('SUPER_ADMIN'), findsOneWidget);
      expect(find.text('Twilio Verification: OFF'), findsOneWidget);
      expect(find.text('Environment: DEV'), findsOneWidget);

      // KPI Cards
      expect(find.text('Total Registered Users'), findsOneWidget);
      expect(find.text('Dual-Verified Users'), findsOneWidget);
      expect(find.text('Pending Verification'), findsOneWidget);
      expect(find.text('Active Chats Today'), findsOneWidget);
      expect(find.text('Contact Share Requests'), findsOneWidget);
      expect(find.text('Open Abuse Reports'), findsOneWidget);

      // Distribution Charts
      expect(find.text('Registrations by Religion'), findsOneWidget);
      expect(find.text('Registrations by Language'), findsOneWidget);
      expect(find.text('Registrations by Gender'), findsOneWidget);

      // Navigate across Admin modules via sidebar to verify clean desktop rendering
      await tester.tap(find.text('User Directory'));
      await tester.pumpAndSettle();
      expect(find.text('User & Profile Directory'), findsWidgets);

      await tester.tap(find.text('Photo Moderation'));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Photo Moderation Queue'), findsWidgets);

      await tester.tap(find.text('Abuse Reports'));
      await tester.pumpAndSettle();
      expect(find.text('Trust, Safety & Abuse Reports Queue'), findsOneWidget);

      await tester.tap(find.text('Master Data & i18n'));
      await tester.pumpAndSettle();
      expect(find.text('Add Locale'), findsOneWidget);

      await tester.tap(find.text('Config & Audit Logs'));
      await tester.pumpAndSettle();
      expect(
        find.text('System Configuration & Immutable Audit Logs'),
        findsOneWidget,
      );
    },
  );
}
