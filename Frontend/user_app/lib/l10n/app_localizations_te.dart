// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'ఇణై మ్యాట్రిమోనీ';

  @override
  String get appTagline => 'నమ్మకమైన సాంప్రదాయ భారతీయ వివాహ సంబంధాలు';

  @override
  String get trustBadge => '100% ద్వంద్వ ధృవీకరణ • గోప్యతకు ప్రాధాన్యం';

  @override
  String get chooseLanguage => 'మీ భాషను ఎంచుకోండి';

  @override
  String get chooseLanguageSubtitle =>
      'మీ కుటుంబం ఇష్టపడే భాషలో ఇణై మ్యాట్రిమోనీని ఉపయోగించండి. ఎప్పుడైనా మార్చవచ్చు.';

  @override
  String get continueAction => 'కొనసాగించండి';

  @override
  String get welcomeTitle => 'మీ జీవిత భాగస్వామిని కనుగొనండి';

  @override
  String get welcomeSubtitle =>
      'గౌరవం, ధృవీకరించబడిన నమ్మకం మరియు పూర్తి సంప్రదింపు గోప్యతతో సాంప్రదాయ కుటుంబాలను కలుపుతాము.';

  @override
  String get registerFree => 'ఉచితంగా నమోదు చేసుకోండి';

  @override
  String get login => 'లాగిన్';

  @override
  String get register => 'నమోదు';

  @override
  String get createAccount => 'ఉచిత ఖాతాను సృష్టించండి';

  @override
  String get alreadyHaveAccount => 'ఖాతా ఉందా? లాగిన్ చేయండి';

  @override
  String get newToInai => 'కొత్తవారా? ఉచితంగా నమోదు చేసుకోండి';

  @override
  String get mobileNumber => 'మొబైల్ నంబర్';

  @override
  String get emailAddress => 'ఈమెయిల్ చిరునామా';

  @override
  String get password => 'పాస్‌వర్డ్';

  @override
  String get countryCode => 'కోడ్';

  @override
  String get termsConsent =>
      'నిబంధనలు, గోప్యతా విధానం మరియు కుటుంబ భద్రతా మార్గదర్శకాలకు అంగీకరిస్తున్నాను.';

  @override
  String get dualVerificationTitle => 'మీ గుర్తింపును ధృవీకరించండి';

  @override
  String get dualVerificationSubtitle =>
      'సంబంధాలను చూడడానికి ముందు మొబైల్ మరియు ఈమెయిల్ ధృవీకరణ తప్పనిసరి.';

  @override
  String get mobileVerification => 'మొబైల్ ధృవీకరణ';

  @override
  String get emailVerification => 'ఈమెయిల్ ధృవీకరణ';

  @override
  String get verifiedLabel => 'ధృవీకరించబడింది';

  @override
  String get pendingLabel => 'పెండింగ్‌లో ఉంది';

  @override
  String get sendOtp => 'OTP పంపండి';

  @override
  String get resendOtp => 'మళ్ళీ OTP పంపండి';

  @override
  String get verifyOtp => 'OTP ధృవీకరించండి';

  @override
  String get enterOtpHint => '6 అంకెల OTP నమోదు చేయండి';

  @override
  String get autofill => 'ఆటోఫిల్';

  @override
  String devOtpBanner(String code) {
    return 'DEV MODE — Twilio ఆఫ్. OTP: $code';
  }

  @override
  String get dualGateLockedNotice =>
      'మొబైల్ మరియు ఈమెయిల్ రెండూ ధృవీకరించబడే వరకు యాక్సెస్ లాక్ చేయబడింది.';

  @override
  String get continueToProfile => 'ప్రొఫైల్ సెటప్‌కు వెళ్ళండి';

  @override
  String stepOf(int current, int total) {
    return 'దశ $current / $total';
  }

  @override
  String get saveAndContinueLater => 'సేవ్ చేసి తర్వాత కొనసాగించండి';

  @override
  String get nextStep => 'తదుపరి దశ';

  @override
  String get backStep => 'వెనుకకు';

  @override
  String get finishProfile => 'ప్రొఫైల్ పూర్తి చేయండి';

  @override
  String get stepBasicDetails => 'ప్రాథమిక వివరాలు';

  @override
  String get stepReligionCulture => 'మతం మరియు సాంస్కృతిక వివరాలు';

  @override
  String get stepEducationCareer => 'విద్య మరియు ఉద్యోగం';

  @override
  String get stepFamilyAbout => 'కుటుంబం మరియు మీ గురించి';

  @override
  String get stepPhotoPreferences => 'ఫోటో మరియు భాగస్వామి ప్రాధాన్యతలు';

  @override
  String get profileCreatedFor => 'ప్రొఫైల్ ఎవరి కోసం';

  @override
  String get fullName => 'పూర్తి పేరు';

  @override
  String get gender => 'లింగం';

  @override
  String get male => 'పురుషుడు';

  @override
  String get female => 'స్త్రీ';

  @override
  String get dateOfBirth => 'పుట్టిన తేదీ';

  @override
  String get minAgeNote => 'కనీస వయస్సు: మహిళలకు 18, పురుషులకు 21 సంవత్సరాలు.';

  @override
  String get motherTongue => 'మాతృభాష';

  @override
  String get maritalStatus => 'వివాహ స్థితి';

  @override
  String get religion => 'మతం';

  @override
  String get casteCommunity => 'కులం / సమాజం';

  @override
  String get subCaste => 'ఉప కులం';

  @override
  String get gotra => 'గోత్రం';

  @override
  String get rasi => 'రాశి';

  @override
  String get nakshatra => 'నక్షత్రం';

  @override
  String get dosham => 'దోషం (కుజ / మాంగ్లిక్)';

  @override
  String get horoscopeAvailable => 'జాతకం అందుబాటులో ఉంది';

  @override
  String get openToAllCommunities => 'అన్ని కులాలకు సిద్ధంగా ఉన్నాము';

  @override
  String get sect => 'వర్గం';

  @override
  String get jamatDivision => 'జమాత్ / విభాగం';

  @override
  String get religiousPractice => 'మత ఆచరణ స్థాయి';

  @override
  String get halalPreference => 'హలాల్ ఆహార ప్రాధాన్యత';

  @override
  String get denomination => 'చర్చి వర్గం';

  @override
  String get dioceseParish => 'డయోసిస్ / పారిష్';

  @override
  String get churchInvolvement => 'చర్చి సేవలలో పాల్గొనడం';

  @override
  String get sikhCommunity => 'సిక్కు సమాజం';

  @override
  String get turbanPreference => 'టర్బన్ / అమృత్‌ధారి ప్రాధాన్యత';

  @override
  String get gurdwaraValues => 'గురుద్వారా విలువలు';

  @override
  String get jainSect => 'జైన వర్గం';

  @override
  String get jainSubSect => 'ఉప వర్గం';

  @override
  String get jainDietPreference => 'కఠిన జైన శాకాహార ప్రాధాన్యత';

  @override
  String get heritageLabel => 'వారసత్వం';

  @override
  String get culturalValues => 'సాంస్కృతిక విలువలు';

  @override
  String get qualification => 'అత్యున్నత విద్య';

  @override
  String get employedIn => 'ఉద్యోగ రంగం';

  @override
  String get occupation => 'వృత్తి';

  @override
  String get annualIncome => 'వార్షిక ఆదాయం';

  @override
  String get workLocation => 'పని నగరం / దేశం';

  @override
  String get heightLabel => 'ఎత్తు';

  @override
  String get physicalStatus => 'శారీరక స్థితి';

  @override
  String get dietLabel => 'ఆహారపు అలవాట్లు';

  @override
  String get familyType => 'కుటుంబ రకం';

  @override
  String get familyValues => 'కుటుంబ విలువలు';

  @override
  String get familyStatus => 'కుటుంబ స్థాయి';

  @override
  String get fathersOccupation => 'తండ్రి వృత్తి';

  @override
  String get mothersOccupation => 'తల్లి వృత్తి';

  @override
  String get brothers => 'సోదరులు';

  @override
  String get sisters => 'సోదరీమణులు';

  @override
  String get nativePlace => 'స్వస్థలం';

  @override
  String get aboutMe => 'నా గురించి';

  @override
  String get aboutFamily => 'నా కుటుంబం గురించి';

  @override
  String get photoPrivacy => 'ఫోటో గోప్యత';

  @override
  String get visibleToAll => 'అందరికీ కనిపిస్తుంది';

  @override
  String get verifiedMembersOnly => 'ధృవీకరించబడిన సభ్యులకు మాత్రమే';

  @override
  String get acceptedMatchesOnly => 'అంగీకరించిన సంబంధాలకు మాత్రమే';

  @override
  String get partnerPreferences => 'భాగస్వామి ప్రాధాన్యతలు';

  @override
  String get searchPlaceholder => 'ఎంపికలను వెతకండి...';

  @override
  String get navHome => 'హోమ్';

  @override
  String get navMatches => 'సంబంధాలు';

  @override
  String get navSearch => 'శోధన';

  @override
  String get navInterests => 'ఆసక్తులు';

  @override
  String get navChats => 'చాట్స్';

  @override
  String get navNotifications => 'నోటిఫికేషన్లు';

  @override
  String get navVisitors => 'ప్రొఫైల్ సందర్శకులు';

  @override
  String get navPremium => 'ప్రీమియం ప్లాన్లు';

  @override
  String get navSettings => 'సెట్టింగ్‌లు & గోప్యత';

  @override
  String get navMyProfile => 'నా ప్రొఫైల్';

  @override
  String get navHelpSafety => 'సహాయం & భద్రత';

  @override
  String get logout => 'సైన్ అవుట్';

  @override
  String get greetingPrefix => 'నమస్కారం';

  @override
  String get profileCompletion => 'ప్రొఫైల్ పూర్తి స్థాయి';

  @override
  String get interestsReceived => 'వచ్చిన ఆసక్తులు';

  @override
  String get shortlistedCount => 'షార్ట్‌లిస్ట్';

  @override
  String get profileViews => 'వీక్షణలు';

  @override
  String get goldUpgradeTitle => 'ఇణై గోల్డ్‌కు అప్‌గ్రేడ్ చేయండి';

  @override
  String get goldUpgradeSubtitle =>
      'ప్రాధాన్యత సంబంధాలు మరియు జాతక విశ్లేషణ. గోప్యత ఎప్పుడూ మీ నియంత్రణలోనే.';

  @override
  String get todaysRecommendations => 'నేటి సిఫార్సులు';

  @override
  String get newMatches => 'కొత్త సంబంధాలు';

  @override
  String get viewAll => 'అన్నీ చూడండి';

  @override
  String get allMatches => 'అన్ని సంబంధాలు';

  @override
  String get dailyPicks => 'రోజువారీ ఎంపికలు';

  @override
  String get mutualPreferences => 'పరస్పర ప్రాధాన్యతలు';

  @override
  String get searchByProfileId => 'ప్రొఫైల్ ID ద్వారా వెతకండి (IM10248)';

  @override
  String get advancedFilters => 'అధునాతన ఫిల్టర్లు';

  @override
  String get verifiedOnly => 'ధృవీకరించినవి మాత్రమే';

  @override
  String get photoOnly => 'ఫోటో ఉన్నవి మాత్రమే';

  @override
  String get applyFilters => 'ఫిల్టర్ వర్తింపజేయండి';

  @override
  String get resetFilters => 'రీసెట్';

  @override
  String get sendInterest => 'ఆసక్తి పంపండి';

  @override
  String get interestSent => 'ఆసక్తి పంపబడింది';

  @override
  String get shortlistAction => 'షార్ట్‌లిస్ట్';

  @override
  String get shortlistedLabel => 'షార్ట్‌లిస్ట్ చేయబడింది';

  @override
  String get chatAction => 'చాట్';

  @override
  String get requestContactDetails => 'సంప్రదింపు వివరాలను అభ్యర్థించండి';

  @override
  String get contactRequestPending =>
      'సంప్రదింపు అభ్యర్థన ఆమోదం కోసం వేచి ఉంది';

  @override
  String get contactDetailsPrivate => 'సంప్రదింపు వివరాలు గోప్యంగా ఉన్నాయి';

  @override
  String get contactDetailsApproved => 'సంప్రదింపు వివరాలు పంచుకోబడ్డాయి';

  @override
  String get phoneLabel => 'ఫోన్';

  @override
  String get emailLabel => 'ఈమెయిల్';

  @override
  String get compatibilityTitle => 'జాతక పొంతన';

  @override
  String get tenPoruthams => '10 పొరుతములు';

  @override
  String get ashtakoota => '36-పాయింట్ అష్టకూట';

  @override
  String get lifestyleCompatibility => 'జీవనశైలి అనుకూలత';

  @override
  String get receivedInterests => 'వచ్చినవి';

  @override
  String get sentInterests => 'పంపినవి';

  @override
  String get contactRequests => 'సంప్రదింపు అభ్యర్థనలు';

  @override
  String get activeShares => 'యాక్టివ్ షేర్లు';

  @override
  String get acceptAction => 'అంగీకరించండి';

  @override
  String get declineAction => 'తిరస్కరించండి';

  @override
  String get withdrawAction => 'ఉపసంహరించండి';

  @override
  String get approveShare => 'షేర్ ఆమోదించండి';

  @override
  String get revokeAccess => 'యాక్సెస్ రద్దు చేయండి';

  @override
  String get chatSafetyBanner =>
      'మీ భద్రత కోసం, కుటుంబాలు ఆమోదించే వరకు ఇణై మ్యాట్రిమోనీలోనే చాట్ చేయండి. డబ్బు లేదా OTP పంపకండి.';

  @override
  String get chatPiiWarning =>
      'ఆమోదానికి ముందు ఫోన్ నంబర్ లేదా ఈమెయిల్ పంచుకోవడం సురక్షితం కాదు.';

  @override
  String get typeMessageHint => 'గౌరవప్రదమైన సందేశం రాయండి...';

  @override
  String get blockUser => 'వినియోగదారుని బ్లాక్ చేయండి';

  @override
  String get reportUser => 'ఫిర్యాదు చేయండి';

  @override
  String get premiumPrivacyRule =>
      'ముఖ్య గోప్యతా నియమం: పెయిడ్ ప్లాన్లు ఇతర సభ్యుల సంప్రదింపు గోప్యతను ఎప్పటికీ అధిగమించవు.';

  @override
  String get settingsLanguage => 'యాప్ భాష';

  @override
  String get contactSharingAudit => 'సంప్రదింపు షేరింగ్ ఆడిట్';

  @override
  String get blockedUsers => 'బ్లాక్ చేసినవారు';

  @override
  String get hideAccount => 'ప్రొఫైల్‌ను తాత్కాలికంగా దాచండి';

  @override
  String get deleteAccount => 'ఖాతాను తొలగించండి';

  @override
  String get safetyChecklist => 'సాంప్రదాయ కుటుంబ భద్రతా చెక్‌లిస్ట్';

  @override
  String get reportFraud => 'మోసం / దుర్వినియోగం ఫిర్యాదు';

  @override
  String get faqsTitle => 'తరచుగా అడిగే ప్రశ్నలు';

  @override
  String get contactSupport => 'సపోర్ట్‌ను సంప్రదించండి';

  @override
  String get createdByLabel => 'సృష్టించినవారు';

  @override
  String get educationCareer => 'విద్య & ఉద్యోగం';

  @override
  String get familyDetails => 'కుటుంబ వివరాలు';

  @override
  String get partnerMatch => 'భాగస్వామి ప్రాధాన్యత మ్యాచ్';
}
