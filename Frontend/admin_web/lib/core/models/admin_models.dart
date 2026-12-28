class AdminSession {
  const AdminSession({
    required this.token,
    required this.email,
    required this.fullName,
    required this.role,
    this.isMockSession = false,
  });

  final String token;
  final String email;
  final String fullName;

  /// One of: SUPER_ADMIN, MODERATOR, SUPPORT_AGENT
  final String role;
  final bool isMockSession;

  String get normalizedRole =>
      role.replaceFirst('ROLE_ADMIN_', '').replaceFirst('ROLE_', '');

  bool get isSuperAdmin => normalizedRole == 'SUPER_ADMIN';
  bool get canModerate =>
      normalizedRole == 'SUPER_ADMIN' || normalizedRole == 'MODERATOR';
  bool get canManageMasterData => normalizedRole == 'SUPER_ADMIN';

  factory AdminSession.fromJson(
    Map<String, dynamic> json, {
    String? fallbackEmail,
    bool isMockSession = false,
  }) {
    final user = json['admin'] is Map<String, dynamic>
        ? json['admin'] as Map<String, dynamic>
        : (json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : json);
    return AdminSession(
      token: (json['token'] ?? json['accessToken'] ?? '').toString(),
      email: (user['email'] ?? fallbackEmail ?? 'admin@inaimatrimony.in')
          .toString(),
      fullName: (user['fullName'] ?? user['name'] ?? 'Admin User').toString(),
      role: (user['role'] ?? json['role'] ?? 'SUPER_ADMIN').toString(),
      isMockSession: isMockSession,
    );
  }
}

class DashboardMetrics {
  const DashboardMetrics({
    required this.totalRegisteredUsers,
    required this.dualVerifiedUsers,
    required this.pendingVerification,
    required this.activeChatsToday,
    required this.contactSharesApproved,
    required this.contactSharesDenied,
    required this.openAbuseReports,
    required this.pendingPhotoModerations,
    required this.byReligion,
    required this.byLanguage,
    required this.byGender,
    required this.activeProfile,
    required this.twilioEnabled,
    required this.devOtpExposed,
  });

  final int totalRegisteredUsers;
  final int dualVerifiedUsers;
  final int pendingVerification;
  final int activeChatsToday;
  final int contactSharesApproved;
  final int contactSharesDenied;
  final int openAbuseReports;
  final int pendingPhotoModerations;
  final Map<String, int> byReligion;
  final Map<String, int> byLanguage;
  final Map<String, int> byGender;
  final String activeProfile;
  final bool twilioEnabled;
  final bool devOtpExposed;

  DashboardMetrics copyWith({
    int? totalRegisteredUsers,
    int? dualVerifiedUsers,
    int? pendingVerification,
    int? activeChatsToday,
    int? contactSharesApproved,
    int? contactSharesDenied,
    int? openAbuseReports,
    int? pendingPhotoModerations,
    Map<String, int>? byReligion,
    Map<String, int>? byLanguage,
    Map<String, int>? byGender,
    String? activeProfile,
    bool? twilioEnabled,
    bool? devOtpExposed,
  }) {
    return DashboardMetrics(
      totalRegisteredUsers: totalRegisteredUsers ?? this.totalRegisteredUsers,
      dualVerifiedUsers: dualVerifiedUsers ?? this.dualVerifiedUsers,
      pendingVerification: pendingVerification ?? this.pendingVerification,
      activeChatsToday: activeChatsToday ?? this.activeChatsToday,
      contactSharesApproved:
          contactSharesApproved ?? this.contactSharesApproved,
      contactSharesDenied: contactSharesDenied ?? this.contactSharesDenied,
      openAbuseReports: openAbuseReports ?? this.openAbuseReports,
      pendingPhotoModerations:
          pendingPhotoModerations ?? this.pendingPhotoModerations,
      byReligion: byReligion ?? this.byReligion,
      byLanguage: byLanguage ?? this.byLanguage,
      byGender: byGender ?? this.byGender,
      activeProfile: activeProfile ?? this.activeProfile,
      twilioEnabled: twilioEnabled ?? this.twilioEnabled,
      devOtpExposed: devOtpExposed ?? this.devOtpExposed,
    );
  }

