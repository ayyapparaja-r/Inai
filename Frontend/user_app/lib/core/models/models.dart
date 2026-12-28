/// Supported launch languages (6 Indian languages).
class LanguageOption {
  const LanguageOption({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.regionNote,
  });

  final String code;
  final String nativeName;
  final String englishName;
  final String regionNote;

  static const List<LanguageOption> all = [
    LanguageOption(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
      regionNote: 'Pan-India & Global',
    ),
    LanguageOption(
      code: 'ta',
      nativeName: 'தமிழ்',
      englishName: 'Tamil',
      regionNote: 'Tamil Nadu & Diaspora',
    ),
    LanguageOption(
      code: 'te',
      nativeName: 'తెలుగు',
      englishName: 'Telugu',
      regionNote: 'AP & Telangana',
    ),
    LanguageOption(
      code: 'ml',
      nativeName: 'മലയാളം',
      englishName: 'Malayalam',
      regionNote: 'Kerala & Gulf',
    ),
    LanguageOption(
      code: 'kn',
      nativeName: 'ಕನ್ನಡ',
      englishName: 'Kannada',
      regionNote: 'Karnataka',
    ),
    LanguageOption(
      code: 'hi',
      nativeName: 'हिन्दी',
      englishName: 'Hindi',
      regionNote: 'North & Central India',
    ),
  ];
}

enum ContactShareStatus { none, pendingOutgoing, pendingIncoming, approved, declined, revoked }

enum InterestStatus { none, sent, received, accepted, declined, withdrawn }

enum PhotoPrivacyOption { visibleToAll, verifiedMembersOnly, acceptedMatchesOnly }

class AuthState {
  const AuthState({
    this.token,
    this.refreshToken,
    this.userId,
    this.profileCode = 'IM10042',
    this.mobile = '+91 98401 12345',
    this.email = 'karthik.r@example.com',
    this.fullName = 'Karthik Subramanian',
    this.isAuthenticated = false,
    this.mobileVerified = false,
    this.emailVerified = false,
    this.mobileDevOtp,
    this.emailDevOtp,
    this.verificationRequiredRedirect = false,
    this.profileCompleted = false,
    this.subscriptionTier = 'Free',
    this.isHidden = false,
  });

  final String? token;
  final String? refreshToken;
  final String? userId;
  final String profileCode;
  final String mobile;
  final String email;
  final String fullName;
  final bool isAuthenticated;
  final bool mobileVerified;
  final bool emailVerified;
  final String? mobileDevOtp;
  final String? emailDevOtp;
  final bool verificationRequiredRedirect;
  final bool profileCompleted;
  final String subscriptionTier;
  final bool isHidden;

  bool get isDualVerified => mobileVerified && emailVerified;

  AuthState copyWith({
    String? token,
    String? refreshToken,
    String? userId,
    String? profileCode,
    String? mobile,
    String? email,
    String? fullName,
    bool? isAuthenticated,
    bool? mobileVerified,
    bool? emailVerified,
    String? mobileDevOtp,
    bool clearMobileDevOtp = false,
    String? emailDevOtp,
    bool clearEmailDevOtp = false,
    bool? verificationRequiredRedirect,
    bool? profileCompleted,
    String? subscriptionTier,
    bool? isHidden,
  }) {
    return AuthState(
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      userId: userId ?? this.userId,
      profileCode: profileCode ?? this.profileCode,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      mobileVerified: mobileVerified ?? this.mobileVerified,
      emailVerified: emailVerified ?? this.emailVerified,
      mobileDevOtp: clearMobileDevOtp ? null : (mobileDevOtp ?? this.mobileDevOtp),
      emailDevOtp: clearEmailDevOtp ? null : (emailDevOtp ?? this.emailDevOtp),
      verificationRequiredRedirect:
          verificationRequiredRedirect ?? this.verificationRequiredRedirect,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      isHidden: isHidden ?? this.isHidden,
    );
  }
}

