import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/env_config.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../network/api_client.dart';
import '../network/ws_chat_client.dart';

// --- Locale (6 launch languages) ---
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en')) {
    _loadSaved();
  }

  static const _prefsKey = 'inai_selected_locale';

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsKey);
      if (code != null && LanguageOption.all.any((l) => l.code == code)) {
        state = Locale(code);
      }
    } catch (_) {
      // Ignore in widget tests without mock preferences.
    }
  }

  Future<void> setLocale(String langCode) async {
    state = Locale(langCode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, langCode);
    } catch (_) {}
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>(
  (ref) => LocaleNotifier(),
);

// --- API & WebSocket clients ---
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    getToken: () => ref.read(authProvider).token ?? '',
    getLocale: () => ref.read(localeProvider).languageCode,
    onVerificationRequired: () {
      ref.read(authProvider.notifier).markVerificationRequired();
    },
  );
});

final wsChatClientProvider = Provider<WsChatClient>((ref) {
  final client = WsChatClient();
  ref.onDispose(client.disconnect);
  return client;
});

// --- Auth & Dual Verification Gate ---
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref, [AuthState initial = const AuthState()]) : super(initial);

  final Ref _ref;

  Future<bool> register({
    required String mobile,
    required String email,
    required String password,
    String countryCode = '+91',
    String fullName = 'Karthik Subramanian',
  }) async {
    final digitsOnly = mobile.replaceAll(RegExp(r'[^0-9]'), '');
    final normalizedMobile = digitsOnly.length > 10 && digitsOnly.startsWith('91')
        ? digitsOnly.substring(2)
        : digitsOnly;
    try {
      final res = await _ref.read(apiClientProvider).register({
        'countryCode': countryCode,
        'mobileNumber': normalizedMobile,
        'email': email,
        'password': password,
        'preferredLanguage': _ref.read(localeProvider).languageCode,
      });
      state = state.copyWith(
        token: res['accessToken']?.toString() ?? 'token-live',
        refreshToken: res['refreshToken']?.toString(),
        userId: res['userId']?.toString(),
        profileCode: res['profileCode']?.toString() ?? state.profileCode,
        mobile: '$countryCode $normalizedMobile',
        email: email,
        fullName: fullName,
        isAuthenticated: true,
        mobileVerified: res['mobileVerified'] == true,
        emailVerified: res['emailVerified'] == true,
        mobileDevOtp: res['devMobileOtp']?.toString() ?? res['mobileDevOtp']?.toString(),
        emailDevOtp: res['devEmailOtp']?.toString() ?? res['emailDevOtp']?.toString(),
        verificationRequiredRedirect: false,
      );
      return true;
    } catch (_) {
      if (!EnvConfig.enableOfflineDemoFallback) return false;
      state = state.copyWith(
        token: 'demo-jwt-token',
        mobile: '$countryCode $normalizedMobile',
        email: email,
        fullName: fullName,
        isAuthenticated: true,
        mobileVerified: false,
        emailVerified: false,
        mobileDevOtp: '482916',
        emailDevOtp: '739104',
        verificationRequiredRedirect: false,
      );
      return true;
    }
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final res = await _ref.read(apiClientProvider).login({
        'identifier': identifier,
        'password': password,
      });
      final mobileVerified = res['mobileVerified'] == true;
      final emailVerified = res['emailVerified'] == true;
      state = state.copyWith(
        token: res['accessToken']?.toString() ?? 'token-live',
        refreshToken: res['refreshToken']?.toString(),
        userId: res['userId']?.toString(),
        profileCode: res['profileCode']?.toString() ?? state.profileCode,
        fullName: res['fullName']?.toString() ?? state.fullName,
        email: identifier.contains('@') ? identifier : state.email,
        mobile: identifier.contains('@') ? state.mobile : identifier,
        isAuthenticated: true,
        mobileVerified: mobileVerified,
        emailVerified: emailVerified,
        verificationRequiredRedirect: !(mobileVerified && emailVerified),
        profileCompleted: mobileVerified && emailVerified,
      );
      if (mobileVerified && emailVerified) {
        _ref.read(matchesProvider.notifier).loadFromApi();
        _ref.read(interestsProvider.notifier).loadFromApi();
        _ref.read(contactSharesProvider.notifier).loadFromApi();
        _ref.read(conversationsProvider.notifier).loadFromApi();
      }
      return true;
    } catch (_) {
      if (!EnvConfig.enableOfflineDemoFallback) return false;
      state = state.copyWith(
        token: 'demo-jwt-token',
        email: identifier.contains('@') ? identifier : state.email,
        mobile: identifier.contains('@') ? state.mobile : identifier,
        isAuthenticated: true,
        mobileVerified: true,
        emailVerified: true,
        verificationRequiredRedirect: false,
        profileCompleted: true,
      );
      return true;
    }
  }

  Future<void> sendOtp({required bool isMobile}) async {
    final channel = isMobile ? 'MOBILE' : 'EMAIL';
    try {
      final res = await _ref.read(apiClientProvider).sendOtp(channel: channel);
      final devOtp = res['devOtp']?.toString() ?? (isMobile ? '482916' : '739104');
      state = isMobile
          ? state.copyWith(mobileDevOtp: devOtp)
          : state.copyWith(emailDevOtp: devOtp);
    } catch (_) {
      final fallback = isMobile ? '482916' : '739104';
      state = isMobile
          ? state.copyWith(mobileDevOtp: fallback)
          : state.copyWith(emailDevOtp: fallback);
    }
  }

  Future<bool> verifyOtp({required bool isMobile, required String code}) async {
    final trimmed = code.trim();
    if (trimmed.length < 4) return false;
    final channel = isMobile ? 'MOBILE' : 'EMAIL';
    try {
      await _ref.read(apiClientProvider).verifyOtp(channel: channel, code: trimmed);
    } catch (_) {
      if (!EnvConfig.enableOfflineDemoFallback) return false;
      // Offline demo check accepts devOtp or any 6-digit code
      final expected = isMobile ? state.mobileDevOtp : state.emailDevOtp;
      if (expected != null && trimmed != expected && trimmed.length != 6) {
        return false;
      }
    }
    final nextMobile = isMobile ? true : state.mobileVerified;
    final nextEmail = isMobile ? state.emailVerified : true;
    state = state.copyWith(
      mobileVerified: nextMobile,
      emailVerified: nextEmail,
      clearMobileDevOtp: isMobile,
      clearEmailDevOtp: !isMobile,
      verificationRequiredRedirect: !(nextMobile && nextEmail),
    );
    if (nextMobile && nextEmail) {
      _ref.read(matchesProvider.notifier).loadFromApi();
      _ref.read(interestsProvider.notifier).loadFromApi();
      _ref.read(contactSharesProvider.notifier).loadFromApi();
      _ref.read(conversationsProvider.notifier).loadFromApi();
    }
    return true;
  }

  void markVerificationRequired() {
    state = state.copyWith(verificationRequiredRedirect: true);
  }

  void completeProfile() {
    state = state.copyWith(profileCompleted: true);
  }

  void upgradeTier(String tier) {
    state = state.copyWith(subscriptionTier: tier);
  }

  void toggleHidden(bool hidden) {
    state = state.copyWith(isHidden: hidden);
  }

  void signInDemoVerified() {
    state = const AuthState(
      token: 'demo-jwt-token',
      profileCode: 'IM10042',
      mobile: '+91 98401 12345',
      email: 'karthik.r@example.com',
      fullName: 'Karthik Subramanian',
      isAuthenticated: true,
      mobileVerified: true,
      emailVerified: true,
      profileCompleted: true,
    );
  }

  void logout() {
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);