  factory DashboardMetrics.fromJson(Map<String, dynamic> json) {
    Map<String, int> parseIntMap(dynamic raw) {
      if (raw is Map) {
        return raw.map(
          (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
        );
      }
      return <String, int>{};
    }

    int readInt(List<String> keys, [int fallback = 0]) {
      for (final k in keys) {
        if (json[k] is num) return (json[k] as num).toInt();
      }
      return fallback;
    }

    return DashboardMetrics(
      totalRegisteredUsers: readInt(['totalRegisteredUsers', 'totalUsers']),
      dualVerifiedUsers: readInt(['dualVerifiedUsers', 'verifiedUsers']),
      pendingVerification: readInt(['pendingVerification', 'pendingUsers']),
      activeChatsToday: readInt(['activeChatsToday', 'activeChats']),
      contactSharesApproved: readInt(
        ['contactSharesApproved', 'contactShareRequestsApproved'],
      ),
      contactSharesDenied: readInt(
        ['contactSharesDenied', 'contactShareRequestsDenied'],
      ),
      openAbuseReports: readInt(['openAbuseReports', 'openReports']),
      pendingPhotoModerations: readInt(
        ['pendingPhotoModerations', 'pendingPhotos'],
      ),
      byReligion: parseIntMap(json['byReligion']),
      byLanguage: parseIntMap(json['byLanguage']),
      byGender: parseIntMap(json['byGender']),
      activeProfile: (json['activeProfile'] ?? 'DEV').toString().toUpperCase(),
      twilioEnabled: json['twilioEnabled'] == true,
      devOtpExposed: json['devOtpExposed'] == true,
    );
  }
}

class AdminUserItem {
  const AdminUserItem({
    required this.userId,
    required this.profileId,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.gender,
    required this.age,
    required this.religion,
    required this.community,
    required this.motherTongue,
    required this.city,
    required this.education,
    required this.occupation,
    required this.aboutMe,
    required this.mobileVerified,
    required this.emailVerified,
    required this.accountStatus,
    required this.createdAt,
    required this.lastActiveAt,
  });

  final String userId;
  final String profileId;
  final String fullName;
  final String email;
  final String mobile;
  final String gender;
  final int age;
  final String religion;
  final String community;
  final String motherTongue;
  final String city;
  final String education;
  final String occupation;
  final String aboutMe;
  final bool mobileVerified;
  final bool emailVerified;

  /// ACTIVE, SUSPENDED, BANNED
  final String accountStatus;
  final String createdAt;
  final String lastActiveAt;

  bool get isDualVerified => mobileVerified && emailVerified;

  AdminUserItem copyWith({
    String? accountStatus,
    bool? mobileVerified,
    bool? emailVerified,
  }) {
    return AdminUserItem(
      userId: userId,
      profileId: profileId,
      fullName: fullName,
      email: email,
      mobile: mobile,
      gender: gender,
      age: age,
      religion: religion,
      community: community,
      motherTongue: motherTongue,
      city: city,
      education: education,
      occupation: occupation,
      aboutMe: aboutMe,
      mobileVerified: mobileVerified ?? this.mobileVerified,
      emailVerified: emailVerified ?? this.emailVerified,
      accountStatus: accountStatus ?? this.accountStatus,
      createdAt: createdAt,
      lastActiveAt: lastActiveAt,
    );
  }