class ProfileDraft {
  const ProfileDraft({
    this.createdFor = 'Self',
    this.fullName = '',
    this.gender = 'Male',
    this.dateOfBirth,
    this.motherTongue = 'Tamil',
    this.maritalStatus = 'Never Married',
    this.religion = 'Hindu',
    this.caste = '',
    this.subCaste = '',
    this.gotra = '',
    this.rasi = '',
    this.nakshatra = '',
    this.dosham = 'None',
    this.horoscopeAvailable = true,
    this.openToAllCommunities = false,
    this.sect = '',
    this.jamatDivision = '',
    this.religiousPractice = 'Moderate',
    this.halalPreference = 'Yes',
    this.denomination = '',
    this.dioceseParish = '',
    this.churchInvolvement = 'Regular',
    this.sikhCommunity = '',
    this.turbanPreference = 'Turban / Keshdhari',
    this.gurdwaraValues = 'Traditional',
    this.jainSect = '',
    this.jainSubSect = '',
    this.jainStrictVeg = true,
    this.heritage = '',
    this.culturalValues = 'Traditional & Progressive',
    this.qualification = 'B.E / B.Tech',
    this.employedIn = 'Private Sector',
    this.occupation = 'Software Engineer',
    this.annualIncome = '₹15L - ₹20L',
    this.workCity = 'Chennai',
    this.workCountry = 'India',
    this.heightCm = 173,
    this.physicalStatus = 'Normal',
    this.diet = 'Vegetarian',
    this.familyType = 'Nuclear',
    this.familyValues = 'Traditional',
    this.familyStatus = 'Upper Middle Class',
    this.fathersOccupation = 'Retired Government Officer',
    this.mothersOccupation = 'Homemaker',
    this.brothers = 1,
    this.sisters = 0,
    this.nativePlace = 'Madurai',
    this.aboutMe = '',
    this.aboutFamily = '',
    this.photoUrl = '',
    this.photoPrivacy = PhotoPrivacyOption.verifiedMembersOnly,
    this.partnerAgeMin = 24,
    this.partnerAgeMax = 30,
    this.partnerHeightMinCm = 155,
    this.partnerHeightMaxCm = 178,
    this.partnerReligion = 'Any',
    this.partnerCommunity = 'Open to all',
    this.partnerMotherTongue = 'Tamil',
    this.partnerLocation = 'Chennai / Bengaluru',
    this.partnerEducation = 'Graduate & Above',
  });

  final String createdFor;
  final String fullName;
  final String gender;
  final DateTime? dateOfBirth;
  final String motherTongue;
  final String maritalStatus;

  // Dynamic religion & cultural fields
  final String religion;
  final String caste;
  final String subCaste;
  final String gotra;
  final String rasi;
  final String nakshatra;
  final String dosham;
  final bool horoscopeAvailable;
  final bool openToAllCommunities;
  // Muslim
  final String sect;
  final String jamatDivision;
  final String religiousPractice;
  final String halalPreference;
  // Christian
  final String denomination;
  final String dioceseParish;
  final String churchInvolvement;
  // Sikh
  final String sikhCommunity;
  final String turbanPreference;
  final String gurdwaraValues;
  // Jain
  final String jainSect;
  final String jainSubSect;
  final bool jainStrictVeg;
  // Buddhist / Parsi / Inter-Faith
  final String heritage;
  final String culturalValues;

  // Education & Career
  final String qualification;
  final String employedIn;
  final String occupation;
  final String annualIncome;
  final String workCity;
  final String workCountry;
  final int heightCm;
  final String physicalStatus;
  final String diet;

  // Family & About
  final String familyType;
  final String familyValues;
  final String familyStatus;
  final String fathersOccupation;
  final String mothersOccupation;
  final int brothers;
  final int sisters;
  final String nativePlace;
  final String aboutMe;
  final String aboutFamily;

  // Photo & Partner Preferences
  final String photoUrl;
  final PhotoPrivacyOption photoPrivacy;
  final int partnerAgeMin;
  final int partnerAgeMax;
  final int partnerHeightMinCm;
  final int partnerHeightMaxCm;
  final String partnerReligion;
  final String partnerCommunity;
  final String partnerMotherTongue;
  final String partnerLocation;
  final String partnerEducation;