// --- 5-Step Profile Draft ---
class ProfileDraftNotifier extends StateNotifier<ProfileDraft> {
  ProfileDraftNotifier([super.initial = const ProfileDraft(fullName: 'Karthik Subramanian')]);

  void update(ProfileDraft Function(ProfileDraft current) updater) {
    state = updater(state);
  }

  void setReligion(String religion) {
    state = state.copyWith(religion: religion);
  }
}

final profileDraftProvider = StateNotifierProvider<ProfileDraftNotifier, ProfileDraft>(
  (ref) => ProfileDraftNotifier(),
);

// --- Matches State ---
class MatchesNotifier extends StateNotifier<List<MatchProfile>> {
  MatchesNotifier(this._ref) : super(List<MatchProfile>.from(DemoData.matches));

  final Ref _ref;

  Future<void> loadFromApi() async {
    try {
      final raw = await _ref.read(apiClientProvider).getMatches();
      if (raw.isEmpty) return;
      final loaded = raw.whereType<Map>().map<MatchProfile>((item) {
        final m = Map<String, dynamic>.from(item);
        final fullName = m['fullName']?.toString() ?? 'Member';
        final parts = fullName.trim().split(RegExp(r'\s+'));
        final initials = parts.length >= 2
            ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
            : fullName.substring(0, fullName.length >= 2 ? 2 : 1).toUpperCase();
        final heightCm = (m['heightCm'] as num?)?.toInt() ?? 165;
        final totalInches = (heightCm / 2.54).round();
        final feet = totalInches ~/ 12;
        final inches = totalInches % 12;
        String prettyEnum(String? raw, String fallback) {
          if (raw == null || raw.trim().isEmpty) return fallback;
          return raw
              .trim()
              .split('_')
              .where((p) => p.isNotEmpty)
              .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
              .join(' ');
        }
        String prettyLang(String? code) {
          const map = {
            'en': 'English',
            'ta': 'Tamil',
            'te': 'Telugu',
            'ml': 'Malayalam',
            'kn': 'Kannada',
            'hi': 'Hindi',
          };
          final k = (code ?? '').trim().toLowerCase();
          return map[k] ?? prettyEnum(code, 'Tamil');
        }
        return MatchProfile(
          profileCode: m['profileCode']?.toString() ?? '',
          fullName: fullName,
          initials: initials,
          age: (m['age'] as num?)?.toInt() ?? 27,
          heightDisplay: "$feet'$inches\" ($heightCm cm)",
          heightCm: heightCm,
          religion: prettyEnum(m['religion']?.toString(), 'Hindu'),
          community: m['community']?.toString() ?? '',
          motherTongue: prettyLang(m['motherTongue']?.toString()),
          maritalStatus: prettyEnum(m['maritalStatus']?.toString(), 'Never Married'),
          education: m['education']?.toString() ?? '',
          occupation: m['occupation']?.toString() ?? '',
          income: m['annualIncomeInr'] != null
              ? '₹${((m['annualIncomeInr'] as num) / 100000).toStringAsFixed(0)} LPA'
              : 'Not disclosed',
          city: m['city']?.toString() ?? '',
          state: m['state']?.toString() ?? '',
          nativePlace: m['city']?.toString() ?? '',
          familyType: 'Nuclear',
          familyValues: 'Traditional',
          fathersOccupation: 'Verified',
          mothersOccupation: 'Verified',
          siblingsText: 'Details on profile',
          diet: 'Vegetarian',
          createdBy: 'Verified Member',
          about: 'Verified Inai Matrimony member.',
          isVerified: m['verified'] == true || m['dualVerified'] == true,
          photoUrl: m['primaryPhotoUrl']?.toString(),
          hasPhoto: m['primaryPhotoUrl'] != null,
          isShortlisted: m['shortlisted'] == true,
          interestStatus: _parseInterestStatus(m['interestStatus']?.toString()),
          compatibilityScore: (m['matchScore'] as num?)?.toInt() ?? 80,
          contactVisible: false,
          maskedPhone: '+91 XXXXX XXXXX',
          maskedEmail: 'x***@***.com',
        );
      }).toList();
      if (loaded.isNotEmpty) {
        state = loaded;
      }
    } catch (_) {
      // Keep demo data if offline.
    }
  }

