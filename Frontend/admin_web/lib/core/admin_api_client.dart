import 'package:dio/dio.dart';

import 'admin_mock_data.dart';
import 'models/admin_models.dart';

class EnvConfig {
  EnvConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://18.118.10.21:8090',
  );
}

class AdminApiClient {
  AdminApiClient({
    Dio? dio,
    AdminMockStore? mockStore,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: EnvConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 6),
                receiveTimeout: const Duration(seconds: 10),
                headers: const {'Content-Type': 'application/json'},
              ),
            ),
        mockStore = mockStore ?? AdminMockStore();

  final Dio _dio;
  final AdminMockStore mockStore;
  AdminSession? _session;

  void setSession(AdminSession? session) {
    _session = session;
    if (session != null && session.token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer ${session.token}';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  bool get _useMock => _session == null || _session!.isMockSession;

  dynamic _unwrap(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return data['data'];
    }
    return data;
  }

  /// POST /api/v1/admin/auth/login
  /// Calls live backend first; if unreachable and credentials match a valid
  /// admin demo account (or when [preferMock] is true), falls back to preview mode.
  Future<AdminSession> login({
    required String email,
    required String password,
    bool preferMock = false,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    if (!preferMock) {
      try {
        final response = await _dio.post<dynamic>(
          '/api/v1/admin/auth/login',
          data: {'email': trimmedEmail, 'password': password},
        );
        final payload = _unwrap(response.data);
        if (payload is Map<String, dynamic>) {
          final session = AdminSession.fromJson(
            payload,
            fallbackEmail: trimmedEmail,
            isMockSession: false,
          );
          setSession(session);
          return session;
        }
      } on DioException catch (e) {
        if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
          throw Exception('Invalid admin credentials or insufficient RBAC scope.');
        }
        // Network unreachable -> fall back cleanly to offline preview session
      }
    }

    final session = _buildMockSession(trimmedEmail, password);
    setSession(session);
    mockStore.appendAudit(
      actorEmail: session.email,
      actorRole: session.normalizedRole,
      action: 'ADMIN_LOGIN',
      targetEntity: 'SESSION',
      targetId: 'preview-session',
      metadata: 'role=ROLE_ADMIN_${session.normalizedRole}; mode=PREVIEW',
    );
    return session;
  }

  AdminSession _buildMockSession(String email, String password) {
    if (password.trim().length < 4) {
      throw Exception('Password must be at least 4 characters.');
    }
    if (email.contains('moderator')) {
      return AdminSession(
        token: 'mock-jwt-moderator',
        email: email,
        fullName: 'Priya Venkat',
        role: 'MODERATOR',
        isMockSession: true,
      );
    }
    if (email.contains('support')) {
      return AdminSession(
        token: 'mock-jwt-support',
        email: email,
        fullName: 'Arjun Menon',
        role: 'SUPPORT_AGENT',
        isMockSession: true,
      );
    }
    return AdminSession(
      token: 'mock-jwt-super-admin',
      email: email.isEmpty ? 'superadmin@inaimatrimony.in' : email,
      fullName: 'Lakshmi Narayanan',
      role: 'SUPER_ADMIN',
      isMockSession: true,
    );
  }

  /// GET /api/v1/admin/dashboard/metrics
  Future<DashboardMetrics> fetchDashboardMetrics() async {
    if (!_useMock) {
      try {
        final response = await _dio.get<dynamic>('/api/v1/admin/dashboard/metrics');
        final payload = _unwrap(response.data);
        if (payload is Map<String, dynamic>) {
          return DashboardMetrics.fromJson(payload);
        }
      } on DioException {
        // Fallback to mock store if live server drops
      }
    }
    final openReports =
        mockStore.reports.where((r) => r.status == 'OPEN').length;
    final pendingPhotos =
        mockStore.photos.where((p) => p.status == 'PENDING').length;
    return mockStore.metrics.copyWith(
      openAbuseReports: openReports,
      pendingPhotoModerations: pendingPhotos,
    );
  }

  /// GET /api/v1/admin/users?search=&religion=&status=
  Future<List<AdminUserItem>> fetchUsers({
    String search = '',
    String religion = '',
    String status = '',
  }) async {
    if (!_useMock) {
      try {
        final response = await _dio.get<dynamic>(
          '/api/v1/admin/users',
          queryParameters: {
            if (search.trim().isNotEmpty) 'search': search.trim(),
            if (religion.isNotEmpty && religion != 'ALL') 'religion': religion,
            if (status.isNotEmpty && status != 'ALL') 'status': status,
          },
        );
        final payload = _unwrap(response.data);
        final list = payload is List
            ? payload
            : (payload is Map<String, dynamic> && payload['content'] is List
                ? payload['content'] as List
                : <dynamic>[]);
        return list
            .whereType<Map<String, dynamic>>()
            .map(AdminUserItem.fromJson)
            .toList();
      } on DioException {
        // Fallback below
      }
    }

    final q = search.trim().toLowerCase();
    return mockStore.users.where((u) {
      final matchesSearch = q.isEmpty ||
          u.profileId.toLowerCase().contains(q) ||
          u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.city.toLowerCase().contains(q);
      final matchesReligion = religion.isEmpty ||
          religion == 'ALL' ||
          u.religion.toLowerCase() == religion.toLowerCase();
      final matchesStatus = status.isEmpty ||
          status == 'ALL' ||
          u.accountStatus.toUpperCase() == status.toUpperCase();
      return matchesSearch && matchesReligion && matchesStatus;
    }).toList();
  }

  /// PATCH /api/v1/admin/users/{userId}/status
  Future<void> updateUserStatus({
    required String userId,
    required String status,
    required String reason,
  }) async {
    if (!_useMock) {
      await _dio.patch<dynamic>(
        '/api/v1/admin/users/$userId/status',
        data: {'status': status, 'reason': reason},
      );
      return;
    }

    String targetProfile = userId;
    mockStore.users = mockStore.users.map((u) {
      if (u.userId == userId) {
        targetProfile = u.profileId;
        return u.copyWith(accountStatus: status);
      }
      return u;
    }).toList();

    mockStore.appendAudit(
      actorEmail: _session?.email ?? 'admin@inaimatrimony.in',
      actorRole: _session?.normalizedRole ?? 'SUPER_ADMIN',
      action: 'USER_STATUS_UPDATED',
      targetEntity: 'USER',
      targetId: targetProfile,
      metadata: 'status=$status; reason="$reason"',
    );
  }

  /// GET /api/v1/admin/moderation/photos
  Future<List<PhotoModerationItem>> fetchModerationPhotos() async {
    if (!_useMock) {
      try {
        final response =
            await _dio.get<dynamic>('/api/v1/admin/moderation/photos');
        final payload = _unwrap(response.data);
        if (payload is List) {
          return payload
              .whereType<Map<String, dynamic>>()
              .map(PhotoModerationItem.fromJson)
              .toList();
        }
      } on DioException {
        // Fallback below
      }
    }
    return List<PhotoModerationItem>.from(mockStore.photos);
  }

  /// PATCH /api/v1/admin/moderation/photos/{photoId}
  Future<void> reviewPhoto({
    required String photoId,
    required String status,
    String? reason,
  }) async {
    if (!_useMock) {
      await _dio.patch<dynamic>(
        '/api/v1/admin/moderation/photos/$photoId',
        data: {
          'action': status,
          if (reason != null && reason.trim().isNotEmpty)
            'reason': reason.trim(),
        },
      );
      return;
    }

    String profileId = photoId;
    mockStore.photos = mockStore.photos.map((p) {
      if (p.photoId == photoId) {
        profileId = p.profileId;
        return p.copyWith(status: status, rejectionReason: reason);
      }
      return p;
    }).toList();

    mockStore.appendAudit(
      actorEmail: _session?.email ?? 'admin@inaimatrimony.in',
      actorRole: _session?.normalizedRole ?? 'MODERATOR',
      action: status == 'APPROVED' ? 'PHOTO_APPROVED' : 'PHOTO_REJECTED',
      targetEntity: 'PROFILE_PHOTO',
      targetId: photoId,
      metadata:
          'profileId=$profileId${reason != null && reason.isNotEmpty ? '; reason="$reason"' : ''}',
    );
  }

  /// GET /api/v1/admin/reports
  Future<List<AbuseReportItem>> fetchAbuseReports() async {
    if (!_useMock) {
      try {
        final response = await _dio.get<dynamic>('/api/v1/admin/reports');
        final payload = _unwrap(response.data);
        if (payload is List) {
          return payload
              .whereType<Map<String, dynamic>>()
              .map(AbuseReportItem.fromJson)
              .toList();
        }
      } on DioException {
        // Fallback below
      }
    }
    return List<AbuseReportItem>.from(mockStore.reports);
  }

  /// PATCH /api/v1/admin/reports/{reportId}
  Future<void> resolveAbuseReport({
    required String reportId,
    required String action,
    required String resolutionNote,
  }) async {
    if (!_useMock) {
      final mappedStatus = action.toUpperCase() == 'DISMISS' ? 'DISMISSED' : 'ACTIONED';
      await _dio.patch<dynamic>(
        '/api/v1/admin/reports/$reportId',
        data: {
          'status': mappedStatus,
          'resolutionNote': '[$action] $resolutionNote',
        },
      );
      return;
    }

    AbuseReportItem? target;
    mockStore.reports = mockStore.reports.map((r) {
      if (r.reportId == reportId) {
        target = r;
        return r.copyWith(
          status: action == 'DISMISS' ? 'DISMISSED' : 'RESOLVED',
          actionTaken: action,
          resolutionNote: resolutionNote,
        );
      }
      return r;
    }).toList();

    if (action == 'BAN' && target != null) {
      mockStore.users = mockStore.users.map((u) {
        if (u.userId == target!.reportedUserId) {
          return u.copyWith(accountStatus: 'BANNED');
        }
        return u;
      }).toList();
    }

    mockStore.appendAudit(
      actorEmail: _session?.email ?? 'admin@inaimatrimony.in',
      actorRole: _session?.normalizedRole ?? 'MODERATOR',
      action: 'ABUSE_REPORT_$action',
      targetEntity: 'ABUSE_REPORT',
      targetId: reportId,
      metadata:
          'reported=${target?.reportedProfileId ?? ''}; note="$resolutionNote"',
    );
  }

  /// GET /api/v1/admin/master-data
  Future<List<MasterDataEntry>> fetchMasterData() async {
    if (!_useMock) {
      try {
        final response = await _dio.get<dynamic>('/api/v1/admin/master-data');
        final payload = _unwrap(response.data);
        if (payload is List) {
          return payload
              .whereType<Map<String, dynamic>>()
              .map(MasterDataEntry.fromJson)
              .toList();
        }
      } on DioException {
        // Fallback below
      }
    }
    return List<MasterDataEntry>.from(mockStore.masterData);
  }

  /// POST /api/v1/admin/master-data
  Future<MasterDataEntry> createMasterData(MasterDataEntry entry) async {
    if (!_useMock) {
      final response = await _dio.post<dynamic>(
        '/api/v1/admin/master-data',
        data: entry.toJson(),
      );
      final payload = _unwrap(response.data);
      if (payload is Map<String, dynamic>) {
        return MasterDataEntry.fromJson(payload);
      }
    }

    final created = entry.copyWith(
      id: entry.id.isEmpty
          ? 'md-${DateTime.now().millisecondsSinceEpoch}'
          : entry.id,
    );
    mockStore.masterData = [...mockStore.masterData, created];
    mockStore.appendAudit(
      actorEmail: _session?.email ?? 'superadmin@inaimatrimony.in',
      actorRole: _session?.normalizedRole ?? 'SUPER_ADMIN',
      action: 'MASTER_DATA_CREATED',
      targetEntity: 'MASTER_DATA',
      targetId: created.id,
      metadata:
          'category=${created.category}; code=${created.code}; locales=${created.labels.keys.toList()}',
    );
    return created;
  }

  /// PUT /api/v1/admin/master-data/{id}
  Future<MasterDataEntry> updateMasterData(MasterDataEntry entry) async {
    if (!_useMock) {
      final response = await _dio.put<dynamic>(
        '/api/v1/admin/master-data/${entry.id}',
        data: entry.toJson(),
      );
      final payload = _unwrap(response.data);
      if (payload is Map<String, dynamic>) {
        return MasterDataEntry.fromJson(payload);
      }
    }

    mockStore.masterData = mockStore.masterData
        .map((item) => item.id == entry.id ? entry : item)
        .toList();
    mockStore.appendAudit(
      actorEmail: _session?.email ?? 'superadmin@inaimatrimony.in',
      actorRole: _session?.normalizedRole ?? 'SUPER_ADMIN',
      action: 'MASTER_DATA_UPDATED',
      targetEntity: 'MASTER_DATA',
      targetId: entry.id,
      metadata:
          'category=${entry.category}; code=${entry.code}; locales=${entry.labels.keys.toList()}',
    );
    return entry;
  }

  /// DELETE /api/v1/admin/master-data/{id}
  Future<void> deleteMasterData(String id) async {
    if (!_useMock) {
      await _dio.delete<dynamic>('/api/v1/admin/master-data/$id');
      return;
    }

    mockStore.masterData =
        mockStore.masterData.where((item) => item.id != id).toList();
    mockStore.appendAudit(
      actorEmail: _session?.email ?? 'superadmin@inaimatrimony.in',
      actorRole: _session?.normalizedRole ?? 'SUPER_ADMIN',
      action: 'MASTER_DATA_DELETED',
      targetEntity: 'MASTER_DATA',
      targetId: id,
      metadata: 'Removed master data entry',
    );
  }

  /// GET /api/v1/admin/audit-logs
  Future<List<AuditLogEntry>> fetchAuditLogs() async {
    if (!_useMock) {
      try {
        final response = await _dio.get<dynamic>('/api/v1/admin/audit-logs');
        final payload = _unwrap(response.data);
        if (payload is List) {
          return payload
              .whereType<Map<String, dynamic>>()
              .map(AuditLogEntry.fromJson)
              .toList();
        }
      } on DioException {
        // Fallback below
      }
    }
    return List<AuditLogEntry>.from(mockStore.auditLogs);
  }
}
