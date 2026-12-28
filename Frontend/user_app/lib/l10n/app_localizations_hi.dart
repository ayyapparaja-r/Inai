// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'इणै मैट्रिमोनी';

  @override
  String get appTagline => 'विश्वसनीय पारंपरिक भारतीय विवाह संबंध';

  @override
  String get trustBadge => '100% दोहरा सत्यापन • गोपनीयता सर्वोपरि';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get chooseLanguageSubtitle =>
      'अपने परिवार की पसंदीदा भाषा में इणै मैट्रिमोनी का उपयोग करें। आप कभी भी बदल सकते हैं।';

  @override
  String get continueAction => 'आगे बढ़ें';

  @override
  String get welcomeTitle => 'अपना जीवनसाथी खोजें';

  @override
  String get welcomeSubtitle =>
      'सम्मान, सत्यापित विश्वास और पूर्ण संपर्क गोपनीयता के साथ पारंपरिक परिवारों को जोड़ना।';

  @override
  String get registerFree => 'निःशुल्क पंजीकरण';

  @override
  String get login => 'लॉग इन';

  @override
  String get register => 'पंजीकरण';

  @override
  String get createAccount => 'निःशुल्क खाता बनाएं';

  @override
  String get alreadyHaveAccount => 'पहले से खाता है? लॉग इन करें';

  @override
  String get newToInai => 'नए सदस्य हैं? निःशुल्क पंजीकरण करें';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get emailAddress => 'ईमेल पता';

  @override
  String get password => 'पासवर्ड';

  @override
  String get countryCode => 'कोड';

  @override
  String get termsConsent =>
      'मैं नियम, गोपनीयता नीति और परिवार सुरक्षा दिशानिर्देशों से सहमत हूं।';

  @override
  String get dualVerificationTitle => 'अपनी पहचान सत्यापित करें';

  @override
  String get dualVerificationSubtitle =>
      'रिश्ते देखने से पहले मोबाइल और ईमेल दोनों का सत्यापन अनिवार्य है।';

  @override
  String get mobileVerification => 'मोबाइल सत्यापन';

  @override
  String get emailVerification => 'ईमेल सत्यापन';

  @override
  String get verifiedLabel => 'सत्यापित';

  @override
  String get pendingLabel => 'लंबित';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get resendOtp => 'OTP पुनः भेजें';

  @override
  String get verifyOtp => 'OTP सत्यापित करें';

  @override
  String get enterOtpHint => '6 अंकों का OTP दर्ज करें';

  @override
  String get autofill => 'ऑटोफ़िल';

  @override
  String devOtpBanner(String code) {
    return 'DEV MODE — Twilio बंद। OTP: $code';
  }

  @override
  String get dualGateLockedNotice =>
      'मोबाइल और ईमेल दोनों सत्यापित होने तक प्रवेश सुरक्षित रूप से बंद है।';

  @override
  String get continueToProfile => 'प्रोफ़ाइल सेटअप पर जाएं';

  @override
  String stepOf(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String get saveAndContinueLater => 'सहेजें और बाद में जारी रखें';

  @override
  String get nextStep => 'अगला चरण';

  @override
  String get backStep => 'पीछे';

  @override
  String get finishProfile => 'प्रोफ़ाइल पूर्ण करें';

  @override
  String get stepBasicDetails => 'बुनियादी विवरण';

  @override
  String get stepReligionCulture => 'धर्म और सांस्कृतिक विवरण';

  @override
  String get stepEducationCareer => 'शिक्षा और करियर';

  @override
  String get stepFamilyAbout => 'परिवार और आपके बारे में';

  @override
  String get stepPhotoPreferences => 'फोटो और जीवनसाथी प्राथमिकताएं';

  @override
  String get profileCreatedFor => 'प्रोफ़ाइल किसके लिए';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get gender => 'लिंग';

  @override
  String get male => 'पुरुष';

  @override
  String get female => 'महिला';

  @override
  String get dateOfBirth => 'जन्म तिथि';

  @override
  String get minAgeNote =>
      'न्यूनतम आयु: महिलाओं के लिए 18, पुरुषों के लिए 21 वर्ष।';

  @override
  String get motherTongue => 'मातृभाषा';

  @override
  String get maritalStatus => 'वैवाहिक स्थिति';

  @override
  String get religion => 'धर्म';

  @override
  String get casteCommunity => 'जाति / समुदाय';

  @override
  String get subCaste => 'उपजाति';

  @override
  String get gotra => 'गोत्र';

  @override
  String get rasi => 'राशि';

  @override
  String get nakshatra => 'नक्षत्र';

  @override
  String get dosham => 'दोष (मांगलिक / चेव्वई)';

  @override
  String get horoscopeAvailable => 'कुंडली उपलब्ध है';

  @override
  String get openToAllCommunities => 'सभी समुदायों के लिए खुला';

  @override
  String get sect => 'संप्रदाय / फिरका';

  @override
  String get jamatDivision => 'जमात / वर्ग';

  @override
  String get religiousPractice => 'धार्मिक आचरण स्तर';

  @override
  String get halalPreference => 'हलाल आहार प्राथमिकता';

  @override
  String get denomination => 'चर्च संप्रदाय';

  @override
  String get dioceseParish => 'डायोसिस / पैरिश';

  @override
  String get churchInvolvement => 'चर्च सहभागिता';

  @override
  String get sikhCommunity => 'सिख समुदाय';

  @override
  String get turbanPreference => 'अमृतधारी / पगड़ी प्राथमिकता';

  @override
  String get gurdwaraValues => 'गुरुद्वारा और पारिवारिक मूल्य';

  @override
  String get jainSect => 'जैन संप्रदाय';

  @override
  String get jainSubSect => 'उप-संप्रदाय';

  @override
  String get jainDietPreference => 'कठोर जैन शाकाहार प्राथमिकता';

  @override
  String get heritageLabel => 'विरासत';

  @override
  String get culturalValues => 'सांस्कृतिक मूल्य';

  @override
  String get qualification => 'उच्चतम शिक्षा';

  @override
  String get employedIn => 'कार्य क्षेत्र';

  @override
  String get occupation => 'व्यवसाय';

  @override
  String get annualIncome => 'वार्षिक आय';

  @override
  String get workLocation => 'कार्य शहर / देश';

  @override
  String get heightLabel => 'कद';

  @override
  String get physicalStatus => 'शारीरिक स्थिति';

  @override
  String get dietLabel => 'आहार / जीवनशैली';

  @override
  String get familyType => 'परिवार का प्रकार';

  @override
  String get familyValues => 'पारिवारिक मूल्य';

  @override
  String get familyStatus => 'पारिवारिक स्थिति';

  @override
  String get fathersOccupation => 'पिता का व्यवसाय';

  @override
  String get mothersOccupation => 'माता का व्यवसाय';

  @override
  String get brothers => 'भाई';

  @override
  String get sisters => 'बहनें';

  @override
  String get nativePlace => 'मूल निवास स्थान';

  @override
  String get aboutMe => 'मेरे बारे में';

  @override
  String get aboutFamily => 'मेरे परिवार के बारे में';

  @override
  String get photoPrivacy => 'फोटो गोपनीयता';

  @override
  String get visibleToAll => 'सभी को दिखेगा';

  @override
  String get verifiedMembersOnly => 'केवल सत्यापित सदस्य';

  @override
  String get acceptedMatchesOnly => 'केवल स्वीकृत रिश्ते';

  @override
  String get partnerPreferences => 'जीवनसाथी प्राथमिकताएं';

  @override
  String get searchPlaceholder => 'खोजें...';

  @override
  String get navHome => 'होम';

  @override
  String get navMatches => 'रिश्ते';

  @override
  String get navSearch => 'खोज';

  @override
  String get navInterests => 'रुचियां';

  @override
  String get navChats => 'चैट्स';

  @override
  String get navNotifications => 'सूचनाएं';

  @override
  String get navVisitors => 'प्रोफ़ाइल आगंतुक';

  @override
  String get navPremium => 'प्रीमियम प्लान';

  @override
  String get navSettings => 'सेटिंग्स और गोपनीयता';

  @override
  String get navMyProfile => 'मेरी प्रोफ़ाइल';

  @override
  String get navHelpSafety => 'सहायता और सुरक्षा';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get greetingPrefix => 'नमस्ते';

  @override
  String get profileCompletion => 'प्रोफ़ाइल पूर्णता';

  @override
  String get interestsReceived => 'प्राप्त रुचियां';

  @override
  String get shortlistedCount => 'शॉर्टलिस्टेड';

  @override
  String get profileViews => 'प्रोफ़ाइल दृश्य';

  @override
  String get goldUpgradeTitle => 'इणै गोल्ड में अपग्रेड करें';

  @override
  String get goldUpgradeSubtitle =>
      'प्राथमिकता मैचिंग और कुंडली मिलान। संपर्क गोपनीयता हमेशा आपके हाथ में।';

  @override
  String get todaysRecommendations => 'आज की सिफारिशें';

  @override
  String get newMatches => 'नए रिश्ते';

  @override
  String get viewAll => 'सभी देखें';

  @override
  String get allMatches => 'सभी रिश्ते';

  @override
  String get dailyPicks => 'दैनिक पसंद';

  @override
  String get mutualPreferences => 'पारस्परिक प्राथमिकताएं';

  @override
  String get searchByProfileId => 'प्रोफ़ाइल ID से खोजें (IM10248)';

  @override
  String get advancedFilters => 'उन्नत फ़िल्टर';

  @override
  String get verifiedOnly => 'केवल सत्यापित';

  @override
  String get photoOnly => 'केवल फोटो वाले';

  @override
  String get applyFilters => 'फ़िल्टर लागू करें';

  @override
  String get resetFilters => 'रीसेट';

  @override
  String get sendInterest => 'रुचि भेजें';

  @override
  String get interestSent => 'रुचि भेजी गई';

  @override
  String get shortlistAction => 'शॉर्टलिस्ट';

  @override
  String get shortlistedLabel => 'शॉर्टलिस्ट किया गया';

  @override
  String get chatAction => 'चैट';

  @override
  String get requestContactDetails => 'संपर्क विवरण का अनुरोध करें';

  @override
  String get contactRequestPending =>
      'संपर्क अनुरोध स्वीकृति की प्रतीक्षा में है';

  @override
  String get contactDetailsPrivate => 'संपर्क विवरण निजी हैं';

  @override
  String get contactDetailsApproved => 'संपर्क विवरण साझा किए गए (स्वीकृत)';

  @override
  String get phoneLabel => 'फ़ोन';

  @override
  String get emailLabel => 'ईमेल';

  @override
  String get compatibilityTitle => 'कुंडली मिलान और अनुकूलता';

  @override
  String get tenPoruthams => '10 पोरुथम';

  @override
  String get ashtakoota => '36-गुण अष्टकूट मिलान';

  @override
  String get lifestyleCompatibility => 'जीवनशैली अनुकूलता';

  @override
  String get receivedInterests => 'प्राप्त';

  @override
  String get sentInterests => 'भेजे गए';

  @override
  String get contactRequests => 'संपर्क अनुरोध';

  @override
  String get activeShares => 'सक्रिय साझाकरण';

  @override
  String get acceptAction => 'स्वीकार करें';

  @override
  String get declineAction => 'अस्वीकार करें';

  @override
  String get withdrawAction => 'वापस लें';

  @override
  String get approveShare => 'साझा करना स्वीकृत करें';

  @override
  String get revokeAccess => 'पहुंच रद्द करें';

  @override
  String get chatSafetyBanner =>
      'आपकी सुरक्षा के लिए, परिवारों की स्वीकृति तक यहीं चैट करें। कभी पैसे या OTP न भेजें।';

  @override
  String get chatPiiWarning =>
      'स्वीकृति से पहले फ़ोन नंबर या ईमेल साझा करना आपकी सुरक्षा के लिए उचित नहीं है।';

  @override
  String get typeMessageHint => 'सम्मानजनक संदेश लिखें...';

  @override
  String get blockUser => 'ब्लॉक करें';

  @override
  String get reportUser => 'रिपोर्ट करें';

  @override
  String get premiumPrivacyRule =>
      'महत्वपूर्ण गोपनीयता नियम: कोई भी पेड प्लान दूसरे सदस्य की संपर्क गोपनीयता को कभी नहीं तोड़ता।';

  @override
  String get settingsLanguage => 'ऐप की भाषा';

  @override
  String get contactSharingAudit => 'संपर्क साझाकरण ऑडिट';

  @override
  String get blockedUsers => 'ब्लॉक किए गए उपयोगकर्ता';

  @override
  String get hideAccount => 'प्रोफ़ाइल अस्थायी रूप से छिपाएं';

  @override
  String get deleteAccount => 'खाता हटाएं';

  @override
  String get safetyChecklist => 'पारंपरिक परिवार सुरक्षा चेकलिस्ट';

  @override
  String get reportFraud => 'धोखाधड़ी की रिपोर्ट करें';

  @override
  String get faqsTitle => 'अक्सर पूछे जाने वाले प्रश्न';

  @override
  String get contactSupport => 'सहायता से संपर्क करें';

  @override
  String get createdByLabel => 'द्वारा बनाया गया';

  @override
  String get educationCareer => 'शिक्षा और करियर';

  @override
  String get familyDetails => 'परिवार विवरण';

  @override
  String get partnerMatch => 'जीवनसाथी प्राथमिकता मिलान';
}