  InterestStatus _parseInterestStatus(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'ACCEPTED':
        return InterestStatus.accepted;
      case 'PENDING':
      case 'SENT':
        return InterestStatus.sent;
      case 'DECLINED':
        return InterestStatus.declined;
      case 'WITHDRAWN':
        return InterestStatus.withdrawn;
      default:
        return InterestStatus.none;
    }
  }

  String _prettyText(String? raw, String fallback) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    return raw
        .trim()
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  Future<void> loadProfileDetail(String profileCode) async {
    try {
      final d = await _ref.read(apiClientProvider).getProfileByCode(profileCode);
      if (d.isEmpty) return;
      final rel = d['religionDetails'] is Map
          ? Map<String, dynamic>.from(d['religionDetails'] as Map)
          : <String, dynamic>{};
      final fam = d['familyDetails'] is Map
          ? Map<String, dynamic>.from(d['familyDetails'] as Map)
          : <String, dynamic>{};

      final contactVisible = d['contactVisible'] == true;
      final reqStatus = (d['contactRequestStatus']?.toString() ?? '').toUpperCase();
      final ContactShareStatus contactStatus;
      if (contactVisible) {
        contactStatus = ContactShareStatus.approved;
      } else if (reqStatus == 'PENDING') {
        contactStatus = ContactShareStatus.pendingOutgoing;
      } else if (reqStatus == 'DECLINED') {
        contactStatus = ContactShareStatus.declined;
      } else if (reqStatus == 'REVOKED') {
        contactStatus = ContactShareStatus.revoked;
      } else {
        contactStatus = ContactShareStatus.none;
      }

      final bros = (fam['brothersCount'] as num?)?.toInt();
      final sis = (fam['sistersCount'] as num?)?.toInt();
      final siblingsStr = (bros != null || sis != null)
          ? '${bros ?? 0} Brother(s), ${sis ?? 0} Sister(s)'
          : null;

      state = [
        for (final m in state)
          if (m.profileCode == profileCode)
            m.copyWith(
              subCaste: d['subCommunity']?.toString() ?? m.subCaste,
              rasi: _prettyText(rel['rasi']?.toString(), m.rasi.isEmpty ? 'Not specified' : m.rasi),
              nakshatra: _prettyText(
                  rel['nakshatra']?.toString(), m.nakshatra.isEmpty ? 'Not specified' : m.nakshatra),
              dosham: _prettyText(rel['dosham']?.toString(), m.dosham.isEmpty ? 'None' : m.dosham),
              sectOrDenomination: rel['sect']?.toString() ??
                  rel['denomination']?.toString() ??
                  m.sectOrDenomination,
              about: (d['bio']?.toString().trim().isNotEmpty == true)
                  ? d['bio'].toString()
                  : m.about,
              diet: _prettyText(d['diet']?.toString(), m.diet),
              createdBy: _prettyText(d['profileCreatedBy']?.toString(), m.createdBy),
              familyType: _prettyText(fam['familyType']?.toString(), m.familyType),
              familyValues: _prettyText(fam['familyValues']?.toString(), m.familyValues),
              fathersOccupation: fam['fatherOccupation']?.toString() ?? m.fathersOccupation,
              mothersOccupation: fam['motherOccupation']?.toString() ?? m.mothersOccupation,
              siblingsText: siblingsStr ?? m.siblingsText,
              nativePlace: fam['nativePlace']?.toString() ?? m.nativePlace,
              isVerified: d['verified'] == true ? true : m.isVerified,
              isShortlisted: d['shortlisted'] == true ? true : m.isShortlisted,
              interestStatus: d['interestStatus'] != null
                  ? _parseInterestStatus(d['interestStatus']?.toString())
                  : m.interestStatus,
              contactVisible: contactVisible,
              contactStatus: contactStatus,
              maskedPhone: d['maskedPhone']?.toString() ?? m.maskedPhone,
              maskedEmail: d['maskedEmail']?.toString() ?? m.maskedEmail,
              realPhone: d['phoneNumber']?.toString(),
              realEmail: d['email']?.toString(),
            )
          else
            m,
      ];
    } catch (_) {
      // Keep current cached state if offline.
    }
  }

  void toggleShortlist(String profileCode) {
    final idx = state.indexWhere((m) => m.profileCode == profileCode);
    if (idx == -1) return;
    final nextVal = !state[idx].isShortlisted;
    state = [
      for (final m in state)
        if (m.profileCode == profileCode) m.copyWith(isShortlisted: nextVal) else m,
    ];
    try {
      final api = _ref.read(apiClientProvider);
      if (nextVal) {
        api.addShortlist(profileCode);
      } else {
        api.removeShortlist(profileCode);
      }
    } catch (_) {}
  }

  void sendInterest(String profileCode) {
    state = [
      for (final m in state)
        if (m.profileCode == profileCode)
          m.copyWith(interestStatus: InterestStatus.sent)
        else
          m,
    ];
    final target = state.where((m) => m.profileCode == profileCode).firstOrNull;
    if (target != null) {
      _ref.read(interestsProvider.notifier).addSent(target);
    }
    try {
      _ref.read(apiClientProvider).sendInterest(profileCode);
    } catch (_) {}
  }

  void requestContact(String profileCode) {
    state = [
      for (final m in state)
        if (m.profileCode == profileCode)
          m.copyWith(contactStatus: ContactShareStatus.pendingOutgoing)
        else
          m,
    ];
    final target = state.where((m) => m.profileCode == profileCode).firstOrNull;
    if (target != null) {
      _ref.read(contactSharesProvider.notifier).addOutgoing(target);
    }
    try {
      _ref.read(apiClientProvider).requestContact(profileCode);
    } catch (_) {}
  }

  void setContactStatus(String profileCode, ContactShareStatus status) {
    state = [
      for (final m in state)
        if (m.profileCode == profileCode)
          m.copyWith(
            contactStatus: status,
            contactVisible: status == ContactShareStatus.approved,
          )
        else
          m,
    ];
  }
}