  factory AdminUserItem.fromJson(Map<String, dynamic> json) {
    return AdminUserItem(
      userId: (json['userId'] ?? json['id'] ?? '').toString(),
      profileId: (json['profileId'] ?? json['profileCode'] ?? 'INAI-0000')
          .toString(),
      fullName: (json['fullName'] ?? json['name'] ?? 'Unknown Member')
          .toString(),
      email: (json['email'] ?? '').toString(),
      mobile: (json['mobile'] ?? json['phone'] ?? '').toString(),
      gender: (json['gender'] ?? 'Female').toString(),
      age: (json['age'] as num?)?.toInt() ?? 27,
      religion: (json['religion'] ?? 'Hindu').toString(),
      community: (json['community'] ?? 'General').toString(),
      motherTongue: (json['motherTongue'] ?? 'Tamil').toString(),
      city: (json['city'] ?? 'Chennai').toString(),
      education: (json['education'] ?? 'B.Tech').toString(),
      occupation: (json['occupation'] ?? 'Software Engineer').toString(),
      aboutMe: (json['aboutMe'] ?? '').toString(),
      mobileVerified: json['mobileVerified'] == true,
      emailVerified: json['emailVerified'] == true,
      accountStatus: (json['accountStatus'] ?? json['status'] ?? 'ACTIVE')
          .toString()
          .toUpperCase(),
      createdAt: (json['createdAt'] ?? '2026-04-01').toString(),
      lastActiveAt: (json['lastActiveAt'] ?? 'Just now').toString(),
    );
  }
}

class PhotoModerationItem {
  const PhotoModerationItem({
    required this.photoId,
    required this.userId,
    required this.profileId,
    required this.fullName,
    required this.age,
    required this.city,
    required this.religion,
    required this.photoUrl,
    required this.aboutMe,
    required this.uploadedAt,
    required this.status,
    this.rejectionReason,
  });

  final String photoId;
  final String userId;
  final String profileId;
  final String fullName;
  final int age;
  final String city;
  final String religion;
  final String photoUrl;
  final String aboutMe;
  final String uploadedAt;

  /// PENDING, APPROVED, REJECTED
  final String status;
  final String? rejectionReason;

