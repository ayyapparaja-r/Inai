// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Inai Matrimony';

  @override
  String get appTagline => 'Trusted Traditional Indian Alliances';

  @override
  String get trustBadge => '100% Dual-Verified Profiles • Privacy First';

  @override
  String get chooseLanguage => 'Choose Your Language';

  @override
  String get chooseLanguageSubtitle =>
      'Experience Inai Matrimony in the language your family prefers. You can switch anytime.';

  @override
  String get continueAction => 'Continue';

  @override
  String get welcomeTitle => 'Find your life partner';

  @override
  String get welcomeSubtitle =>
      'Connecting traditional families across India with dignity, verified trust, and complete contact privacy.';

  @override
  String get registerFree => 'Register Free';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get createAccount => 'Create Free Account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Login';

  @override
  String get newToInai => 'New to Inai Matrimony? Register Free';

  @override
  String get mobileNumber => 'Mobile Number';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get countryCode => 'Code';

  @override
  String get termsConsent =>
      'I agree to the Terms of Use, Privacy Policy & Family Safety Guidelines.';

  @override
  String get dualVerificationTitle => 'Verify Your Identity';

  @override
  String get dualVerificationSubtitle =>
      'Both Mobile and Email verification are required before accessing matches.';

  @override
  String get mobileVerification => 'Mobile Verification';

  @override
  String get emailVerification => 'Email Verification';

  @override
  String get verifiedLabel => 'Verified';

  @override
  String get pendingLabel => 'Pending';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get enterOtpHint => 'Enter 6-digit OTP';

  @override
  String get autofill => 'Autofill';

  @override
  String devOtpBanner(String code) {
    return 'DEV MODE — Twilio Off. Use OTP: $code';
  }

  @override
  String get dualGateLockedNotice =>
      'Access is protected until both Mobile and Email are verified.';

  @override
  String get continueToProfile => 'Continue to Profile Setup';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get saveAndContinueLater => 'Save & Continue Later';

  @override
  String get nextStep => 'Next Step';

  @override
  String get backStep => 'Back';

  @override
  String get finishProfile => 'Complete Profile';

  @override
  String get stepBasicDetails => 'Basic Details';

  @override
  String get stepReligionCulture => 'Religion & Cultural Details';

  @override
  String get stepEducationCareer => 'Education & Career';

  @override
  String get stepFamilyAbout => 'Family & About You';

  @override
  String get stepPhotoPreferences => 'Photo & Partner Preferences';

  @override
  String get profileCreatedFor => 'Profile Created For';

  @override
  String get fullName => 'Full Name';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get minAgeNote => 'Minimum age: 18 years for Women, 21 years for Men.';

  @override
  String get motherTongue => 'Mother Tongue';

  @override
  String get maritalStatus => 'Marital Status';

  @override
  String get religion => 'Religion';

  @override
  String get casteCommunity => 'Caste / Community';

  @override
  String get subCaste => 'Sub-caste';

  @override
  String get gotra => 'Gotra';

  @override
  String get rasi => 'Rasi (Moon Sign)';

  @override
  String get nakshatra => 'Nakshatra (Star)';

  @override
  String get dosham => 'Dosham (Chevvai / Manglik)';

  @override
  String get horoscopeAvailable => 'Horoscope / Jathagam Available';

  @override
  String get openToAllCommunities => 'Open to all communities / castes';

  @override
  String get sect => 'Sect';

  @override
  String get jamatDivision => 'Jamat / Division';

  @override
  String get religiousPractice => 'Religious Practice Level';

  @override
  String get halalPreference => 'Halal Dietary Preference';

  @override
  String get denomination => 'Denomination';

  @override
  String get dioceseParish => 'Diocese / Parish';

  @override
  String get churchInvolvement => 'Church Involvement';

  @override
  String get sikhCommunity => 'Sikh Community';

  @override
  String get turbanPreference => 'Amritdhari / Keshdhari / Turban Preference';

  @override
  String get gurdwaraValues => 'Gurdwara & Family Values';

  @override
  String get jainSect => 'Jain Sect';

  @override
  String get jainSubSect => 'Sub-sect';

  @override
  String get jainDietPreference => 'Strict Jain Vegetarian Preference';

  @override
  String get heritageLabel => 'Heritage / Tradition';

  @override
  String get culturalValues => 'Cultural Values';

  @override
  String get qualification => 'Highest Qualification';

  @override
  String get employedIn => 'Employed In';

  @override
  String get occupation => 'Occupation';

  @override
  String get annualIncome => 'Annual Income';

  @override
  String get workLocation => 'Work City / Country';

  @override
  String get heightLabel => 'Height';

  @override
  String get physicalStatus => 'Physical Status';

  @override
  String get dietLabel => 'Food / Lifestyle';

  @override
  String get familyType => 'Family Type';

  @override
  String get familyValues => 'Family Values';

  @override
  String get familyStatus => 'Family Status';

  @override
  String get fathersOccupation => 'Father\'s Occupation';

  @override
  String get mothersOccupation => 'Mother\'s Occupation';

  @override
  String get brothers => 'Brothers';

  @override
  String get sisters => 'Sisters';

  @override
  String get nativePlace => 'Native Place';

  @override
  String get aboutMe => 'About Me';

  @override
  String get aboutFamily => 'About My Family';

  @override
  String get photoPrivacy => 'Photo Privacy';

  @override
  String get visibleToAll => 'Visible to All';

  @override
  String get verifiedMembersOnly => 'Verified Members Only';

  @override
  String get acceptedMatchesOnly => 'Accepted Matches Only';

  @override
  String get partnerPreferences => 'Partner Preferences';

  @override
  String get searchPlaceholder => 'Search options...';

  @override
  String get navHome => 'Home';

  @override
  String get navMatches => 'Matches';

  @override
  String get navSearch => 'Search';

  @override
  String get navInterests => 'Interests';

  @override
  String get navChats => 'Chats';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navVisitors => 'Profile Visitors';

  @override
  String get navPremium => 'Premium Plans';

  @override
  String get navSettings => 'Settings & Privacy';

  @override
  String get navMyProfile => 'My Profile';

  @override
  String get navHelpSafety => 'Help & Safety';

  @override
  String get logout => 'Sign Out';

  @override
  String get greetingPrefix => 'Vanakkam / Namaste';

  @override
  String get profileCompletion => 'Profile Completion';

  @override
  String get interestsReceived => 'Interests Received';

  @override
  String get shortlistedCount => 'Shortlisted';

  @override
  String get profileViews => 'Profile Views';

  @override
  String get goldUpgradeTitle => 'Upgrade to Inai Gold';

  @override
  String get goldUpgradeSubtitle =>
      'Unlock priority matching & horoscope insights. Contact privacy is always member-controlled.';

  @override
  String get todaysRecommendations => 'Today\'s Recommendations';

  @override
  String get newMatches => 'New Matches';

  @override
  String get viewAll => 'View All';

  @override
  String get allMatches => 'All Matches';

  @override
  String get dailyPicks => 'Daily Picks';

  @override
  String get mutualPreferences => 'Mutual Preferences';

  @override
  String get searchByProfileId => 'Search by Profile ID (e.g. IM10248)';

  @override
  String get advancedFilters => 'Advanced Filters';

  @override
  String get verifiedOnly => 'Verified Only';

  @override
  String get photoOnly => 'Photo Only';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get resetFilters => 'Reset';

  @override
  String get sendInterest => 'Send Interest';

  @override
  String get interestSent => 'Interest Sent';

  @override
  String get shortlistAction => 'Shortlist';

  @override
  String get shortlistedLabel => 'Shortlisted';

  @override
  String get chatAction => 'Chat';

  @override
  String get requestContactDetails => 'Request Contact Details';

  @override
  String get contactRequestPending => 'Contact Request Pending Approval';

  @override
  String get contactDetailsPrivate => 'Contact details are private';

  @override
  String get contactDetailsApproved => 'Contact Details Shared (Approved)';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get emailLabel => 'Email';

  @override
  String get compatibilityTitle => 'Compatibility & Porutham';

  @override
  String get tenPoruthams => '10 Poruthams';

  @override
  String get ashtakoota => '36-pt Ashtakoota';

  @override
  String get lifestyleCompatibility => 'Lifestyle Compatibility';

  @override
  String get receivedInterests => 'Received';

  @override
  String get sentInterests => 'Sent';

  @override
  String get contactRequests => 'Contact Requests';

  @override
  String get activeShares => 'Active Shares';

  @override
  String get acceptAction => 'Accept';

  @override
  String get declineAction => 'Decline';

  @override
  String get withdrawAction => 'Withdraw';

  @override
  String get approveShare => 'Approve Share';

  @override
  String get revokeAccess => 'Revoke Access';

  @override
  String get chatSafetyBanner =>
      'For your safety, keep conversations inside Inai Matrimony until families approve contact sharing. Never send money or OTPs.';

  @override
  String get chatPiiWarning =>
      'Sharing phone numbers or emails before approved Contact Share is discouraged for your safety.';

  @override
  String get typeMessageHint => 'Write a respectful message...';

  @override
  String get blockUser => 'Block User';

  @override
  String get reportUser => 'Report User';

  @override
  String get premiumPrivacyRule =>
      'Important Privacy Promise: Paid plans (Gold, Diamond, Platinum) NEVER override another member\'s contact privacy. Phone and email are revealed ONLY after explicit approval.';

  @override
  String get settingsLanguage => 'App Language';

  @override
  String get contactSharingAudit => 'Contact Sharing Audit';

  @override
  String get blockedUsers => 'Blocked Users';

  @override
  String get hideAccount => 'Temporarily Hide Profile';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get safetyChecklist => 'Traditional Family Safety Checklist';

  @override
  String get reportFraud => 'Report Fraud / Misuse';

  @override
  String get faqsTitle => 'Frequently Asked Questions';

  @override
  String get contactSupport => 'Contact Support';

  @override
  String get createdByLabel => 'Created by';

  @override
  String get educationCareer => 'Education & Career';

  @override
  String get familyDetails => 'Family Details';

  @override
  String get partnerMatch => 'Partner Preference Match';
}