final matchesProvider = StateNotifierProvider<MatchesNotifier, List<MatchProfile>>(
  (ref) => MatchesNotifier(ref),
);

// --- Interests State ---
class InterestsNotifier extends StateNotifier<List<InterestRequest>> {
  InterestsNotifier(this._ref) : super(List<InterestRequest>.from(DemoData.interests));

  final Ref _ref;

  Future<void> loadFromApi() async {
    try {
      final api = _ref.read(apiClientProvider);
      final received = await api.getInterests(tab: 'received');
      final sent = await api.getInterests(tab: 'sent');
      final mapped = <InterestRequest>[];
      for (final raw in [...received, ...sent]) {
        if (raw is! Map) continue;
        final m = Map<String, dynamic>.from(raw);
        final incoming = (m['direction']?.toString() ?? '').toUpperCase() == 'RECEIVED';
        final code = incoming
            ? (m['senderProfileCode']?.toString() ?? '')
            : (m['receiverProfileCode']?.toString() ?? '');
        mapped.add(InterestRequest(
          id: m['id']?.toString() ?? '',
          profileCode: code,
          fullName: m['counterpartName']?.toString() ?? code,
          subtitle: '${m['counterpartAge'] ?? 28} yrs • ${m['counterpartReligion'] ?? ''} • ${m['counterpartCity'] ?? ''}',
          sentAt: 'Recent',
          incoming: incoming,
          status: m['status']?.toString() ?? 'PENDING',
        ));
      }
      if (mapped.isNotEmpty) {
        state = mapped;
      }
    } catch (_) {}
  }