  int get completionPercent {
    int filled = 0;
    const total = 12;
    if (fullName.trim().isNotEmpty) filled++;
    if (dateOfBirth != null) filled++;
    if (motherTongue.isNotEmpty) filled++;
    if (religion.isNotEmpty) filled++;
    if (qualification.isNotEmpty) filled++;
    if (occupation.isNotEmpty) filled++;
    if (workCity.isNotEmpty) filled++;
    if (familyType.isNotEmpty) filled++;
    if (nativePlace.isNotEmpty) filled++;
    if (aboutMe.trim().isNotEmpty) filled++;
    if (aboutFamily.trim().isNotEmpty) filled++;
    if (photoUrl.trim().isNotEmpty) filled++;
    return ((filled / total) * 100).round();
  }

  ProfileDraft copyWith({
    String? createdFor,
    String? fullName,
    String? gender,
    DateTime? dateOfBirth,
    String? motherTongue,
    String? maritalStatus,
    String? religion,
    String? caste,
    String? subCaste,
    String? gotra,
    String? rasi,
    String? nakshatra,
    String? dosham,
    bool? horoscopeAvailable,
    bool? openToAllCommunities,
    String? sect,
    String? jamatDivision,
    String? religiousPractice,
    String? halalPreference,
    String? denomination,
    String? dioceseParish,
    String? churchInvolvement,
    String? sikhCommunity,
    String? turbanPreference,
    String? gurdwaraValues,
    String? jainSect,
    String? jainSubSect,
    bool? jainStrictVeg,
    String? heritage,
    String? culturalValues,
    String? qualification,
    String? employedIn,
    String? occupation,
    String? annualIncome,
    String? workCity,
    String? workCountry,
    int? heightCm,
    String? physicalStatus,
    String? diet,
    String? familyType,
    String? familyValues,
    String? familyStatus,
    String? fathersOccupation,
    String? mothersOccupation,
    int? brothers,
    int? sisters,
    String? nativePlace,
    String? aboutMe,
    String? aboutFamily,
    String? photoUrl,
    PhotoPrivacyOption? photoPrivacy,
    int? partnerAgeMin,
    int? partnerAgeMax,
    int? partnerHeightMinCm,
    int? partnerHeightMaxCm,
    String? partnerReligion,
    String? partnerCommunity,
    String? partnerMotherTongue,
    String? partnerLocation,
    String? partnerEducation,
  }) {
    return ProfileDraft(
      createdFor: createdFor ?? this.createdFor,
      fullName: fullName ?? this.fullName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      motherTongue: motherTongue ?? this.motherTongue,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      religion: religion ?? this.religion,
      caste: caste ?? this.caste,
      subCaste: subCaste ?? this.subCaste,
      gotra: gotra ?? this.gotra,
      rasi: rasi ?? this.rasi,
      nakshatra: nakshatra ?? this.nakshatra,
      dosham: dosham ?? this.dosham,
      horoscopeAvailable: horoscopeAvailable ?? this.horoscopeAvailable,
      openToAllCommunities: openToAllCommunities ?? this.openToAllCommunities,
      sect: sect ?? this.sect,
      jamatDivision: jamatDivision ?? this.jamatDivision,
      religiousPractice: religiousPractice ?? this.religiousPractice,
      halalPreference: halalPreference ?? this.halalPreference,
      denomination: denomination ?? this.denomination,
      dioceseParish: dioceseParish ?? this.dioceseParish,
      churchInvolvement: churchInvolvement ?? this.churchInvolvement,
      sikhCommunity: sikhCommunity ?? this.sikhCommunity,
      turbanPreference: turbanPreference ?? this.turbanPreference,
      gurdwaraValues: gurdwaraValues ?? this.gurdwaraValues,
      jainSect: jainSect ?? this.jainSect,
      jainSubSect: jainSubSect ?? this.jainSubSect,
      jainStrictVeg: jainStrictVeg ?? this.jainStrictVeg,
      heritage: heritage ?? this.heritage,
      culturalValues: culturalValues ?? this.culturalValues,
      qualification: qualification ?? this.qualification,
      employedIn: employedIn ?? this.employedIn,
      occupation: occupation ?? this.occupation,
      annualIncome: annualIncome ?? this.annualIncome,
      workCity: workCity ?? this.workCity,
      workCountry: workCountry ?? this.workCountry,
      heightCm: heightCm ?? this.heightCm,
      physicalStatus: physicalStatus ?? this.physicalStatus,
      diet: diet ?? this.diet,
      familyType: familyType ?? this.familyType,
      familyValues: familyValues ?? this.familyValues,
      familyStatus: familyStatus ?? this.familyStatus,
      fathersOccupation: fathersOccupation ?? this.fathersOccupation,
      mothersOccupation: mothersOccupation ?? this.mothersOccupation,
      brothers: brothers ?? this.brothers,
      sisters: sisters ?? this.sisters,
      nativePlace: nativePlace ?? this.nativePlace,
      aboutMe: aboutMe ?? this.aboutMe,
      aboutFamily: aboutFamily ?? this.aboutFamily,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPrivacy: photoPrivacy ?? this.photoPrivacy,
      partnerAgeMin: partnerAgeMin ?? this.partnerAgeMin,
      partnerAgeMax: partnerAgeMax ?? this.partnerAgeMax,
      partnerHeightMinCm: partnerHeightMinCm ?? this.partnerHeightMinCm,
      partnerHeightMaxCm: partnerHeightMaxCm ?? this.partnerHeightMaxCm,
      partnerReligion: partnerReligion ?? this.partnerReligion,
      partnerCommunity: partnerCommunity ?? this.partnerCommunity,
      partnerMotherTongue: partnerMotherTongue ?? this.partnerMotherTongue,
      partnerLocation: partnerLocation ?? this.partnerLocation,
      partnerEducation: partnerEducation ?? this.partnerEducation,
    );
  }
}

