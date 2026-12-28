import 'package:dio/dio.dart';

import '../config/env_config.dart';

typedef VerificationRequiredCallback = void Function();

/// Dio HTTP client configured with Bearer token injection, Accept-Language,
/// ApiResponse<T> unwrapping, and global 403 `VERIFICATION_REQUIRED` redirect callback.
class ApiClient {
  ApiClient({
    required String Function() getToken,
    required String Function() getLocale,
    required VerificationRequiredCallback onVerificationRequired,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: EnvConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 15),
            headers: const {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = getToken();
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept-Language'] = getLocale();
          handler.next(options);
        },
        onError: (error, handler) {
          final status = error.response?.statusCode;
          final data = error.response?.data;
          if (status == 403 && data is Map && data['code'] == 'VERIFICATION_REQUIRED') {
            onVerificationRequired();
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio dio;

  Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      if (map.containsKey('data') && map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      return map;
    }
    return <String, dynamic>{};
  }

  List<dynamic> _unwrapList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map && raw['data'] is List) {
      return raw['data'] as List<dynamic>;
    }
    return <dynamic>[];
  }

  // --- Auth ---
  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) async {
    final res = await dio.post('/api/v1/auth/register', data: payload);
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> payload) async {
    final res = await dio.post('/api/v1/auth/login', data: payload);
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> refresh(String refreshToken) async {
    final res = await dio.post('/api/v1/auth/refresh', data: {'refreshToken': refreshToken});
    return _unwrapMap(res.data);
  }

  // --- Verification ---
  Future<Map<String, dynamic>> sendOtp({required String channel}) async {
    final res = await dio.post('/api/v1/verification/send-otp', data: {'channel': channel});
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> verifyOtp({required String channel, required String code}) async {
    final res = await dio.post(
      '/api/v1/verification/verify-otp',
      data: {'channel': channel, 'otp': code},
    );
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> getVerificationStatus() async {
    final res = await dio.get('/api/v1/verification/status');
    return _unwrapMap(res.data);
  }

  // --- Profiles & Master Data ---
  Future<Map<String, dynamic>> getMasterData() async {
    final res = await dio.get('/api/v1/master-data');
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> getMyProfile() async {
    final res = await dio.get('/api/v1/profiles/me');
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> updateMyProfile(Map<String, dynamic> payload) async {
    final res = await dio.put('/api/v1/profiles/me', data: payload);
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> uploadPhoto(Map<String, dynamic> payload) async {
    final res = await dio.post('/api/v1/profiles/me/photos', data: payload);
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> getProfileByCode(String profileCode) async {
    final res = await dio.get('/api/v1/profiles/$profileCode');
    return _unwrapMap(res.data);
  }

  // --- Matches, Search, Compatibility ---
  Future<List<dynamic>> getMatches({String tab = 'all'}) async {
    final res = await dio.get('/api/v1/matches', queryParameters: {'tab': tab});
    return _unwrapList(res.data);
  }

  Future<List<dynamic>> searchProfiles(Map<String, dynamic> filters) async {
    final res = await dio.post('/api/v1/search', data: filters);
    return _unwrapList(res.data);
  }

  Future<Map<String, dynamic>> checkCompatibility(Map<String, dynamic> payload) async {
    final res = await dio.post('/api/v1/compatibility/porutham', data: payload);
    return _unwrapMap(res.data);
  }

  // --- Interests & Contact Requests ---
  Future<Map<String, dynamic>> sendInterest(String targetProfileCode) async {
    final res = await dio.post('/api/v1/interests/$targetProfileCode');
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> updateInterest(String id, String action) async {
    final res = await dio.patch('/api/v1/interests/$id', data: {'action': action});
    return _unwrapMap(res.data);
  }

  Future<List<dynamic>> getInterests({String tab = 'received'}) async {
    final res = await dio.get('/api/v1/interests', queryParameters: {'tab': tab});
    return _unwrapList(res.data);
  }

  Future<Map<String, dynamic>> requestContact(String targetProfileCode) async {
    final res = await dio.post('/api/v1/contact-requests/$targetProfileCode');
    return _unwrapMap(res.data);
  }

  Future<Map<String, dynamic>> updateContactRequest(String id, String action) async {
    final res = await dio.patch('/api/v1/contact-requests/$id', data: {'action': action});
    return _unwrapMap(res.data);
  }

  Future<List<dynamic>> getContactRequests({String direction = 'incoming'}) async {
    final res = await dio.get('/api/v1/contact-requests', queryParameters: {'direction': direction});
    return _unwrapList(res.data);
  }

  // --- Shortlists, Visitors, Notifications, Reports ---
  Future<void> addShortlist(String targetProfileCode) =>
      dio.post('/api/v1/shortlists/$targetProfileCode');

  Future<void> removeShortlist(String targetProfileCode) =>
      dio.delete('/api/v1/shortlists/$targetProfileCode');

  Future<List<dynamic>> getProfileVisitors() async {
    final res = await dio.get('/api/v1/profile-visitors');
    return _unwrapList(res.data);
  }

  Future<List<dynamic>> getNotifications() async {
    final res = await dio.get('/api/v1/notifications');
    return _unwrapList(res.data);
  }

  Future<void> submitReport(Map<String, dynamic> payload) =>
      dio.post('/api/v1/reports', data: payload);

  // --- Chat ---
  Future<List<dynamic>> getConversations() async {
    final res = await dio.get('/api/v1/chat/conversations');
    return _unwrapList(res.data);
  }

  Future<Map<String, dynamic>> openConversation(String targetProfileCode) async {
    final res = await dio.post('/api/v1/chat/conversations/$targetProfileCode');
    return _unwrapMap(res.data);
  }

  Future<List<dynamic>> getMessages(String conversationId) async {
    final res = await dio.get('/api/v1/chat/conversations/$conversationId/messages');
    return _unwrapList(res.data);
  }

  Future<Map<String, dynamic>> sendMessage(String conversationId, String body) async {
    final res = await dio.post(
      '/api/v1/chat/conversations/$conversationId/messages',
      data: {'content': body},
    );
    return _unwrapMap(res.data);
  }

  Future<void> blockConversation(String conversationId) =>
      dio.post('/api/v1/chat/conversations/$conversationId/block');
}