  void updateStatus(String id, String status) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(status: status) else item,
    ];
    final action = switch (status.toUpperCase()) {
      'ACCEPTED' => 'ACCEPT',
      'DECLINED' => 'DECLINE',
      'WITHDRAWN' => 'WITHDRAW',
      _ => status.toUpperCase(),
    };
    try {
      _ref.read(apiClientProvider).updateInterest(id, action);
    } catch (_) {}
  }

  void addSent(MatchProfile target) {
    if (state.any((i) => i.profileCode == target.profileCode && !i.incoming)) return;
    state = [
      InterestRequest(
        id: 'INT-${DateTime.now().millisecondsSinceEpoch}',
        profileCode: target.profileCode,
        fullName: target.fullName,
        subtitle: '${target.age} yrs • ${target.education} • ${target.city}',
        sentAt: 'Just now',
        incoming: false,
        status: 'PENDING',
      ),
      ...state,
    ];
  }
}

final interestsProvider = StateNotifierProvider<InterestsNotifier, List<InterestRequest>>(
  (ref) => InterestsNotifier(ref),
);

// --- Contact Shares State ---
class ContactSharesNotifier extends StateNotifier<List<ContactShareRecord>> {
  ContactSharesNotifier(this._ref) : super(List<ContactShareRecord>.from(DemoData.contactShares));

