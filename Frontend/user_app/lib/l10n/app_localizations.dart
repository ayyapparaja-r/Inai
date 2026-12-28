import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Inai Matrimony'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Trusted Traditional Indian Alliances'**
  String get appTagline;

  /// No description provided for @trustBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Dual-Verified Profiles • Privacy First'**
  String get trustBadge;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get chooseLanguage;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Experience Inai Matrimony in the language your family prefers. You can switch anytime.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your life partner'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting traditional families across India with dignity, verified trust, and complete contact privacy.'**
  String get welcomeSubtitle;

  /// No description provided for @registerFree.
  ///
  /// In en, this message translates to:
  /// **'Register Free'**
  String get registerFree;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Free Account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get alreadyHaveAccount;

  /// No description provided for @newToInai.
  ///
  /// In en, this message translates to:
  /// **'New to Inai Matrimony? Register Free'**
  String get newToInai;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @countryCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get countryCode;

  /// No description provided for @termsConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Use, Privacy Policy & Family Safety Guidelines.'**
  String get termsConsent;

  /// No description provided for @dualVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Identity'**
  String get dualVerificationTitle;

  /// No description provided for @dualVerificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Both Mobile and Email verification are required before accessing matches.'**
  String get dualVerificationSubtitle;

  /// No description provided for @mobileVerification.
  ///
  /// In en, this message translates to:
  /// **'Mobile Verification'**
  String get mobileVerification;

  /// No description provided for @emailVerification.
  ///
  /// In en, this message translates to:
  /// **'Email Verification'**
  String get emailVerification;

  /// No description provided for @verifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedLabel;

  /// No description provided for @pendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingLabel;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @enterOtpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit OTP'**
  String get enterOtpHint;

  /// No description provided for @autofill.
  ///
  /// In en, this message translates to:
  /// **'Autofill'**
  String get autofill;

  /// No description provided for @devOtpBanner.
  ///
  /// In en, this message translates to:
  /// **'DEV MODE — Twilio Off. Use OTP: {code}'**
  String devOtpBanner(String code);

  /// No description provided for @dualGateLockedNotice.
  ///
  /// In en, this message translates to:
  /// **'Access is protected until both Mobile and Email are verified.'**
  String get dualGateLockedNotice;

  /// No description provided for @continueToProfile.
  ///
  /// In en, this message translates to:
  /// **'Continue to Profile Setup'**
  String get continueToProfile;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// No description provided for @saveAndContinueLater.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue Later'**
  String get saveAndContinueLater;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get nextStep;

  /// No description provided for @backStep.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backStep;

  /// No description provided for @finishProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get finishProfile;

  /// No description provided for @stepBasicDetails.
  ///
  /// In en, this message translates to:
  /// **'Basic Details'**
  String get stepBasicDetails;

  /// No description provided for @stepReligionCulture.
  ///
  /// In en, this message translates to:
  /// **'Religion & Cultural Details'**
  String get stepReligionCulture;

  /// No description provided for @stepEducationCareer.
  ///
  /// In en, this message translates to:
  /// **'Education & Career'**
  String get stepEducationCareer;

  /// No description provided for @stepFamilyAbout.
  ///
  /// In en, this message translates to:
  /// **'Family & About You'**
  String get stepFamilyAbout;

  /// No description provided for @stepPhotoPreferences.
  ///
  /// In en, this message translates to:
  /// **'Photo & Partner Preferences'**
  String get stepPhotoPreferences;

  /// No description provided for @profileCreatedFor.
  ///
  /// In en, this message translates to:
  /// **'Profile Created For'**
  String get profileCreatedFor;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @minAgeNote.
  ///
  /// In en, this message translates to:
  /// **'Minimum age: 18 years for Women, 21 years for Men.'**
  String get minAgeNote;

  /// No description provided for @motherTongue.
  ///
  /// In en, this message translates to:
  /// **'Mother Tongue'**
  String get motherTongue;

  /// No description provided for @maritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital Status'**
  String get maritalStatus;

  /// No description provided for @religion.
  ///
  /// In en, this message translates to:
  /// **'Religion'**
  String get religion;

  /// No description provided for @casteCommunity.
  ///
  /// In en, this message translates to:
  /// **'Caste / Community'**
  String get casteCommunity;

  /// No description provided for @subCaste.
  ///
  /// In en, this message translates to:
  /// **'Sub-caste'**
  String get subCaste;

  /// No description provided for @gotra.
  ///
  /// In en, this message translates to:
  /// **'Gotra'**
  String get gotra;

  /// No description provided for @rasi.
  ///
  /// In en, this message translates to:
  /// **'Rasi (Moon Sign)'**
  String get rasi;

  /// No description provided for @nakshatra.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra (Star)'**
  String get nakshatra;

  /// No description provided for @dosham.
  ///
  /// In en, this message translates to:
  /// **'Dosham (Chevvai / Manglik)'**
  String get dosham;

  /// No description provided for @horoscopeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Horoscope / Jathagam Available'**
  String get horoscopeAvailable;

  /// No description provided for @openToAllCommunities.
  ///
  /// In en, this message translates to:
  /// **'Open to all communities / castes'**
  String get openToAllCommunities;

  /// No description provided for @sect.
  ///
  /// In en, this message translates to:
  /// **'Sect'**
  String get sect;

  /// No description provided for @jamatDivision.
  ///
  /// In en, this message translates to:
  /// **'Jamat / Division'**
  String get jamatDivision;

  /// No description provided for @religiousPractice.
  ///
  /// In en, this message translates to:
  /// **'Religious Practice Level'**
  String get religiousPractice;

  /// No description provided for @halalPreference.
  ///
  /// In en, this message translates to:
  /// **'Halal Dietary Preference'**
  String get halalPreference;

  /// No description provided for @denomination.
  ///
  /// In en, this message translates to:
  /// **'Denomination'**
  String get denomination;

  /// No description provided for @dioceseParish.
  ///
  /// In en, this message translates to:
  /// **'Diocese / Parish'**
  String get dioceseParish;

  /// No description provided for @churchInvolvement.
  ///
  /// In en, this message translates to:
  /// **'Church Involvement'**
  String get churchInvolvement;

  /// No description provided for @sikhCommunity.
  ///
  /// In en, this message translates to:
  /// **'Sikh Community'**
  String get sikhCommunity;

  /// No description provided for @turbanPreference.
  ///
  /// In en, this message translates to:
  /// **'Amritdhari / Keshdhari / Turban Preference'**
  String get turbanPreference;

  /// No description provided for @gurdwaraValues.
  ///
  /// In en, this message translates to:
  /// **'Gurdwara & Family Values'**
  String get gurdwaraValues;

  /// No description provided for @jainSect.
  ///
  /// In en, this message translates to:
  /// **'Jain Sect'**
  String get jainSect;

  /// No description provided for @jainSubSect.
  ///
  /// In en, this message translates to:
  /// **'Sub-sect'**
  String get jainSubSect;

  /// No description provided for @jainDietPreference.
  ///
  /// In en, this message translates to:
  /// **'Strict Jain Vegetarian Preference'**
  String get jainDietPreference;

  /// No description provided for @heritageLabel.
  ///
  /// In en, this message translates to:
  /// **'Heritage / Tradition'**
  String get heritageLabel;

  /// No description provided for @culturalValues.
  ///
  /// In en, this message translates to:
  /// **'Cultural Values'**
  String get culturalValues;

  /// No description provided for @qualification.
  ///
  /// In en, this message translates to:
  /// **'Highest Qualification'**
  String get qualification;

  /// No description provided for @employedIn.
  ///
  /// In en, this message translates to:
  /// **'Employed In'**
  String get employedIn;

  /// No description provided for @occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupation;

  /// No description provided for @annualIncome.
  ///
  /// In en, this message translates to:
  /// **'Annual Income'**
  String get annualIncome;

  /// No description provided for @workLocation.
  ///
  /// In en, this message translates to:
  /// **'Work City / Country'**
  String get workLocation;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabel;

  /// No description provided for @physicalStatus.
  ///
  /// In en, this message translates to:
  /// **'Physical Status'**
  String get physicalStatus;

  /// No description provided for @dietLabel.
  ///
  /// In en, this message translates to:
  /// **'Food / Lifestyle'**
  String get dietLabel;

  /// No description provided for @familyType.
  ///
  /// In en, this message translates to:
  /// **'Family Type'**
  String get familyType;

  /// No description provided for @familyValues.
  ///
  /// In en, this message translates to:
  /// **'Family Values'**
  String get familyValues;

  /// No description provided for @familyStatus.
  ///
  /// In en, this message translates to:
  /// **'Family Status'**
  String get familyStatus;

  /// No description provided for @fathersOccupation.
  ///
  /// In en, this message translates to:
  /// **'Father\'s Occupation'**
  String get fathersOccupation;

  /// No description provided for @mothersOccupation.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s Occupation'**
  String get mothersOccupation;

  /// No description provided for @brothers.
  ///
  /// In en, this message translates to:
  /// **'Brothers'**
  String get brothers;

  /// No description provided for @sisters.
  ///
  /// In en, this message translates to:
  /// **'Sisters'**
  String get sisters;

  /// No description provided for @nativePlace.
  ///
  /// In en, this message translates to:
  /// **'Native Place'**
  String get nativePlace;

  /// No description provided for @aboutMe.
  ///
  /// In en, this message translates to:
  /// **'About Me'**
  String get aboutMe;

  /// No description provided for @aboutFamily.
  ///
  /// In en, this message translates to:
  /// **'About My Family'**
  String get aboutFamily;

  /// No description provided for @photoPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Photo Privacy'**
  String get photoPrivacy;

  /// No description provided for @visibleToAll.
  ///
  /// In en, this message translates to:
  /// **'Visible to All'**
  String get visibleToAll;

  /// No description provided for @verifiedMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'Verified Members Only'**
  String get verifiedMembersOnly;

  /// No description provided for @acceptedMatchesOnly.
  ///
  /// In en, this message translates to:
  /// **'Accepted Matches Only'**
  String get acceptedMatchesOnly;

  /// No description provided for @partnerPreferences.
  ///
  /// In en, this message translates to:
  /// **'Partner Preferences'**
  String get partnerPreferences;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search options...'**
  String get searchPlaceholder;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get navMatches;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get navInterests;

  /// No description provided for @navChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get navChats;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navVisitors.
  ///
  /// In en, this message translates to:
  /// **'Profile Visitors'**
  String get navVisitors;

  /// No description provided for @navPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium Plans'**
  String get navPremium;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings & Privacy'**
  String get navSettings;

  /// No description provided for @navMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get navMyProfile;

  /// No description provided for @navHelpSafety.
  ///
  /// In en, this message translates to:
  /// **'Help & Safety'**
  String get navHelpSafety;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get logout;

  /// No description provided for @greetingPrefix.
  ///
  /// In en, this message translates to:
  /// **'Vanakkam / Namaste'**
  String get greetingPrefix;

  /// No description provided for @profileCompletion.
  ///
  /// In en, this message translates to:
  /// **'Profile Completion'**
  String get profileCompletion;

  /// No description provided for @interestsReceived.
  ///
  /// In en, this message translates to:
  /// **'Interests Received'**
  String get interestsReceived;

  /// No description provided for @shortlistedCount.
  ///
  /// In en, this message translates to:
  /// **'Shortlisted'**
  String get shortlistedCount;

  /// No description provided for @profileViews.
  ///
  /// In en, this message translates to:
  /// **'Profile Views'**
  String get profileViews;

  /// No description provided for @goldUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Inai Gold'**
  String get goldUpgradeTitle;

  /// No description provided for @goldUpgradeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock priority matching & horoscope insights. Contact privacy is always member-controlled.'**
  String get goldUpgradeSubtitle;

  /// No description provided for @todaysRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Recommendations'**
  String get todaysRecommendations;

  /// No description provided for @newMatches.
  ///
  /// In en, this message translates to:
  /// **'New Matches'**
  String get newMatches;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @allMatches.
  ///
  /// In en, this message translates to:
  /// **'All Matches'**
  String get allMatches;

  /// No description provided for @dailyPicks.
  ///
  /// In en, this message translates to:
  /// **'Daily Picks'**
  String get dailyPicks;

  /// No description provided for @mutualPreferences.
  ///
  /// In en, this message translates to:
  /// **'Mutual Preferences'**
  String get mutualPreferences;

  /// No description provided for @searchByProfileId.
  ///
  /// In en, this message translates to:
  /// **'Search by Profile ID (e.g. IM10248)'**
  String get searchByProfileId;

  /// No description provided for @advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get advancedFilters;

  /// No description provided for @verifiedOnly.
  ///
  /// In en, this message translates to:
  /// **'Verified Only'**
  String get verifiedOnly;

  /// No description provided for @photoOnly.
  ///
  /// In en, this message translates to:
  /// **'Photo Only'**
  String get photoOnly;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @sendInterest.
  ///
  /// In en, this message translates to:
  /// **'Send Interest'**
  String get sendInterest;

  /// No description provided for @interestSent.
  ///
  /// In en, this message translates to:
  /// **'Interest Sent'**
  String get interestSent;

  /// No description provided for @shortlistAction.
  ///
  /// In en, this message translates to:
  /// **'Shortlist'**
  String get shortlistAction;

  /// No description provided for @shortlistedLabel.
  ///
  /// In en, this message translates to:
  /// **'Shortlisted'**
  String get shortlistedLabel;

  /// No description provided for @chatAction.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatAction;

  /// No description provided for @requestContactDetails.
  ///
  /// In en, this message translates to:
  /// **'Request Contact Details'**
  String get requestContactDetails;

  /// No description provided for @contactRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Contact Request Pending Approval'**
  String get contactRequestPending;

  /// No description provided for @contactDetailsPrivate.
  ///
  /// In en, this message translates to:
  /// **'Contact details are private'**
  String get contactDetailsPrivate;

  /// No description provided for @contactDetailsApproved.
  ///
  /// In en, this message translates to:
  /// **'Contact Details Shared (Approved)'**
  String get contactDetailsApproved;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @compatibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Compatibility & Porutham'**
  String get compatibilityTitle;

  /// No description provided for @tenPoruthams.
  ///
  /// In en, this message translates to:
  /// **'10 Poruthams'**
  String get tenPoruthams;

  /// No description provided for @ashtakoota.
  ///
  /// In en, this message translates to:
  /// **'36-pt Ashtakoota'**
  String get ashtakoota;

  /// No description provided for @lifestyleCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle Compatibility'**
  String get lifestyleCompatibility;

  /// No description provided for @receivedInterests.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get receivedInterests;

  /// No description provided for @sentInterests.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentInterests;

  /// No description provided for @contactRequests.
  ///
  /// In en, this message translates to:
  /// **'Contact Requests'**
  String get contactRequests;

  /// No description provided for @activeShares.
  ///
  /// In en, this message translates to:
  /// **'Active Shares'**
  String get activeShares;

  /// No description provided for @acceptAction.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptAction;

  /// No description provided for @declineAction.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineAction;

  /// No description provided for @withdrawAction.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawAction;

  /// No description provided for @approveShare.
  ///
  /// In en, this message translates to:
  /// **'Approve Share'**
  String get approveShare;

  /// No description provided for @revokeAccess.
  ///
  /// In en, this message translates to:
  /// **'Revoke Access'**
  String get revokeAccess;

  /// No description provided for @chatSafetyBanner.
  ///
  /// In en, this message translates to:
  /// **'For your safety, keep conversations inside Inai Matrimony until families approve contact sharing. Never send money or OTPs.'**
  String get chatSafetyBanner;

  /// No description provided for @chatPiiWarning.
  ///
  /// In en, this message translates to:
  /// **'Sharing phone numbers or emails before approved Contact Share is discouraged for your safety.'**
  String get chatPiiWarning;

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a respectful message...'**
  String get typeMessageHint;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block User'**
  String get blockUser;

  /// No description provided for @reportUser.
  ///
  /// In en, this message translates to:
  /// **'Report User'**
  String get reportUser;

  /// No description provided for @premiumPrivacyRule.
  ///
  /// In en, this message translates to:
  /// **'Important Privacy Promise: Paid plans (Gold, Diamond, Platinum) NEVER override another member\'s contact privacy. Phone and email are revealed ONLY after explicit approval.'**
  String get premiumPrivacyRule;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsLanguage;

  /// No description provided for @contactSharingAudit.
  ///
  /// In en, this message translates to:
  /// **'Contact Sharing Audit'**
  String get contactSharingAudit;

  /// No description provided for @blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked Users'**
  String get blockedUsers;

  /// No description provided for @hideAccount.
  ///
  /// In en, this message translates to:
  /// **'Temporarily Hide Profile'**
  String get hideAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @safetyChecklist.
  ///
  /// In en, this message translates to:
  /// **'Traditional Family Safety Checklist'**
  String get safetyChecklist;

  /// No description provided for @reportFraud.
  ///
  /// In en, this message translates to:
  /// **'Report Fraud / Misuse'**
  String get reportFraud;

  /// No description provided for @faqsTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get faqsTitle;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @createdByLabel.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get createdByLabel;

  /// No description provided for @educationCareer.
  ///
  /// In en, this message translates to:
  /// **'Education & Career'**
  String get educationCareer;

  /// No description provided for @familyDetails.
  ///
  /// In en, this message translates to:
  /// **'Family Details'**
  String get familyDetails;

  /// No description provided for @partnerMatch.
  ///
  /// In en, this message translates to:
  /// **'Partner Preference Match'**
  String get partnerMatch;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'hi',
    'kn',
    'ml',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
