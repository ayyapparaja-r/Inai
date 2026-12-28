// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'ഇണൈ മാട്രിമോണി';

  @override
  String get appTagline => 'വിശ്വസ്തമായ പരമ്പരാഗത ഇന്ത്യൻ വിവാഹ ബന്ധങ്ങൾ';

  @override
  String get trustBadge => '100% ഇരട്ട പരിശോധന • സ്വകാര്യതയ്ക്ക് മുൻഗണന';

  @override
  String get chooseLanguage => 'നിങ്ങളുടെ ഭാഷ തിരഞ്ഞെടുക്കുക';

  @override
  String get chooseLanguageSubtitle =>
      'നിങ്ങളുടെ കുടുംബത്തിന് ഇഷ്ടപ്പെട്ട ഭാഷയിൽ ഇണൈ മാട്രിമോണി ഉപയോഗിക്കൂ. എപ്പോൾ വേണമെങ്കിലും മാറ്റാം.';

  @override
  String get continueAction => 'തുടരുക';

  @override
  String get welcomeTitle => 'നിങ്ങളുടെ ജീവിതപങ്കാളിയെ കണ്ടെത്തുക';

  @override
  String get welcomeSubtitle =>
      'മാന്യത, സ്ഥിരീകരിച്ച വിശ്വാസം, പൂർണ്ണ സ്വകാര്യത എന്നിവയോടെ പരമ്പരാഗത കുടുംബങ്ങളെ ബന്ധിപ്പിക്കുന്നു.';

  @override
  String get registerFree => 'സൗജന്യമായി രജിസ്റ്റർ ചെയ്യൂ';

  @override
  String get login => 'ലോഗിൻ';

  @override
  String get register => 'രജിസ്റ്റർ';

  @override
  String get createAccount => 'സൗജന്യ അക്കൗണ്ട് സൃഷ്ടിക്കുക';

  @override
  String get alreadyHaveAccount => 'അക്കൗണ്ടുണ്ടോ? ലോഗിൻ ചെയ്യുക';

  @override
  String get newToInai => 'പുതിയ ഉപയോക്താവാണോ? സൗജന്യമായി രജിസ്റ്റർ ചെയ്യൂ';

  @override
  String get mobileNumber => 'മൊബൈൽ നമ്പർ';

  @override
  String get emailAddress => 'ഇമെയിൽ വിലാസം';

  @override
  String get password => 'പാസ്‌വേഡ്';

  @override
  String get countryCode => 'കോഡ്';

  @override
  String get termsConsent =>
      'നിബന്ധനകളും സ്വകാര്യതാ നയവും കുടുംബ സുരക്ഷാ നിർദ്ദേശങ്ങളും ഞാൻ അംഗീകരിക്കുന്നു.';

  @override
  String get dualVerificationTitle => 'നിങ്ങളുടെ തിരിച്ചറിയൽ സ്ഥിരീകരിക്കുക';

  @override
  String get dualVerificationSubtitle =>
      'വിവാഹാലോചനകൾ കാണുന്നതിന് മുമ്പ് മൊബൈൽ, ഇമെയിൽ സ്ഥിരീകരണം നിർബന്ധമാണ്.';

  @override
  String get mobileVerification => 'മൊബൈൽ സ്ഥിരീകരണം';

  @override
  String get emailVerification => 'ഇമെയിൽ സ്ഥിരീകരണം';

  @override
  String get verifiedLabel => 'സ്ഥിരീകരിച്ചു';

  @override
  String get pendingLabel => 'തീർപ്പാകാത്തത്';

  @override
  String get sendOtp => 'OTP അയയ്ക്കുക';

  @override
  String get resendOtp => 'വീണ്ടും OTP അയയ്ക്കുക';

  @override
  String get verifyOtp => 'OTP സ്ഥിരീകരിക്കുക';

  @override
  String get enterOtpHint => '6 അക്ക OTP നൽകുക';

  @override
  String get autofill => 'ഓട്ടോഫിൽ';

  @override
  String devOtpBanner(String code) {
    return 'DEV MODE — Twilio ഓഫ്. OTP: $code';
  }

  @override
  String get dualGateLockedNotice =>
      'മൊബൈലും ഇമെയിലും സ്ഥിരീകരിക്കുന്നത് വരെ ആക്‌സസ് ലോക്ക് ചെയ്തിരിക്കുന്നു.';

  @override
  String get continueToProfile => 'പ്രൊഫൈൽ സജ്ജീകരണത്തിലേക്ക്';

  @override
  String stepOf(int current, int total) {
    return 'ഘട്ടം $current / $total';
  }

  @override
  String get saveAndContinueLater => 'സേവ് ചെയ്ത് പിന്നീട് തുടരുക';

  @override
  String get nextStep => 'അടുത്ത ഘട്ടം';

  @override
  String get backStep => 'തിരികെ';

  @override
  String get finishProfile => 'പ്രൊഫൈൽ പൂർത്തിയാക്കുക';

  @override
  String get stepBasicDetails => 'അടിസ്ഥാന വിവരങ്ങൾ';

  @override
  String get stepReligionCulture => 'മത-സാംസ്കാരിക വിവരങ്ങൾ';

  @override
  String get stepEducationCareer => 'വിദ്യാഭ്യാസവും തൊഴിലും';

  @override
  String get stepFamilyAbout => 'കുടുംബവും എന്നെക്കുറിച്ചും';

  @override
  String get stepPhotoPreferences => 'ഫോട്ടോയും പങ്കാളി മുൻഗണനകളും';

  @override
  String get profileCreatedFor => 'പ്രൊഫൈൽ ആർക്കുവേണ്ടി';

  @override
  String get fullName => 'പൂർണ്ണ നാമം';

  @override
  String get gender => 'ലിംഗം';

  @override
  String get male => 'പുരുഷൻ';

  @override
  String get female => 'സ്ത്രീ';

  @override
  String get dateOfBirth => 'ജനനത്തീയതി';

  @override
  String get minAgeNote => 'കുറഞ്ഞ പ്രായം: സ്ത്രീകൾക്ക് 18, പുരുഷന്മാർക്ക് 21.';

  @override
  String get motherTongue => 'മാതൃഭാഷ';

  @override
  String get maritalStatus => 'വൈവാഹിക നില';

  @override
  String get religion => 'മതം';

  @override
  String get casteCommunity => 'ജാതി / സമുദായം';

  @override
  String get subCaste => 'ഉപജാതി';

  @override
  String get gotra => 'ഗോത്രം';

  @override
  String get rasi => 'രാശി';

  @override
  String get nakshatra => 'നക്ഷത്രം';

  @override
  String get dosham => 'ദോഷം (ചൊവ്വാ / മാംഗ്ലിക്)';

  @override
  String get horoscopeAvailable => 'ജാതകം ലഭ്യമാണ്';

  @override
  String get openToAllCommunities => 'എല്ലാ സമുദായങ്ങൾക്കും താൽപ്പര്യമുണ്ട്';

  @override
  String get sect => 'വിഭാഗം';

  @override
  String get jamatDivision => 'ജമാഅത്ത് / വിഭാഗം';

  @override
  String get religiousPractice => 'മതാചരണ നില';

  @override
  String get halalPreference => 'ഹലാൽ ഭക്ഷണ മുൻഗണന';

  @override
  String get denomination => 'സഭാ വിഭാഗം';

  @override
  String get dioceseParish => 'രൂപത / ഇടവക';

  @override
  String get churchInvolvement => 'പള്ളി പങ്കാളിത്തം';

  @override
  String get sikhCommunity => 'സിഖ് സമുദായം';

  @override
  String get turbanPreference => 'അമൃത്ധാരി / തലപ്പാവ് മുൻഗണന';

  @override
  String get gurdwaraValues => 'ഗുരുദ്വാര മൂല്യങ്ങൾ';

  @override
  String get jainSect => 'ജൈന വിഭാഗം';

  @override
  String get jainSubSect => 'ഉപവിഭാഗം';

  @override
  String get jainDietPreference => 'കർശന ജൈന സസ്യാഹാര മുൻഗണന';

  @override
  String get heritageLabel => 'പൈതൃകം';

  @override
  String get culturalValues => 'സാംസ്കാരിക മൂല്യങ്ങൾ';

  @override
  String get qualification => 'ഉന്നത വിദ്യാഭ്യാസം';

  @override
  String get employedIn => 'തൊഴിൽ മേഖല';

  @override
  String get occupation => 'തൊഴിൽ';

  @override
  String get annualIncome => 'വാർഷിക വരുമാനം';

  @override
  String get workLocation => 'ജോലി സ്ഥലം';

  @override
  String get heightLabel => 'ഉയരം';

  @override
  String get physicalStatus => 'ശാരീരിക നില';

  @override
  String get dietLabel => 'ഭക്ഷണശീലം';

  @override
  String get familyType => 'കുടുംബ തരം';

  @override
  String get familyValues => 'കുടുംബ മൂല്യങ്ങൾ';

  @override
  String get familyStatus => 'കുടുംബ നില';

  @override
  String get fathersOccupation => 'പിതാവിന്റെ തൊഴിൽ';

  @override
  String get mothersOccupation => 'മാതാവിന്റെ തൊഴിൽ';

  @override
  String get brothers => 'സഹോദരങ്ങൾ (ആൺ)';

  @override
  String get sisters => 'സഹോദരിമാർ';

  @override
  String get nativePlace => 'സ്വദേശം';

  @override
  String get aboutMe => 'എന്നെക്കുറിച്ച്';

  @override
  String get aboutFamily => 'എന്റെ കുടുംബത്തെക്കുറിച്ച്';

  @override
  String get photoPrivacy => 'ഫോട്ടോ സ്വകാര്യത';

  @override
  String get visibleToAll => 'എല്ലാവർക്കും കാണാം';

  @override
  String get verifiedMembersOnly => 'സ്ഥിരീകരിച്ച അംഗങ്ങൾക്ക് മാത്രം';

  @override
  String get acceptedMatchesOnly => 'അംഗീകരിച്ച ബന്ധങ്ങൾക്ക് മാത്രം';

  @override
  String get partnerPreferences => 'പങ്കാളി മുൻഗണനകൾ';

  @override
  String get searchPlaceholder => 'തിരയുക...';

  @override
  String get navHome => 'ഹോം';

  @override
  String get navMatches => 'ആലോചനകൾ';

  @override
  String get navSearch => 'തിരയൽ';

  @override
  String get navInterests => 'താൽപ്പര്യങ്ങൾ';

  @override
  String get navChats => 'ചാറ്റുകൾ';

  @override
  String get navNotifications => 'അറിയിപ്പുകൾ';

  @override
  String get navVisitors => 'സന്ദർശകർ';

  @override
  String get navPremium => 'പ്രീമിയം പ്ലാനുകൾ';

  @override
  String get navSettings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get navMyProfile => 'എന്റെ പ്രൊഫൈൽ';

  @override
  String get navHelpSafety => 'സഹായവും സുരക്ഷയും';

  @override
  String get logout => 'ലോഗ് ഔട്ട്';

  @override
  String get greetingPrefix => 'നമസ്കാരം';

  @override
  String get profileCompletion => 'പ്രൊഫൈൽ പൂർണ്ണത';

  @override
  String get interestsReceived => 'ലഭിച്ച താൽപ്പര്യങ്ങൾ';

  @override
  String get shortlistedCount => 'ഷോർട്ട്‌ലിസ്റ്റ്';

  @override
  String get profileViews => 'കാഴ്ചകൾ';

  @override
  String get goldUpgradeTitle => 'ഇണൈ ഗോൾഡിലേക്ക് അപ്‌ഗ്രേഡ് ചെയ്യൂ';

  @override
  String get goldUpgradeSubtitle =>
      'മുൻഗണനാ ബന്ധങ്ങളും ജാതക വിശകലനവും. സ്വകാര്യത എപ്പോഴും നിങ്ങളുടെ നിയന്ത്രണത്തിൽ.';

  @override
  String get todaysRecommendations => 'ഇന്നത്തെ ശുപാർശകൾ';

  @override
  String get newMatches => 'പുതിയ ആലോചനകൾ';

  @override
  String get viewAll => 'എല്ലാം കാണുക';

  @override
  String get allMatches => 'എല്ലാ ആലോചനകളും';

  @override
  String get dailyPicks => 'പ്രതിദിന തിരഞ്ഞെടുപ്പുകൾ';

  @override
  String get mutualPreferences => 'പരസ്പര മുൻഗണനകൾ';

  @override
  String get searchByProfileId => 'പ്രൊഫൈൽ ID തിരയുക (IM10248)';

  @override
  String get advancedFilters => 'വിപുലമായ ഫിൽട്ടറുകൾ';

  @override
  String get verifiedOnly => 'സ്ഥിരീകരിച്ചവ മാത്രം';

  @override
  String get photoOnly => 'ഫോട്ടോ ഉള്ളവ മാത്രം';

  @override
  String get applyFilters => 'പ്രയോഗിക്കുക';

  @override
  String get resetFilters => 'പുനഃസജ്ജമാക്കുക';

  @override
  String get sendInterest => 'താൽപ്പര്യം അറിയിക്കുക';

  @override
  String get interestSent => 'താൽപ്പര്യം അയച്ചു';

  @override
  String get shortlistAction => 'ഷോർട്ട്‌ലിസ്റ്റ്';

  @override
  String get shortlistedLabel => 'ഷോർട്ട്‌ലിസ്റ്റ് ചെയ്തു';

  @override
  String get chatAction => 'ചാറ്റ്';

  @override
  String get requestContactDetails => 'ബന്ധപ്പെടാനുള്ള വിവരങ്ങൾ ആവശ്യപ്പെടുക';

  @override
  String get contactRequestPending => 'അംഗീകാരത്തിനായി കാത്തിരിക്കുന്നു';

  @override
  String get contactDetailsPrivate => 'ബന്ധപ്പെടാനുള്ള വിവരങ്ങൾ സ്വകാര്യമാണ്';

  @override
  String get contactDetailsApproved => 'ബന്ധപ്പെടാനുള്ള വിവരങ്ങൾ പങ്കിട്ടു';

  @override
  String get phoneLabel => 'ഫോൺ';

  @override
  String get emailLabel => 'ഇമെയിൽ';

  @override
  String get compatibilityTitle => 'ജാതക പൊരുത്തം';

  @override
  String get tenPoruthams => '10 പൊരുത്തങ്ങൾ';

  @override
  String get ashtakoota => '36-പോയിന്റ് അഷ്ടകൂട';

  @override
  String get lifestyleCompatibility => 'ജീവിതശൈലി പൊരുത്തം';

  @override
  String get receivedInterests => 'ലഭിച്ചവ';

  @override
  String get sentInterests => 'അയച്ചവ';

  @override
  String get contactRequests => 'കോൺടാക്റ്റ് അഭ്യർത്ഥനകൾ';

  @override
  String get activeShares => 'സജീവ പങ്കിടലുകൾ';

  @override
  String get acceptAction => 'അംഗീകരിക്കുക';

  @override
  String get declineAction => 'നിരസിക്കുക';

  @override
  String get withdrawAction => 'പിൻവലിക്കുക';

  @override
  String get approveShare => 'പങ്കിടൽ അംഗീകരിക്കുക';

  @override
  String get revokeAccess => 'അനുമതി റദ്ദാക്കുക';

  @override
  String get chatSafetyBanner =>
      'സുരക്ഷയ്ക്കായി, കുടുംബങ്ങൾ അംഗീകരിക്കുന്നത് വരെ ഇവിടെ മാത്രം സംസാരിക്കുക. പണമോ OTPയോ അയയ്ക്കരുത്.';

  @override
  String get chatPiiWarning =>
      'അംഗീകാരത്തിന് മുമ്പ് ഫോൺ നമ്പറോ ഇമെയിലോ പങ്കിടുന്നത് സുരക്ഷിതമല്ല.';

  @override
  String get typeMessageHint => 'മാന്യമായ സന്ദേശം എഴുതുക...';

  @override
  String get blockUser => 'ബ്ലോക്ക് ചെയ്യുക';

  @override
  String get reportUser => 'റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get premiumPrivacyRule =>
      'പ്രധാന സ്വകാര്യതാ നയം: പെയ്ഡ് പ്ലാനുകൾ ഒരിക്കലും മറ്റുള്ളവരുടെ കോൺടാക്റ്റ് സ്വകാര്യത മറികടക്കില്ല.';

  @override
  String get settingsLanguage => 'ഭാഷ';

  @override
  String get contactSharingAudit => 'കോൺടാക്റ്റ് പങ്കിടൽ ഓഡിറ്റ്';

  @override
  String get blockedUsers => 'ബ്ലോക്ക് ചെയ്തവർ';

  @override
  String get hideAccount => 'പ്രൊഫൈൽ താൽക്കാലികമായി മറയ്ക്കുക';

  @override
  String get deleteAccount => 'അക്കൗണ്ട് ഇല്ലാതാക്കുക';

  @override
  String get safetyChecklist => 'കുടുംബ സുരക്ഷാ ചെക്ക്‌ലിസ്റ്റ്';

  @override
  String get reportFraud => 'തട്ടിപ്പ് റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get faqsTitle => 'പതിവ് ചോദ്യങ്ങൾ';

  @override
  String get contactSupport => 'സപ്പോർട്ടുമായി ബന്ധപ്പെടുക';

  @override
  String get createdByLabel => 'സൃഷ്ടിച്ചത്';

  @override
  String get educationCareer => 'വിദ്യാഭ്യാസവും തൊഴിലും';

  @override
  String get familyDetails => 'കുടുംബ വിവരങ്ങൾ';

  @override
  String get partnerMatch => 'പങ്കാളി മുൻഗണനാ പൊരുത്തം';
}