  final Ref _ref;

  Future<void> loadFromApi() async {
    try {
      final api = _ref.read(apiClientProvider);
      final incoming = await api.getContactRequests(direction: 'incoming');
      final outgoing = await api.getContactRequests(direction: 'outgoing');
      final mapped = <ContactShareRecord>[];
      for (final raw in [...incoming, ...outgoing]) {
        if (raw is! Map) continue;
        final m = Map<String, dynamic>.from(raw);
        final isIncoming = (m['direction']?.toString() ?? '').toUpperCase() == 'INCOMING';
        final rawStatus = (m['status']?.toString() ?? 'PENDING').toUpperCase();
        final status = switch (rawStatus) {
          'APPROVED' => ContactShareStatus.approved,
          'DECLINED' => ContactShareStatus.declined,
          'REVOKED' => ContactShareStatus.revoked,
          _ => isIncoming
              ? ContactShareStatus.pendingIncoming
              : ContactShareStatus.pendingOutgoing,
        };
        final code = isIncoming
            ? (m['requesterProfileCode']?.toString() ?? '')
            : (m['ownerProfileCode']?.toString() ?? '');
        mapped.add(ContactShareRecord(
          id: m['id']?.toString() ?? '',
          profileCode: code,
          fullName: m['counterpartName']?.toString() ?? code,
          city: m['counterpartCity']?.toString() ?? '',
          requestedAt: 'Recent',
          status: status,
          incoming: isIncoming,
        ));
      }
      if (mapped.isNotEmpty) {
        state = mapped;
      }
    } catch (_) {}
  }

  void addOutgoing(MatchProfile target) {
    if (state.any((r) => r.profileCode == target.profileCode)) return;
    state = [
      ContactShareRecord(
        id: 'CS-${DateTime.now().millisecondsSinceEpoch}',
        profileCode: target.profileCode,
        fullName: target.fullName,
        city: target.city,
        requestedAt: 'Just now',
        status: ContactShareStatus.pendingOutgoing,
        incoming: false,
        phone: target.realPhone,
        email: target.realEmail,
      ),
      ...state,
    ];
  }

  void updateStatus(String id, ContactShareStatus status) {
    ContactShareRecord? updated;
    state = [
      for (final r in state)
        if (r.id == id) (updated = r.copyWith(status: status)) else r,
    ];
    if (updated != null) {
      _ref.read(matchesProvider.notifier).setContactStatus(updated.profileCode, status);
    }
    final action = switch (status) {
      ContactShareStatus.approved => 'APPROVE',
      ContactShareStatus.declined => 'DECLINE',
      ContactShareStatus.revoked => 'REVOKE',
      _ => null,
    };
    if (action != null) {
      try {
        _ref.read(apiClientProvider).updateContactRequest(id, action);
      } catch (_) {}
    }
  }
}

final contactSharesProvider =
    StateNotifierProvider<ContactSharesNotifier, List<ContactShareRecord>>(
  (ref) => ContactSharesNotifier(ref),
);

// --- Chat Conversations State ---
class ConversationsNotifier extends StateNotifier<List<ChatConversation>> {
  ConversationsNotifier(this._ref) : super(List<ChatConversation>.from(DemoData.conversations));

  final Ref _ref;