class MatchProfile {
  const MatchProfile({
    required this.profileCode,
    required this.fullName,
    required this.initials,
    required this.age,
    required this.heightDisplay,
    required this.heightCm,
    required this.religion,
    required this.community,
    this.subCaste = '',
    this.rasi = '',
    this.nakshatra = '',
    this.dosham = 'None',
    this.sectOrDenomination = '',
    required this.motherTongue,
    required this.maritalStatus,
    required this.education,
    required this.occupation,
    required this.income,
    required this.city,
    required this.state,
    required this.nativePlace,
    required this.familyType,
    required this.familyValues,
    required this.fathersOccupation,
    required this.mothersOccupation,
    required this.siblingsText,
    required this.diet,
    required this.createdBy,
    required this.about,
    this.isVerified = true,
    this.hasPhoto = true,
    this.photoPrivacy = PhotoPrivacyOption.visibleToAll,
    this.photoUrl,
    this.isNew = false,
    this.isDailyPick = false,
    this.isMutualPreference = false,
    this.isShortlisted = false,
    this.interestStatus = InterestStatus.none,
    this.contactVisible = false,
    this.contactStatus = ContactShareStatus.none,
    this.maskedPhone = '+91 XXXXX XXXXX',
    this.maskedEmail = 'a***@***.com',
    this.realPhone,
    this.realEmail,
    this.compatibilityScore = 88,
    this.matchHighlights = const [],
  });

  final String profileCode;
  final String fullName;
  final String initials;
  final int age;
  final String heightDisplay;
  final int heightCm;
  final String religion;
  final String community;
  final String subCaste;
  final String rasi;
  final String nakshatra;
  final String dosham;
  final String sectOrDenomination;
  final String motherTongue;
  final String maritalStatus;
  final String education;
  final String occupation;
  final String income;
  final String city;
  final String state;
  final String nativePlace;
  final String familyType;
  final String familyValues;
  final String fathersOccupation;
  final String mothersOccupation;
  final String siblingsText;
  final String diet;
  final String createdBy;
  final String about;
  final bool isVerified;
  final bool hasPhoto;
  final PhotoPrivacyOption photoPrivacy;
  final String? photoUrl;
  final bool isNew;
  final bool isDailyPick;
  final bool isMutualPreference;
  final bool isShortlisted;
  final InterestStatus interestStatus;
  final bool contactVisible;
  final ContactShareStatus contactStatus;
  final String maskedPhone;
  final String maskedEmail;
  final String? realPhone;
  final String? realEmail;
  final int compatibilityScore;
  final List<String> matchHighlights;