  PhotoModerationItem copyWith({
    String? status,
    String? rejectionReason,
  }) {
    return PhotoModerationItem(
      photoId: photoId,
      userId: userId,
      profileId: profileId,
      fullName: fullName,
      age: age,
      city: city,
      religion: religion,
      photoUrl: photoUrl,
      aboutMe: aboutMe,
      uploadedAt: uploadedAt,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  factory PhotoModerationItem.fromJson(Map<String, dynamic> json) {
    return PhotoModerationItem(
      photoId: (json['photoId'] ?? json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      profileId: (json['profileId'] ?? 'INAI-0000').toString(),
      fullName: (json['fullName'] ?? json['userName'] ?? 'Member').toString(),
      age: (json['age'] as num?)?.toInt() ?? 26,
      city: (json['city'] ?? 'Bengaluru').toString(),
      religion: (json['religion'] ?? 'Hindu').toString(),
      photoUrl: (json['photoUrl'] ?? json['url'] ?? '').toString(),
      aboutMe: (json['aboutMe'] ?? json['bio'] ?? '').toString(),
      uploadedAt: (json['uploadedAt'] ?? json['createdAt'] ?? 'Today')
          .toString(),
      status: (json['status'] ?? 'PENDING').toString().toUpperCase(),
      rejectionReason: json['rejectionReason']?.toString(),
    );
  }
}

class AbuseReportItem {
  const AbuseReportItem({
    required this.reportId,
    required this.category,
    required this.reporterProfileId,
    required this.reporterName,
    required this.reportedUserId,
    required this.reportedProfileId,
    required this.reportedName,
    required this.contextSnapshot,
    required this.status,
    required this.createdAt,
    this.actionTaken,
    this.resolutionNote,
  });

  final String reportId;

  /// FAKE_PROFILE, HARASSMENT, FINANCIAL_SCAM, INAPPROPRIATE_CHAT
  final String category;
  final String reporterProfileId;
  final String reporterName;
  final String reportedUserId;
  final String reportedProfileId;
  final String reportedName;
  final String contextSnapshot;

  /// OPEN, RESOLVED, DISMISSED
  final String status;
  final String createdAt;
  final String? actionTaken;
  final String? resolutionNote;

  AbuseReportItem copyWith({
    String? status,
    String? actionTaken,
    String? resolutionNote,
  }) {
    return AbuseReportItem(
      reportId: reportId,
      category: category,
      reporterProfileId: reporterProfileId,
      reporterName: reporterName,
      reportedUserId: reportedUserId,
      reportedProfileId: reportedProfileId,
      reportedName: reportedName,
      contextSnapshot: contextSnapshot,
      status: status ?? this.status,
      createdAt: createdAt,
      actionTaken: actionTaken ?? this.actionTaken,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }

  factory AbuseReportItem.fromJson(Map<String, dynamic> json) {
    return AbuseReportItem(
      reportId: (json['reportId'] ?? json['id'] ?? '').toString(),
      category: (json['category'] ?? json['reason'] ?? 'FAKE_PROFILE')
          .toString()
          .toUpperCase(),
      reporterProfileId: (json['reporterProfileId'] ?? 'INAI-1001').toString(),
      reporterName: (json['reporterName'] ?? 'Reporter').toString(),
      reportedUserId: (json['reportedUserId'] ?? '').toString(),
      reportedProfileId: (json['reportedProfileId'] ?? 'INAI-2002').toString(),
      reportedName: (json['reportedName'] ?? 'Reported Member').toString(),
      contextSnapshot: (json['contextSnapshot'] ?? json['description'] ?? '')
          .toString(),
      status: (json['status'] ?? 'OPEN').toString().toUpperCase(),
      createdAt: (json['createdAt'] ?? 'Today').toString(),
      actionTaken: json['actionTaken']?.toString(),
      resolutionNote: json['resolutionNote']?.toString(),
    );
  }
}

class MasterDataEntry {
  const MasterDataEntry({
    required this.id,
    required this.category,
    required this.code,
    required this.labels,
    this.sortOrder = 1,
    this.active = true,
  });

  final String id;

  /// RELIGION, COMMUNITY, MOTHER_TONGUE, CITY, EDUCATION, SUPPORTED_LANGUAGE
  final String category;
  final String code;

  /// ISO-639-1 language code -> localized display label
  final Map<String, String> labels;
  final int sortOrder;
  final bool active;

  MasterDataEntry copyWith({
    String? id,
    String? category,
    String? code,
    Map<String, String>? labels,
    int? sortOrder,
    bool? active,
  }) {
    return MasterDataEntry(
      id: id ?? this.id,
      category: category ?? this.category,
      code: code ?? this.code,
      labels: labels ?? this.labels,
      sortOrder: sortOrder ?? this.sortOrder,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'code': code,
      'labels': labels,
      'sortOrder': sortOrder,
      'active': active,
    };
  }

  factory MasterDataEntry.fromJson(Map<String, dynamic> json) {
    final rawLabels = json['labels'] ?? json['translations'];
    final parsedLabels = <String, String>{};
    if (rawLabels is Map) {
      for (final entry in rawLabels.entries) {
        parsedLabels[entry.key.toString()] = entry.value.toString();
      }
    }
    return MasterDataEntry(
      id: (json['id'] ?? '').toString(),
      category: (json['category'] ?? 'RELIGION').toString().toUpperCase(),
      code: (json['code'] ?? '').toString(),
      labels: parsedLabels,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 1,
      active: json['active'] != false,
    );
  }
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.timestamp,
    required this.actorEmail,
    required this.actorRole,
    required this.action,
    required this.targetEntity,
    required this.targetId,
    required this.metadata,
  });

  final String id;
  final String timestamp;
  final String actorEmail;
  final String actorRole;
  final String action;
  final String targetEntity;
  final String targetId;
  final String metadata;

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['metadata'] ?? json['details'] ?? '';
    return AuditLogEntry(
      id: (json['id'] ?? '').toString(),
      timestamp: (json['timestamp'] ?? json['createdAt'] ?? '').toString(),
      actorEmail: (json['actorEmail'] ?? json['actor'] ?? 'system').toString(),
      actorRole: (json['actorRole'] ?? json['role'] ?? 'SUPER_ADMIN')
          .toString(),
      action: (json['action'] ?? '').toString(),
      targetEntity: (json['targetEntity'] ?? json['entityType'] ?? '')
          .toString(),
      targetId: (json['targetId'] ?? json['entityId'] ?? '').toString(),
      metadata: rawMeta.toString(),
    );
  }
}