  Future<void> loadFromApi() async {
    try {
      final raw = await _ref.read(apiClientProvider).getConversations();
      if (raw.isEmpty) return;
      final loaded = <ChatConversation>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final m = Map<String, dynamic>.from(item);
        final fullName = m['counterpartName']?.toString() ?? 'Member';
        final parts = fullName.trim().split(RegExp(r'\s+'));
        final initials = parts.length >= 2
            ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
            : fullName.substring(0, fullName.length >= 2 ? 2 : 1).toUpperCase();
        loaded.add(ChatConversation(
          id: m['id']?.toString() ?? '',
          profileCode: m['counterpartProfileCode']?.toString() ?? '',
          fullName: fullName,
          initials: initials,
          lastMessage: m['lastMessageText']?.toString() ?? 'Start a respectful family conversation.',
          lastTime: 'Recent',
          isBlocked: m['blocked'] == true,
          contactApproved: m['contactVisible'] == true,
          messages: const [],
        ));
      }
      if (loaded.isNotEmpty) {
        state = loaded;
        _ref.read(selectedChatIdProvider.notifier).state = loaded.first.id;
      }
    } catch (_) {}
  }

  void sendMessage(String conversationId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final msg = ChatMessage(
      id: 'm-${DateTime.now().millisecondsSinceEpoch}',
      senderMe: true,
      text: trimmed,
      timestamp: 'Just now',
    );
    state = [
      for (final c in state)
        if (c.id == conversationId)
          c.copyWith(
            lastMessage: trimmed,
            lastTime: 'Just now',
            messages: [...c.messages, msg],
          )
        else
          c,
    ];
    try {
      _ref.read(wsChatClientProvider).sendChatFrame(conversationId: conversationId, body: trimmed);
      _ref.read(apiClientProvider).sendMessage(conversationId, trimmed);
    } catch (_) {}
  }

  Future<void> openOrCreateForProfile(MatchProfile profile) async {
    final exists = state.any((c) => c.profileCode == profile.profileCode);
    if (exists) {
      final conv = state.firstWhere((c) => c.profileCode == profile.profileCode);
      _ref.read(selectedChatIdProvider.notifier).state = conv.id;
      return;
    }
    String convId = 'CONV-${DateTime.now().millisecondsSinceEpoch}';
    try {
      final res = await _ref.read(apiClientProvider).openConversation(profile.profileCode);
      if (res['id'] != null && res['id'].toString().isNotEmpty) {
        convId = res['id'].toString();
      }
    } catch (_) {}
    final conv = ChatConversation(
      id: convId,
      profileCode: profile.profileCode,
      fullName: profile.fullName,
      initials: profile.initials,
      lastMessage: 'Start a respectful family conversation.',
      lastTime: 'Now',
      contactApproved: profile.contactVisible,
      messages: const [
        ChatMessage(
          id: 'sys-open',
          senderMe: false,
          text: 'Conversation started inside Inai Matrimony. Contact details remain protected until mutual approval.',
          timestamp: 'Now',
          kind: ChatMessageKind.system,
        ),
      ],
    );
    state = [conv, ...state];
    _ref.read(selectedChatIdProvider.notifier).state = convId;
  }

  void blockConversation(String conversationId) {
    state = [
      for (final c in state)
        if (c.id == conversationId) c.copyWith(isBlocked: true) else c,
    ];
    try {
      _ref.read(apiClientProvider).blockConversation(conversationId);
    } catch (_) {}
  }

  void unblockConversation(String conversationId) {
    state = [
      for (final c in state)
        if (c.id == conversationId) c.copyWith(isBlocked: false) else c,
    ];
  }

  void markContactApproved(String conversationId) {
    state = [
      for (final c in state)
        if (c.id == conversationId)
          c.copyWith(
            contactApproved: true,
            messages: [
              ...c.messages,
              const ChatMessage(
                id: 'sys-approved',
                senderMe: true,
                text: 'Contact details approved and shared securely.',
                timestamp: 'Just now',
                kind: ChatMessageKind.contactApprovedCard,
              ),
            ],
          )
        else
          c,
    ];
  }
}

final conversationsProvider =
    StateNotifierProvider<ConversationsNotifier, List<ChatConversation>>(
  (ref) => ConversationsNotifier(ref),
);

final selectedChatIdProvider = StateProvider<String?>((ref) => 'CONV-1');

// --- Notifications ---
class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier() : super(List<AppNotification>.from(DemoData.notifications));

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  (ref) => NotificationsNotifier(),
);

// --- Search Filters ---
final searchFiltersProvider = StateProvider<SearchFilters>((ref) => const SearchFilters());