  MatchProfile copyWith({
    String? subCaste,
    String? rasi,
    String? nakshatra,
    String? dosham,
    String? sectOrDenomination,
    String? nativePlace,
    String? familyType,
    String? familyValues,
    String? fathersOccupation,
    String? mothersOccupation,
    String? siblingsText,
    String? diet,
    String? createdBy,
    String? about,
    bool? isVerified,
    bool? isShortlisted,
    InterestStatus? interestStatus,
    bool? contactVisible,
    ContactShareStatus? contactStatus,
    String? maskedPhone,
    String? maskedEmail,
    String? realPhone,
    String? realEmail,
  }) {
    return MatchProfile(
      profileCode: profileCode,
      fullName: fullName,
      initials: initials,
      age: age,
      heightDisplay: heightDisplay,
      heightCm: heightCm,
      religion: religion,
      community: community,
      subCaste: subCaste ?? this.subCaste,
      rasi: rasi ?? this.rasi,
      nakshatra: nakshatra ?? this.nakshatra,
      dosham: dosham ?? this.dosham,
      sectOrDenomination: sectOrDenomination ?? this.sectOrDenomination,
      motherTongue: motherTongue,
      maritalStatus: maritalStatus,
      education: education,
      occupation: occupation,
      income: income,
      city: city,
      state: state,
      nativePlace: nativePlace ?? this.nativePlace,
      familyType: familyType ?? this.familyType,
      familyValues: familyValues ?? this.familyValues,
      fathersOccupation: fathersOccupation ?? this.fathersOccupation,
      mothersOccupation: mothersOccupation ?? this.mothersOccupation,
      siblingsText: siblingsText ?? this.siblingsText,
      diet: diet ?? this.diet,
      createdBy: createdBy ?? this.createdBy,
      about: about ?? this.about,
      isVerified: isVerified ?? this.isVerified,
      hasPhoto: hasPhoto,
      photoPrivacy: photoPrivacy,
      photoUrl: photoUrl,
      isNew: isNew,
      isDailyPick: isDailyPick,
      isMutualPreference: isMutualPreference,
      isShortlisted: isShortlisted ?? this.isShortlisted,
      interestStatus: interestStatus ?? this.interestStatus,
      contactVisible: contactVisible ?? this.contactVisible,
      contactStatus: contactStatus ?? this.contactStatus,
      maskedPhone: maskedPhone ?? this.maskedPhone,
      maskedEmail: maskedEmail ?? this.maskedEmail,
      realPhone: realPhone ?? this.realPhone,
      realEmail: realEmail ?? this.realEmail,
      compatibilityScore: compatibilityScore,
      matchHighlights: matchHighlights,
    );
  }
}

class InterestRequest {
  const InterestRequest({
    required this.id,
    required this.profileCode,
    required this.fullName,
    required this.subtitle,
    required this.sentAt,
    required this.incoming,
    this.status = 'PENDING',
    this.note = '',
  });

  final String id;
  final String profileCode;
  final String fullName;
  final String subtitle;
  final String sentAt;
  final bool incoming;
  final String status;
  final String note;

  InterestRequest copyWith({String? status}) => InterestRequest(
        id: id,
        profileCode: profileCode,
        fullName: fullName,
        subtitle: subtitle,
        sentAt: sentAt,
        incoming: incoming,
        status: status ?? this.status,
        note: note,
      );
}

class ContactShareRecord {
  const ContactShareRecord({
    required this.id,
    required this.profileCode,
    required this.fullName,
    required this.city,
    required this.requestedAt,
    required this.status,
    required this.incoming,
    this.phone,
    this.email,
  });

  final String id;
  final String profileCode;
  final String fullName;
  final String city;
  final String requestedAt;
  final ContactShareStatus status;
  final bool incoming;
  final String? phone;
  final String? email;

