// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appTitle => 'ಇಣೈ ಮ್ಯಾಟ್ರಿಮೋನಿ';

  @override
  String get appTagline => 'ನಂಬಿಕಸ್ಥ ಸಾಂಪ್ರದಾಯಿಕ ಭಾರತೀಯ ವಿವಾಹ ಸಂಬಂಧಗಳು';

  @override
  String get trustBadge => '100% ದ್ವಿ-ಪರಿಶೀಲಿತ • ಗೌಪ್ಯತೆಗೆ ಆದ್ಯತೆ';

  @override
  String get chooseLanguage => 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get chooseLanguageSubtitle =>
      'ನಿಮ್ಮ ಕುಟುಂಬ ಇಷ್ಟಪಡುವ ಭಾಷೆಯಲ್ಲಿ ಇಣೈ ಮ್ಯಾಟ್ರಿಮೋನಿ ಬಳಸಿ. ಯಾವಾಗ ಬೇಕಾದರೂ ಬದಲಿಸಬಹುದು.';

  @override
  String get continueAction => 'ಮುಂದುವರಿಸಿ';

  @override
  String get welcomeTitle => 'ನಿಮ್ಮ ಜೀವನ ಸಂಗಾತಿಯನ್ನು ಹುಡುಕಿ';

  @override
  String get welcomeSubtitle =>
      'ಗೌರವ, ಪರಿಶೀಲಿತ ನಂಬಿಕೆ ಮತ್ತು ಸಂಪೂರ್ಣ ಸಂಪರ್ಕ ಗೌಪ್ಯತೆಯೊಂದಿಗೆ ಸಾಂಪ್ರದಾಯಿಕ ಕುಟುಂಬಗಳನ್ನು ಜೋಡಿಸುತ್ತೇವೆ.';

  @override
  String get registerFree => 'ಉಚಿತವಾಗಿ ನೋಂದಾಯಿಸಿ';

  @override
  String get login => 'ಲಾಗಿನ್';

  @override
  String get register => 'ನೋಂದಣಿ';

  @override
  String get createAccount => 'ಉಚಿತ ಖಾತೆ ತೆರೆಯಿರಿ';

  @override
  String get alreadyHaveAccount => 'ಖಾತೆ ಇದೆಯೇ? ಲಾಗಿನ್ ಮಾಡಿ';

  @override
  String get newToInai => 'ಹೊಸಬರೇ? ಉಚಿತವಾಗಿ ನೋಂದಾಯಿಸಿ';

  @override
  String get mobileNumber => 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ';

  @override
  String get emailAddress => 'ಇಮೇಲ್ ವಿಳಾಸ';

  @override
  String get password => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get countryCode => 'ಕೋಡ್';

  @override
  String get termsConsent =>
      'ನಿಯಮಗಳು, ಗೌಪ್ಯತಾ ನೀತಿ ಮತ್ತು ಕುಟುಂಬ ಸುರಕ್ಷತಾ ಮಾರ್ಗಸೂಚಿಗಳಿಗೆ ಒಪ್ಪುತ್ತೇನೆ.';

  @override
  String get dualVerificationTitle => 'ನಿಮ್ಮ ಗುರುತನ್ನು ಪರಿಶೀಲಿಸಿ';

  @override
  String get dualVerificationSubtitle =>
      'ಸಂಬಂಧಗಳನ್ನು ನೋಡುವ ಮೊದಲು ಮೊಬೈಲ್ ಮತ್ತು ಇಮೇಲ್ ಪರಿಶೀಲನೆ ಕಡ್ಡಾಯ.';

  @override
  String get mobileVerification => 'ಮೊಬೈಲ್ ಪರಿಶೀಲನೆ';

  @override
  String get emailVerification => 'ಇಮೇಲ್ ಪರಿಶೀಲನೆ';

  @override
  String get verifiedLabel => 'ಪರಿಶೀಲಿಸಲಾಗಿದೆ';

  @override
  String get pendingLabel => 'ಬಾಕಿ ಇದೆ';

  @override
  String get sendOtp => 'OTP ಕಳುಹಿಸಿ';

  @override
  String get resendOtp => 'ಮತ್ತೆ OTP ಕಳುಹಿಸಿ';

  @override
  String get verifyOtp => 'OTP ಪರಿಶೀಲಿಸಿ';

  @override
  String get enterOtpHint => '6 ಅಂಕಿಯ OTP ನಮೂದಿಸಿ';

  @override
  String get autofill => 'ಆಟೋಫಿಲ್';

  @override
  String devOtpBanner(String code) {
    return 'DEV MODE — Twilio ಆಫ್. OTP: $code';
  }

  @override
  String get dualGateLockedNotice =>
      'ಮೊಬೈಲ್ ಮತ್ತು ಇಮೇಲ್ ಎರಡೂ ಪರಿಶೀಲಿಸುವವರೆಗೆ ಪ್ರವೇಶ ಲಾಕ್ ಆಗಿರುತ್ತದೆ.';

  @override
  String get continueToProfile => 'ಪ್ರೊಫೈಲ್ ಸೆಟಪ್‌ಗೆ ಮುಂದುವರಿಯಿರಿ';

  @override
  String stepOf(int current, int total) {
    return 'ಹಂತ $current / $total';
  }

  @override
  String get saveAndContinueLater => 'ಉಳಿಸಿ ನಂತರ ಮುಂದುವರಿಸಿ';

  @override
  String get nextStep => 'ಮುಂದಿನ ಹಂತ';

  @override
  String get backStep => 'ಹಿಂದೆ';

  @override
  String get finishProfile => 'ಪ್ರೊಫೈಲ್ ಪೂರ್ಣಗೊಳಿಸಿ';

  @override
  String get stepBasicDetails => 'ಮೂಲ ವಿವರಗಳು';

  @override
  String get stepReligionCulture => 'ಧರ್ಮ ಮತ್ತು ಸಾಂಸ್ಕೃತಿಕ ವಿವರಗಳು';

  @override
  String get stepEducationCareer => 'ಶಿಕ್ಷಣ ಮತ್ತು ವೃತ್ತಿ';

  @override
  String get stepFamilyAbout => 'ಕುಟುಂಬ ಮತ್ತು ನಿಮ್ಮ ಬಗ್ಗೆ';

  @override
  String get stepPhotoPreferences => 'ಫೋಟೋ ಮತ್ತು ಸಂಗಾತಿ ಆದ್ಯತೆಗಳು';

  @override
  String get profileCreatedFor => 'ಪ್ರೊಫೈಲ್ ಯಾರಿಗಾಗಿ';

  @override
  String get fullName => 'ಪೂರ್ಣ ಹೆಸರು';

  @override
  String get gender => 'ಲಿಂಗ';

  @override
  String get male => 'ಪುರುಷ';

  @override
  String get female => 'ಮಹಿಳೆ';

  @override
  String get dateOfBirth => 'ಜನ್ಮ ದಿನಾಂಕ';

  @override
  String get minAgeNote =>
      'ಕನಿಷ್ಠ ವಯಸ್ಸು: ಮಹಿಳೆಯರಿಗೆ 18, ಪುರುಷರಿಗೆ 21 ವರ್ಷಗಳು.';

  @override
  String get motherTongue => 'ಮಾತೃಭಾಷೆ';

  @override
  String get maritalStatus => 'ವೈವಾಹಿಕ ಸ್ಥಿತಿ';

  @override
  String get religion => 'ಧರ್ಮ';

  @override
  String get casteCommunity => 'ಜಾತಿ / ಸಮುದಾಯ';

  @override
  String get subCaste => 'ಉಪಜಾತಿ';

  @override
  String get gotra => 'ಗೋತ್ರ';

  @override
  String get rasi => 'ರಾಶಿ';

  @override
  String get nakshatra => 'ನಕ್ಷತ್ರ';

  @override
  String get dosham => 'ದೋಷ (ಕುಜ / ಮಾಂಗ್ಲಿಕ್)';

  @override
  String get horoscopeAvailable => 'ಜಾತಕ ಲಭ್ಯವಿದೆ';

  @override
  String get openToAllCommunities => 'ಎಲ್ಲಾ ಸಮುದಾಯಗಳಿಗೆ ಮುಕ್ತವಾಗಿದೆ';

  @override
  String get sect => 'ಪಂಥ';

  @override
  String get jamatDivision => 'ಜಮಾತ್ / ವಿಭಾಗ';

  @override
  String get religiousPractice => 'ಧಾರ್ಮಿಕ ಆಚರಣೆಯ ಮಟ್ಟ';

  @override
  String get halalPreference => 'ಹಲಾಲ್ ಆಹಾರ ಆದ್ಯತೆ';

  @override
  String get denomination => 'ಚರ್ಚ್ ಪಂಥ';

  @override
  String get dioceseParish => 'ಡಯೋಸಿಸ್ / ಪ್ಯಾರಿಶ್';

  @override
  String get churchInvolvement => 'ಚರ್ಚ್ ಭಾಗವಹಿಸುವಿಕೆ';

  @override
  String get sikhCommunity => 'ಸಿಖ್ ಸಮುದಾಯ';

  @override
  String get turbanPreference => 'ಟರ್ಬನ್ / ಅಮೃತ್‌ಧಾರಿ ಆದ್ಯತೆ';

  @override
  String get gurdwaraValues => 'ಗುರುದ್ವಾರ ಮೌಲ್ಯಗಳು';

  @override
  String get jainSect => 'ಜೈನ ಪಂಥ';

  @override
  String get jainSubSect => 'ಉಪಪಂಥ';

  @override
  String get jainDietPreference => 'ಕಟ್ಟುನಿಟ್ಟಾದ ಜೈನ ಸಸ್ಯಾಹಾರ ಆದ್ಯತೆ';

  @override
  String get heritageLabel => 'ಪರಂಪರೆ';

  @override
  String get culturalValues => 'ಸಾಂಸ್ಕೃತಿಕ ಮೌಲ್ಯಗಳು';

  @override
  String get qualification => 'ಉನ್ನತ ವಿದ್ಯಾರ್ಹತೆ';

  @override
  String get employedIn => 'ಉದ್ಯೋಗ ಕ್ಷೇತ್ರ';

  @override
  String get occupation => 'ವೃತ್ತಿ';

  @override
  String get annualIncome => 'ವಾರ್ಷಿಕ ಆದಾಯ';

  @override
  String get workLocation => 'ಕೆಲಸದ ನಗರ / ದೇಶ';

  @override
  String get heightLabel => 'ಎತ್ತರ';

  @override
  String get physicalStatus => 'ದೈಹಿಕ ಸ್ಥಿತಿ';

  @override
  String get dietLabel => 'ಆಹಾರ ಪದ್ಧತಿ';

  @override
  String get familyType => 'ಕುಟುಂಬದ ವಿಧ';

  @override
  String get familyValues => 'ಕುಟುಂಬ ಮೌಲ್ಯಗಳು';

  @override
  String get familyStatus => 'ಕುಟುಂಬ ಸ್ಥಿತಿ';

  @override
  String get fathersOccupation => 'ತಂದೆಯ ವೃತ್ತಿ';

  @override
  String get mothersOccupation => 'ತಾಯಿಯ ವೃತ್ತಿ';

  @override
  String get brothers => 'ಸಹೋದರರು';

  @override
  String get sisters => 'ಸಹೋದರಿಯರು';

  @override
  String get nativePlace => 'ಮೂಲ ಊರು';

  @override
  String get aboutMe => 'ನನ್ನ ಬಗ್ಗೆ';

  @override
  String get aboutFamily => 'ನನ್ನ ಕುಟುಂಬದ ಬಗ್ಗೆ';

  @override
  String get photoPrivacy => 'ಫೋಟೋ ಗೌಪ್ಯತೆ';

  @override
  String get visibleToAll => 'ಎಲ್ಲರಿಗೂ ಗೋಚರಿಸುತ್ತದೆ';

  @override
  String get verifiedMembersOnly => 'ಪರಿಶೀಲಿತ ಸದಸ್ಯರಿಗೆ ಮಾತ್ರ';

  @override
  String get acceptedMatchesOnly => 'ಒಪ್ಪಿಕೊಂಡ ಸಂಬಂಧಗಳಿಗೆ ಮಾತ್ರ';

  @override
  String get partnerPreferences => 'ಸಂಗಾತಿ ಆದ್ಯತೆಗಳು';

  @override
  String get searchPlaceholder => 'ಹುಡುಕಿ...';

  @override
  String get navHome => 'ಮುಖಪುಟ';

  @override
  String get navMatches => 'ಸಂಬಂಧಗಳು';

  @override
  String get navSearch => 'ಹುಡುಕಾಟ';

  @override
  String get navInterests => 'ಆಸಕ್ತಿಗಳು';

  @override
  String get navChats => 'ಚಾಟ್‌ಗಳು';

  @override
  String get navNotifications => 'ಅಧಿಸೂಚನೆಗಳು';

  @override
  String get navVisitors => 'ಸಂದರ್ಶಕರು';

  @override
  String get navPremium => 'ಪ್ರೀಮಿಯಂ ಯೋಜನೆಗಳು';

  @override
  String get navSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು & ಗೌಪ್ಯತೆ';

  @override
  String get navMyProfile => 'ನನ್ನ ಪ್ರೊಫೈಲ್';

  @override
  String get navHelpSafety => 'ಸಹಾಯ & ಸುರಕ್ಷತೆ';

  @override
  String get logout => 'ಸೈನ್ ಔಟ್';

  @override
  String get greetingPrefix => 'ನಮಸ್ಕಾರ';

  @override
  String get profileCompletion => 'ಪ್ರೊಫೈಲ್ ಪೂರ್ಣತೆ';

  @override
  String get interestsReceived => 'ಬಂದ ಆಸಕ್ತಿಗಳು';

  @override
  String get shortlistedCount => 'ಶಾರ್ಟ್‌ಲಿಸ್ಟ್';

  @override
  String get profileViews => 'ವೀಕ್ಷಣೆಗಳು';

  @override
  String get goldUpgradeTitle => 'ಇಣೈ ಗೋಲ್ಡ್‌ಗೆ ಅಪ್‌ಗ್ರೇಡ್ ಮಾಡಿ';

  @override
  String get goldUpgradeSubtitle =>
      'ಆದ್ಯತಾ ಸಂಬಂಧಗಳು ಮತ್ತು ಜಾತಕ ವಿಶ್ಲೇಷಣೆ. ಗೌಪ್ಯತೆ ಯಾವಾಗಲೂ ನಿಮ್ಮ ನಿಯಂತ್ರಣದಲ್ಲಿ.';

  @override
  String get todaysRecommendations => 'ಇಂದಿನ ಶಿಫಾರಸುಗಳು';

  @override
  String get newMatches => 'ಹೊಸ ಸಂಬಂಧಗಳು';

  @override
  String get viewAll => 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ';

  @override
  String get allMatches => 'ಎಲ್ಲಾ ಸಂಬಂಧಗಳು';

  @override
  String get dailyPicks => 'ದೈನಂದಿನ ಆಯ್ಕೆಗಳು';

  @override
  String get mutualPreferences => 'ಪರಸ್ಪರ ಆದ್ಯತೆಗಳು';

  @override
  String get searchByProfileId => 'ಪ್ರೊಫೈಲ್ ID ಹುಡುಕಿ (IM10248)';

  @override
  String get advancedFilters => 'ಸುಧಾರಿತ ಫಿಲ್ಟರ್‌ಗಳು';

  @override
  String get verifiedOnly => 'ಪರಿಶೀಲಿತ ಮಾತ್ರ';

  @override
  String get photoOnly => 'ಫೋಟೋ ಇರುವವು ಮಾತ್ರ';

  @override
  String get applyFilters => 'ಅನ್ವಯಿಸಿ';

  @override
  String get resetFilters => 'ಮರುಹೊಂದಿಸಿ';

  @override
  String get sendInterest => 'ಆಸಕ್ತಿ ಕಳುಹಿಸಿ';

  @override
  String get interestSent => 'ಆಸಕ್ತಿ ಕಳುಹಿಸಲಾಗಿದೆ';

  @override
  String get shortlistAction => 'ಶಾರ್ಟ್‌ಲಿಸ್ಟ್';

  @override
  String get shortlistedLabel => 'ಶಾರ್ಟ್‌ಲಿಸ್ಟ್ ಆಗಿದೆ';

  @override
  String get chatAction => 'ಚಾಟ್';

  @override
  String get requestContactDetails => 'ಸಂಪರ್ಕ ವಿವರಗಳನ್ನು ಕೇಳಿ';

  @override
  String get contactRequestPending => 'ಸಂಪರ್ಕ ವಿನಂತಿ ಅನುಮೋದನೆಗೆ ಬಾಕಿ ಇದೆ';

  @override
  String get contactDetailsPrivate => 'ಸಂಪರ್ಕ ವಿವರಗಳು ಖಾಸಗಿಯಾಗಿವೆ';

  @override
  String get contactDetailsApproved => 'ಸಂಪರ್ಕ ವಿವರಗಳನ್ನು ಹಂಚಿಕೊಳ್ಳಲಾಗಿದೆ';

  @override
  String get phoneLabel => 'ಫೋನ್';

  @override
  String get emailLabel => 'ಇಮೇಲ್';

  @override
  String get compatibilityTitle => 'ಜಾತಕ ಹೊಂದಾಣಿಕೆ';

  @override
  String get tenPoruthams => '10 ಪೊರುತಂ';

  @override
  String get ashtakoota => '36-ಅಂಕ ಅಷ್ಟಕೂಟ';

  @override
  String get lifestyleCompatibility => 'ಜೀವನಶೈಲಿ ಹೊಂದಾಣಿಕೆ';

  @override
  String get receivedInterests => 'ಬಂದವು';

  @override
  String get sentInterests => 'ಕಳುಹಿಸಿದವು';

  @override
  String get contactRequests => 'ಸಂಪರ್ಕ ವಿನಂತಿಗಳು';

  @override
  String get activeShares => 'ಸಕ್ರಿಯ ಹಂಚಿಕೆಗಳು';

  @override
  String get acceptAction => 'ಒಪ್ಪಿಕೊಳ್ಳಿ';

  @override
  String get declineAction => 'ತಿರಸ್ಕರಿಸಿ';

  @override
  String get withdrawAction => 'ಹಿಂಪಡೆಯಿರಿ';

  @override
  String get approveShare => 'ಹಂಚಿಕೆ ಅನುಮೋದಿಸಿ';

  @override
  String get revokeAccess => 'ಪ್ರವೇಶ ರದ್ದುಗೊಳಿಸಿ';

  @override
  String get chatSafetyBanner =>
      'ಸುರಕ್ಷತೆಗಾಗಿ, ಕುಟುಂಬಗಳು ಅನುಮೋದಿಸುವವರೆಗೆ ಇಲ್ಲೇ ಸಂಭಾಷಣೆ ನಡೆಸಿ. ಹಣ ಅಥವಾ OTP ಕಳುಹಿಸಬೇಡಿ.';

  @override
  String get chatPiiWarning =>
      'ಅನುಮೋದನೆಯ ಮೊದಲು ಫೋನ್ ಸಂಖ್ಯೆ ಅಥವಾ ಇಮೇಲ್ ಹಂಚಿಕೊಳ್ಳುವುದು ಸುರಕ್ಷಿತವಲ್ಲ.';

  @override
  String get typeMessageHint => 'ಗೌರವಯುತ ಸಂದೇಶ ಬರೆಯಿರಿ...';

  @override
  String get blockUser => 'ನಿರ್ಬಂಧಿಸಿ';

  @override
  String get reportUser => 'ವರದಿ ಮಾಡಿ';

  @override
  String get premiumPrivacyRule =>
      'ಪ್ರಮುಖ ಗೌಪ್ಯತಾ ನಿಯಮ: ಪಾವತಿಸಿದ ಯೋಜನೆಗಳು ಎಂದಿಗೂ ಇತರರ ಸಂಪರ್ಕ ಗೌಪ್ಯತೆಯನ್ನು ಮೀರುವುದಿಲ್ಲ.';

  @override
  String get settingsLanguage => 'ಭಾಷೆ';

  @override
  String get contactSharingAudit => 'ಸಂಪರ್ಕ ಹಂಚಿಕೆ ಆಡಿಟ್';

  @override
  String get blockedUsers => 'ನಿರ್ಬಂಧಿತ ಬಳಕೆದಾರರು';

  @override
  String get hideAccount => 'ಪ್ರೊಫೈಲ್ ತಾತ್ಕಾಲಿಕವಾಗಿ ಮರೆಮಾಡಿ';

  @override
  String get deleteAccount => 'ಖಾತೆ ಅಳಿಸಿ';

  @override
  String get safetyChecklist => 'ಸಾಂಪ್ರದಾಯಿಕ ಕುಟುಂಬ ಸುರಕ್ಷತಾ ಪಟ್ಟಿ';

  @override
  String get reportFraud => 'ವಂಚನೆ ವರದಿ ಮಾಡಿ';

  @override
  String get faqsTitle => 'ಪದೇ ಪದೇ ಕೇಳುವ ಪ್ರಶ್ನೆಗಳು';

  @override
  String get contactSupport => 'ಸಹಾಯ ಕೇಂದ್ರ';

  @override
  String get createdByLabel => 'ರಚಿಸಿದವರು';

  @override
  String get educationCareer => 'ಶಿಕ್ಷಣ & ವೃತ್ತಿ';

  @override
  String get familyDetails => 'ಕುಟುಂಬ ವಿವರಗಳು';

  @override
  String get partnerMatch => 'ಸಂಗಾತಿ ಆದ್ಯತೆ ಹೊಂದಾಣಿಕೆ';
}
