import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:inai_matrimony_user/core/models/models.dart';
import 'package:inai_matrimony_user/core/providers/app_providers.dart';
import 'package:inai_matrimony_user/core/theme/inai_theme.dart';
import 'package:inai_matrimony_user/core/widgets/contact_details_card.dart';
import 'package:inai_matrimony_user/features/auth_verification/verification_gate_screen.dart';
import 'package:inai_matrimony_user/features/onboarding/language_screen.dart';
import 'package:inai_matrimony_user/features/profile_wizard/profile_wizard_screen.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithL10n(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: Consumer(
      builder: (context, ref, _) {
        final locale = ref.watch(localeProvider);
        return MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: InaiTheme.buildTheme(locale.languageCode),
          home: child,
        );
      },
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Screen 02 shows all 6 native languages and switches locale live',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapWithL10n(const LanguageScreen()));
    await tester.pumpAndSettle();

    // All 6 native scripts visible.
    expect(find.text('English'), findsWidgets);
    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('తెలుగు'), findsOneWidget);
    expect(find.text('മലയാളം'), findsOneWidget);
    expect(find.text('ಕನ್ನಡ'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);

    // Initially English heading.
    expect(find.text('Choose Your Language'), findsOneWidget);

    // Tap Tamil card -> switches live to Tamil.
    await tester.tap(find.byKey(const Key('lang_card_ta')));
    await tester.pumpAndSettle();
    expect(find.text('உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்'), findsOneWidget);

    // Tap Hindi card -> switches live to Hindi.
    await tester.tap(find.byKey(const Key('lang_card_hi')));
    await tester.pumpAndSettle();
    expect(find.text('अपनी भाषा चुनें'), findsOneWidget);
  });

  testWidgets('Screen 05 shows Soft Turmeric Amber Dev OTP banner and Autofill works',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrapWithL10n(
        const VerificationGateScreen(),
        overrides: [
          authProvider.overrideWith(
            (ref) => AuthNotifier(
              ref,
              const AuthState(
                isAuthenticated: true,
                mobileVerified: false,
                emailVerified: false,
                mobileDevOtp: '482916',
                emailDevOtp: '739104',
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Soft Turmeric Amber Dev OTP banners rendered.
    expect(find.text('DEV MODE — Twilio Off. Use OTP: 482916'), findsOneWidget);
    expect(find.text('DEV MODE — Twilio Off. Use OTP: 739104'), findsOneWidget);

    // Verify banner uses Soft Turmeric Amber background #FFF6DB.
    final amberContainer = tester.widgetList<Container>(find.byType(Container)).any(
          (c) =>
              c.decoration is BoxDecoration &&
              (c.decoration as BoxDecoration).color == InaiColors.amberBg,
        );
    expect(amberContainer, isTrue);

    // Tap first Autofill button (Mobile OTP) and confirm field populated.
    await tester.tap(find.text('Autofill').first);
    await tester.pump();
    final mobileField =
        tester.widget<TextField>(find.byKey(const Key('mobile_otp_field')));
    expect(mobileField.controller?.text, '482916');

    // Tap second Autofill button (Email OTP) and confirm field populated.
    await tester.tap(find.text('Autofill').last);
    await tester.pump();
    final emailField =
        tester.widget<TextField>(find.byKey(const Key('email_otp_field')));
    expect(emailField.controller?.text, '739104');
  });

  testWidgets(
      'Screen 07 shows Hindu horoscope fields for Hindu and hides them for Muslim & Christian',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final subCasteCtrl = TextEditingController();
    final gotraCtrl = TextEditingController();
    final jamatCtrl = TextEditingController();
    final dioceseCtrl = TextEditingController();
    addTearDown(() {
      subCasteCtrl.dispose();
      gotraCtrl.dispose();
      jamatCtrl.dispose();
      dioceseCtrl.dispose();
    });

    await tester.pumpWidget(
      _wrapWithL10n(
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Consumer(
              builder: (context, ref, _) {
                final draft = ref.watch(profileDraftProvider);
                return ReligionCulturalStepForm(
                  draft: draft,
                  subCasteCtrl: subCasteCtrl,
                  gotraCtrl: gotraCtrl,
                  jamatCtrl: jamatCtrl,
                  dioceseCtrl: dioceseCtrl,
                  onUpdate: (fn) => ref.read(profileDraftProvider.notifier).update(fn),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Hindu (default): Rasi, Nakshatra, Dosham visible.
    expect(find.text('Rasi (Moon Sign)'), findsOneWidget);
    expect(find.text('Nakshatra (Star)'), findsOneWidget);
    expect(find.text('Dosham (Chevvai / Manglik)'), findsOneWidget);

    // Switch to Muslim: Hindu horoscope fields hidden, Sect/Halal visible.
    await tester.tap(find.byKey(const Key('religion_chip_Muslim')));
    await tester.pumpAndSettle();
    expect(find.text('Rasi (Moon Sign)'), findsNothing);
    expect(find.text('Nakshatra (Star)'), findsNothing);
    expect(find.text('Dosham (Chevvai / Manglik)'), findsNothing);
    expect(find.text('Sect'), findsOneWidget);
    expect(find.text('Halal Dietary Preference'), findsOneWidget);

    // Switch to Christian: Hindu horoscope fields hidden, Denomination/Diocese visible.
    await tester.tap(find.byKey(const Key('religion_chip_Christian')));
    await tester.pumpAndSettle();
    expect(find.text('Rasi (Moon Sign)'), findsNothing);
    expect(find.text('Nakshatra (Star)'), findsNothing);
    expect(find.text('Dosham (Chevvai / Manglik)'), findsNothing);
    expect(find.text('Denomination'), findsOneWidget);
    expect(find.text('Diocese / Parish'), findsOneWidget);
  });

  testWidgets(
      'Privacy-Gated Contact Details Card masks contact when hidden and reveals when approved',
      (tester) async {
    const baseProfile = MatchProfile(
      profileCode: 'IM10999',
      fullName: 'Ananya Krishnan',
      initials: 'AK',
      age: 26,
      heightDisplay: "5' 4\" (163 cm)",
      heightCm: 163,
      religion: 'Hindu',
      community: 'Iyer',
      motherTongue: 'Tamil',
      maritalStatus: 'Never Married',
      education: 'M.S. CS',
      occupation: 'Engineer',
      income: '₹20L - ₹30L',
      city: 'Chennai',
      state: 'Tamil Nadu',
      nativePlace: 'Thanjavur',
      familyType: 'Nuclear',
      familyValues: 'Traditional',
      fathersOccupation: 'CA',
      mothersOccupation: 'Teacher',
      siblingsText: '1 Brother',
      diet: 'Vegetarian',
      createdBy: 'Parent',
      about: 'Family-oriented engineer.',
      maskedPhone: '+91 XXXXX XXXXX',
      maskedEmail: 'a***@***.com',
      realPhone: '+91 98402 77881',
      realEmail: 'ananya.krishnan@example.com',
      contactVisible: false,
      contactStatus: ContactShareStatus.none,
    );

    // Case 1: Hidden (contactVisible == false)
    await tester.pumpWidget(
      _wrapWithL10n(
        Scaffold(
          body: ContactDetailsCard(
            profile: baseProfile,
            onRequestContact: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('+91 XXXXX XXXXX'), findsOneWidget);
    expect(find.text('a***@***.com'), findsOneWidget);
    expect(find.text('+91 98402 77881'), findsNothing);
    expect(find.text('ananya.krishnan@example.com'), findsNothing);
    expect(find.text('Request Contact Details'), findsOneWidget);

    // Case 2: Approved (contactVisible == true)
    await tester.pumpWidget(
      _wrapWithL10n(
        Scaffold(
          body: ContactDetailsCard(
            profile: baseProfile.copyWith(
              contactVisible: true,
              contactStatus: ContactShareStatus.approved,
            ),
            onRequestContact: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('+91 98402 77881'), findsOneWidget);
    expect(find.text('ananya.krishnan@example.com'), findsOneWidget);
    expect(find.text('+91 XXXXX XXXXX'), findsNothing);
    expect(find.text('a***@***.com'), findsNothing);
    expect(find.text('Contact Details Shared (Approved)'), findsOneWidget);
  });
}
