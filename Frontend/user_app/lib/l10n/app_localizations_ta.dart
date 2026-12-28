// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'இணை திருமண தகவல் மையம்';

  @override
  String get appTagline => 'நம்பகமான பாரம்பரிய இந்திய திருமணத் தொடர்புகள்';

  @override
  String get trustBadge => '100% இரட்டை சரிபார்ப்பு • தனியுரிமை முதன்மை';

  @override
  String get chooseLanguage => 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get chooseLanguageSubtitle =>
      'உங்கள் குடும்பம் விரும்பும் மொழியில் இணை மேட்ரிமோனியைப் பயன்படுத்துங்கள். எப்போது வேண்டுமானாலும் மாற்றலாம்.';

  @override
  String get continueAction => 'தொடரவும்';

  @override
  String get welcomeTitle => 'உங்கள் வாழ்க்கைத் துணையைக் கண்டறியுங்கள்';

  @override
  String get welcomeSubtitle =>
      'கண்ணியம், சரிபார்க்கப்பட்ட நம்பிக்கை மற்றும் முழு தொடர்பு தனியுரிமையுடன் பாரம்பரிய குடும்பங்களை இணைக்கிறோம்.';

  @override
  String get registerFree => 'இலவசமாகப் பதிவு செய்க';

  @override
  String get login => 'உள்நுழைக';

  @override
  String get register => 'பதிவு செய்க';

  @override
  String get createAccount => 'இலவச கணக்கை உருவாக்குக';

  @override
  String get alreadyHaveAccount => 'ஏற்கனவே கணக்கு உள்ளதா? உள்நுழைக';

  @override
  String get newToInai => 'புதிய பயனரா? இலவசமாகப் பதிவு செய்க';

  @override
  String get mobileNumber => 'கைபேசி எண்';

  @override
  String get emailAddress => 'மின்னஞ்சல் முகவரி';

  @override
  String get password => 'கடவுச்சொல்';

  @override
  String get countryCode => 'குறியீடு';

  @override
  String get termsConsent =>
      'விதிமுறைகள், தனியுரிமைக் கொள்கை மற்றும் குடும்ப பாதுகாப்பு வழிகாட்டுதல்களுக்கு ஒப்புக்கொள்கிறேன்.';

  @override
  String get dualVerificationTitle => 'உங்கள் அடையாளத்தைச் சரிபார்க்கவும்';

  @override
  String get dualVerificationSubtitle =>
      'வரன்களைப் பார்ப்பதற்கு முன் கைபேசி மற்றும் மின்னஞ்சல் சரிபார்ப்பு அவசியம்.';

  @override
  String get mobileVerification => 'கைபேசி சரிபார்ப்பு';

  @override
  String get emailVerification => 'மின்னஞ்சல் சரிபார்ப்பு';

  @override
  String get verifiedLabel => 'சரிபார்க்கப்பட்டது';

  @override
  String get pendingLabel => 'நிலுவையில் உள்ளது';

  @override
  String get sendOtp => 'OTP அனுப்பு';

  @override
  String get resendOtp => 'மீண்டும் OTP அனுப்பு';

  @override
  String get verifyOtp => 'OTP சரிபார்க்கவும்';

  @override
  String get enterOtpHint => '6 இலக்க OTP-ஐ உள்ளிடவும்';

  @override
  String get autofill => 'தானியங்கி நிரப்பு';

  @override
  String devOtpBanner(String code) {
    return 'DEV MODE — Twilio முடக்கம். OTP: $code';
  }

  @override
  String get dualGateLockedNotice =>
      'கைபேசி மற்றும் மின்னஞ்சல் இரண்டும் சரிபார்க்கப்படும் வரை அணுகல் பூட்டப்பட்டுள்ளது.';

  @override
  String get continueToProfile => 'சுயவிவர அமைப்பிற்குச் செல்லவும்';

  @override
  String stepOf(int current, int total) {
    return 'படி $current / $total';
  }

  @override
  String get saveAndContinueLater => 'சேமித்து பின்னர் தொடரவும்';

  @override
  String get nextStep => 'அடுத்த படி';

  @override
  String get backStep => 'பின்னால்';

  @override
  String get finishProfile => 'சுயவிவரத்தை முடிக்கவும்';

  @override
  String get stepBasicDetails => 'அடிப்படை விவரங்கள்';

  @override
  String get stepReligionCulture => 'மதம் மற்றும் கலாச்சார விவரங்கள்';

  @override
  String get stepEducationCareer => 'கல்வி மற்றும் தொழில்';

  @override
  String get stepFamilyAbout => 'குடும்பம் மற்றும் உங்களைப் பற்றி';

  @override
  String get stepPhotoPreferences => 'புகைப்படம் மற்றும் துணை விருப்பங்கள்';

  @override
  String get profileCreatedFor => 'சுயவிவரம் யாருக்காக';

  @override
  String get fullName => 'முழு பெயர்';

  @override
  String get gender => 'பாலினம்';

  @override
  String get male => 'ஆண்';

  @override
  String get female => 'பெண்';

  @override
  String get dateOfBirth => 'பிறந்த தேதி';

  @override
  String get minAgeNote => 'குறைந்தபட்ச வயது: பெண்கள் 18, ஆண்கள் 21.';

  @override
  String get motherTongue => 'தாய்மொழி';

  @override
  String get maritalStatus => 'திருமண நிலை';

  @override
  String get religion => 'மதம்';

  @override
  String get casteCommunity => 'சாதி / சமூகம்';

  @override
  String get subCaste => 'உட்பிரிவு';

  @override
  String get gotra => 'கோத்திரம்';

  @override
  String get rasi => 'ராசி';

  @override
  String get nakshatra => 'நட்சத்திரம்';

  @override
  String get dosham => 'தோஷம் (செவ்வாய் / மாங்லிக்)';

  @override
  String get horoscopeAvailable => 'ஜாதகம் உள்ளது';

  @override
  String get openToAllCommunities => 'அனைத்து சமூகங்களுக்கும் திறந்த விருப்பம்';

  @override
  String get sect => 'பிரிவு';

  @override
  String get jamatDivision => 'ஜமாத் / பிரிவு';

  @override
  String get religiousPractice => 'மத வழிபாட்டு நிலை';

  @override
  String get halalPreference => 'ஹலால் உணவு விருப்பம்';

  @override
  String get denomination => 'சபை பிரிவு';

  @override
  String get dioceseParish => 'மறைமாவட்டம் / பங்கு';

  @override
  String get churchInvolvement => 'தேவாலய பங்கேற்பு';

  @override
  String get sikhCommunity => 'சீக்கிய சமூகம்';

  @override
  String get turbanPreference => 'தலைப்பாகை / அம்ரித்தாரி விருப்பம்';

  @override
  String get gurdwaraValues => 'குருத்வாரா மதிப்புகள்';

  @override
  String get jainSect => 'ஜெயின் பிரிவு';

  @override
  String get jainSubSect => 'உட்பிரிவு';

  @override
  String get jainDietPreference => 'கண்டிப்பான ஜெயின் சைவ உணவு விருப்பம்';

  @override
  String get heritageLabel => 'பாரம்பரியம்';

  @override
  String get culturalValues => 'கலாச்சார மதிப்புகள்';

  @override
  String get qualification => 'உயர் கல்வி';

  @override
  String get employedIn => 'பணிபுரியும் துறை';

  @override
  String get occupation => 'தொழில்';

  @override
  String get annualIncome => 'ஆண்டு வருமானம்';

  @override
  String get workLocation => 'பணி நகரம் / நாடு';

  @override
  String get heightLabel => 'உயரம்';

  @override
  String get physicalStatus => 'உடல் நிலை';

  @override
  String get dietLabel => 'உணவு பழக்கம்';

  @override
  String get familyType => 'குடும்ப வகை';

  @override
  String get familyValues => 'குடும்ப மதிப்புகள்';

  @override
  String get familyStatus => 'குடும்ப நிலை';

  @override
  String get fathersOccupation => 'தந்தை தொழில்';

  @override
  String get mothersOccupation => 'தாய் தொழில்';

  @override
  String get brothers => 'சகோதரர்கள்';

  @override
  String get sisters => 'சகோதரிகள்';

  @override
  String get nativePlace => 'பூர்வீகம்';

  @override
  String get aboutMe => 'என்னைப் பற்றி';

  @override
  String get aboutFamily => 'என் குடும்பத்தைப் பற்றி';

  @override
  String get photoPrivacy => 'புகைப்படத் தனியுரிமை';

  @override
  String get visibleToAll => 'அனைவருக்கும் தெரியும்';

  @override
  String get verifiedMembersOnly => 'சரிபார்க்கப்பட்ட உறுப்பினர்கள் மட்டும்';

  @override
  String get acceptedMatchesOnly => 'ஏற்றுக்கொண்ட வரன்கள் மட்டும்';

  @override
  String get partnerPreferences => 'துணை விருப்பங்கள்';

  @override
  String get searchPlaceholder => 'விருப்பங்களைத் தேடு...';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navMatches => 'வரன்கள்';

  @override
  String get navSearch => 'தேடல்';

  @override
  String get navInterests => 'விருப்பங்கள்';

  @override
  String get navChats => 'அரட்டைகள்';

  @override
  String get navNotifications => 'அறிவிப்புகள்';

  @override
  String get navVisitors => 'சுயவிவரப் பார்வையாளர்கள்';

  @override
  String get navPremium => 'பிரீமியம் திட்டங்கள்';

  @override
  String get navSettings => 'அமைப்புகள் & தனியுரிமை';

  @override
  String get navMyProfile => 'என் சுயவிவரம்';

  @override
  String get navHelpSafety => 'உதவி & பாதுகாப்பு';

  @override
  String get logout => 'வெளியேறு';

  @override
  String get greetingPrefix => 'வணக்கம்';

  @override
  String get profileCompletion => 'சுயவிவர நிறைவு';

  @override
  String get interestsReceived => 'வந்த விருப்பங்கள்';

  @override
  String get shortlistedCount => 'தேர்வு செய்தவை';

  @override
  String get profileViews => 'பார்வைகள்';

  @override
  String get goldUpgradeTitle => 'இணை கோல்ட் திட்டத்திற்கு மேம்படுத்துக';

  @override
  String get goldUpgradeSubtitle =>
      'முன்னுரிமை வரன்கள் மற்றும் ஜாதகப் பொருத்தம். தொடர்பு தனியுரிமை எப்போதும் உறுப்பினர் கட்டுப்பாட்டில்.';

  @override
  String get todaysRecommendations => 'இன்றைய பரிந்துரைகள்';

  @override
  String get newMatches => 'புதிய வரன்கள்';

  @override
  String get viewAll => 'அனைத்தும்';

  @override
  String get allMatches => 'அனைத்து வரன்கள்';

  @override
  String get dailyPicks => 'தினசரி தேர்வுகள்';

  @override
  String get mutualPreferences => 'பரஸ்பர விருப்பங்கள்';

  @override
  String get searchByProfileId => 'சுயவிவர எண் மூலம் தேடுக (IM10248)';

  @override
  String get advancedFilters => 'மேம்பட்ட வடிகட்டிகள்';

  @override
  String get verifiedOnly => 'சரிபார்க்கப்பட்டவை மட்டும்';

  @override
  String get photoOnly => 'புகைப்படம் உள்ளவை மட்டும்';

  @override
  String get applyFilters => 'வடிகட்டியைப் பயன்படுத்து';

  @override
  String get resetFilters => 'மீட்டமை';

  @override
  String get sendInterest => 'விருப்பம் அனுப்பு';

  @override
  String get interestSent => 'விருப்பம் அனுப்பப்பட்டது';

  @override
  String get shortlistAction => 'குறித்துவை';

  @override
  String get shortlistedLabel => 'குறித்துவைத்தது';

  @override
  String get chatAction => 'உரையாடு';

  @override
  String get requestContactDetails => 'தொடர்பு விவரங்களைக் கோரவும்';

  @override
  String get contactRequestPending =>
      'தொடர்பு கோரிக்கை ஒப்புதலுக்குக் காத்திருக்கிறது';

  @override
  String get contactDetailsPrivate => 'தொடர்பு விவரங்கள் தனிப்பட்டவை';

  @override
  String get contactDetailsApproved =>
      'தொடர்பு விவரங்கள் பகிரப்பட்டன (ஒப்புதல்)';

  @override
  String get phoneLabel => 'தொலைபேசி';

  @override
  String get emailLabel => 'மின்னஞ்சல்';

  @override
  String get compatibilityTitle => 'பொருத்தம் மற்றும் ஜாதகம்';

  @override
  String get tenPoruthams => '10 பொருத்தங்கள்';

  @override
  String get ashtakoota => '36 புள்ளி அஷ்டகூடம்';

  @override
  String get lifestyleCompatibility => 'வாழ்க்கைமுறை பொருத்தம்';

  @override
  String get receivedInterests => 'வந்தவை';

  @override
  String get sentInterests => 'அனுப்பியவை';

  @override
  String get contactRequests => 'தொடர்பு கோரிக்கைகள்';

  @override
  String get activeShares => 'பகிர்ந்த தொடர்புகள்';

  @override
  String get acceptAction => 'ஏற்கவும்';

  @override
  String get declineAction => 'நிராகரி';

  @override
  String get withdrawAction => 'திரும்பப் பெறு';

  @override
  String get approveShare => 'பகிர ஒப்புதல்';

  @override
  String get revokeAccess => 'அனுமதியை ரத்து செய்';

  @override
  String get chatSafetyBanner =>
      'பாதுகாப்புக்காக, தொடர்பு பகிர்வுக்கு ஒப்புதல் கிடைக்கும் வரை இங்கே மட்டுமே உரையாடுங்கள். பணம் அல்லது OTP பகிர வேண்டாம்.';

  @override
  String get chatPiiWarning =>
      'ஒப்புதலுக்கு முன் தொலைபேசி எண் அல்லது மின்னஞ்சல் பகிர்வது பாதுகாப்பற்றது.';

  @override
  String get typeMessageHint => 'மரியாதையான செய்தியை எழுதவும்...';

  @override
  String get blockUser => 'பயனரைத் தடு';

  @override
  String get reportUser => 'புகார் அளி';

  @override
  String get premiumPrivacyRule =>
      'முக்கிய தனியுரிமை வாக்குறுதி: கட்டணத் திட்டங்கள் மற்றவர்களின் தொடர்புத் தனியுரிமையை ஒருபோதும் மீறாது.';

  @override
  String get settingsLanguage => 'செயலி மொழி';

  @override
  String get contactSharingAudit => 'தொடர்பு பகிர்வு தணிக்கை';

  @override
  String get blockedUsers => 'தடுக்கப்பட்ட பயனர்கள்';

  @override
  String get hideAccount => 'சுயவிவரத்தைத் தற்காலிகமாக மறை';

  @override
  String get deleteAccount => 'கணக்கை நீக்கு';

  @override
  String get safetyChecklist =>
      'பாரம்பரிய குடும்ப பாதுகாப்பு சரிபார்ப்புப் பட்டியல்';

  @override
  String get reportFraud => 'மோசடி / தவறான பயன்பாடு புகார்';

  @override
  String get faqsTitle => 'அடிக்கடி கேட்கப்படும் கேள்விகள்';

  @override
  String get contactSupport => 'ஆதரவைத் தொடர்பு கொள்ளவும்';

  @override
  String get createdByLabel => 'உருவாக்கியவர்';

  @override
  String get educationCareer => 'கல்வி மற்றும் தொழில்';

  @override
  String get familyDetails => 'குடும்ப விவரங்கள்';

  @override
  String get partnerMatch => 'துணை விருப்பப் பொருத்தம்';
}