  ContactShareRecord copyWith({ContactShareStatus? status}) => ContactShareRecord(
        id: id,
        profileCode: profileCode,
        fullName: fullName,
        city: city,
        requestedAt: requestedAt,
        status: status ?? this.status,
        incoming: incoming,
        phone: phone,
        email: email,
      );
}

enum ChatMessageKind { text, contactRequestCard, contactApprovedCard, system }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderMe,
    required this.text,
    required this.timestamp,
    this.kind = ChatMessageKind.text,
  });

  final String id;
  final bool senderMe;
  final String text;
  final String timestamp;
  final ChatMessageKind kind;
}

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.profileCode,
    required this.fullName,
    required this.initials,
    required this.lastMessage,
    required this.lastTime,
    this.unreadCount = 0,
    this.isBlocked = false,
    this.contactApproved = false,
    this.messages = const [],
  });

  final String id;
  final String profileCode;
  final String fullName;
  final String initials;
  final String lastMessage;
  final String lastTime;
  final int unreadCount;
  final bool isBlocked;
  final bool contactApproved;
  final List<ChatMessage> messages;

  ChatConversation copyWith({
    String? lastMessage,
    String? lastTime,
    int? unreadCount,
    bool? isBlocked,
    bool? contactApproved,
    List<ChatMessage>? messages,
  }) {
    return ChatConversation(
      id: id,
      profileCode: profileCode,
      fullName: fullName,
      initials: initials,
      lastMessage: lastMessage ?? this.lastMessage,
      lastTime: lastTime ?? this.lastTime,
      unreadCount: unreadCount ?? this.unreadCount,
      isBlocked: isBlocked ?? this.isBlocked,
      contactApproved: contactApproved ?? this.contactApproved,
      messages: messages ?? this.messages,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.category,
    this.isRead = false,
    this.targetProfileCode,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final String category;
  final bool isRead;
  final String? targetProfileCode;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        time: time,
        category: category,
        isRead: isRead ?? this.isRead,
        targetProfileCode: targetProfileCode,
      );
}

class CompatibilityFactor {
  const CompatibilityFactor({
    required this.name,
    required this.subtitle,
    required this.score,
    required this.maxScore,
    required this.status,
  });

  final String name;
  final String subtitle;
  final double score;
  final double maxScore;
  final String status;
}

class SearchFilters {
  const SearchFilters({
    this.queryId = '',
    this.ageMin = 22,
    this.ageMax = 34,
    this.heightMinCm = 150,
    this.heightMaxCm = 190,
    this.religion = 'Any',
    this.community = 'Any',
    this.motherTongue = 'Any',
    this.city = 'Any',
    this.education = 'Any',
    this.maritalStatus = 'Any',
    this.verifiedOnly = false,
    this.photoOnly = false,
  });

  final String queryId;
  final int ageMin;
  final int ageMax;
  final int heightMinCm;
  final int heightMaxCm;
  final String religion;
  final String community;
  final String motherTongue;
  final String city;
  final String education;
  final String maritalStatus;
  final bool verifiedOnly;
  final bool photoOnly;

  SearchFilters copyWith({
    String? queryId,
    int? ageMin,
    int? ageMax,
    int? heightMinCm,
    int? heightMaxCm,
    String? religion,
    String? community,
    String? motherTongue,
    String? city,
    String? education,
    String? maritalStatus,
    bool? verifiedOnly,
    bool? photoOnly,
  }) {
    return SearchFilters(
      queryId: queryId ?? this.queryId,
      ageMin: ageMin ?? this.ageMin,
      ageMax: ageMax ?? this.ageMax,
      heightMinCm: heightMinCm ?? this.heightMinCm,
      heightMaxCm: heightMaxCm ?? this.heightMaxCm,
      religion: religion ?? this.religion,
      community: community ?? this.community,
      motherTongue: motherTongue ?? this.motherTongue,
      city: city ?? this.city,
      education: education ?? this.education,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      photoOnly: photoOnly ?? this.photoOnly,
    );
  }
}
