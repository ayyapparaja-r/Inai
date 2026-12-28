import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../admin_api_client.dart';
import '../models/admin_models.dart';

/// Optional initial session override (useful for isolated widget tests).
final initialAdminSessionProvider = Provider<AdminSession?>((ref) => null);

final adminApiClientProvider = Provider<AdminApiClient>((ref) {
  final client = AdminApiClient();
  final initial = ref.read(initialAdminSessionProvider);
  if (initial != null) {
    client.setSession(initial);
  }
  return client;
});

class AdminAuthState {
  const AdminAuthState({
    this.session,
    this.isLoading = false,
    this.error,
  });

  final AdminSession? session;
  final bool isLoading;
  final String? error;

  bool get isAuthenticated => session != null;

  AdminAuthState copyWith({
    AdminSession? session,
    bool clearSession = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AdminAuthState(
      session: clearSession ? null : (session ?? this.session),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AdminAuthNotifier extends StateNotifier<AdminAuthState> {
  AdminAuthNotifier(this._api, AdminSession? initial)
      : super(AdminAuthState(session: initial));

  final AdminApiClient _api;

  Future<bool> login({
    required String email,
    required String password,
    bool preferMock = false,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final session = await _api.login(
        email: email,
        password: password,
        preferMock: preferMock,
      );
      state = AdminAuthState(session: session);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  void logout() {
    _api.setSession(null);
    state = const AdminAuthState();
  }
}

final adminAuthProvider =
    StateNotifierProvider<AdminAuthNotifier, AdminAuthState>((ref) {
  final api = ref.watch(adminApiClientProvider);
  final initial = ref.watch(initialAdminSessionProvider);
  return AdminAuthNotifier(api, initial);
});

/// Dashboard metrics with refresh & preview Twilio indicator toggle.
class DashboardMetricsNotifier
    extends StateNotifier<AsyncValue<DashboardMetrics>> {
  DashboardMetricsNotifier(this._api) : super(const AsyncValue.loading()) {
    refresh();
  }

  final AdminApiClient _api;

  Future<void> refresh() async {
    try {
      final data = await _api.fetchDashboardMetrics();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void toggleTwilioPreview(bool enabled) {
    final current = state.valueOrNull;
    if (current == null) return;
    _api.mockStore.metrics = current.copyWith(
      twilioEnabled: enabled,
      devOtpExposed: !enabled && current.activeProfile == 'DEV',
    );
    state = AsyncValue.data(_api.mockStore.metrics);
  }
}

final dashboardMetricsProvider = StateNotifierProvider<DashboardMetricsNotifier,
    AsyncValue<DashboardMetrics>>((ref) {
  final api = ref.watch(adminApiClientProvider);
  // Re-fetch whenever auth session changes
  ref.watch(adminAuthProvider.select((s) => s.session?.token));
  return DashboardMetricsNotifier(api);
});

/// User directory filters & data
class UserDirectoryFilter {
  const UserDirectoryFilter({
    this.search = '',
    this.religion = 'ALL',
    this.status = 'ALL',
  });

  final String search;
  final String religion;
  final String status;

  UserDirectoryFilter copyWith({
    String? search,
    String? religion,
    String? status,
  }) {
    return UserDirectoryFilter(
      search: search ?? this.search,
      religion: religion ?? this.religion,
      status: status ?? this.status,
    );
  }
}

final userFilterProvider =
    StateProvider<UserDirectoryFilter>((ref) => const UserDirectoryFilter());

final usersListProvider = FutureProvider<List<AdminUserItem>>((ref) async {
  final api = ref.watch(adminApiClientProvider);
  final filter = ref.watch(userFilterProvider);
  ref.watch(adminAuthProvider.select((s) => s.session?.token));
  return api.fetchUsers(
    search: filter.search,
    religion: filter.religion,
    status: filter.status,
  );
});

/// Photo moderation queue
final photoModerationListProvider =
    FutureProvider<List<PhotoModerationItem>>((ref) async {
  final api = ref.watch(adminApiClientProvider);
  ref.watch(adminAuthProvider.select((s) => s.session?.token));
  return api.fetchModerationPhotos();
});

/// Abuse reports queue
final abuseReportsListProvider =
    FutureProvider<List<AbuseReportItem>>((ref) async {
  final api = ref.watch(adminApiClientProvider);
  ref.watch(adminAuthProvider.select((s) => s.session?.token));
  return api.fetchAbuseReports();
});

/// Master data & dynamically registered ISO-639-1 locales
final masterDataCategoryProvider = StateProvider<String>((ref) => 'ALL');

final availableLocalesProvider = StateProvider<List<String>>(
  (ref) => const ['en', 'ta', 'te', 'ml', 'kn', 'hi'],
);

final masterDataListProvider =
    FutureProvider<List<MasterDataEntry>>((ref) async {
  final api = ref.watch(adminApiClientProvider);
  ref.watch(adminAuthProvider.select((s) => s.session?.token));
  return api.fetchMasterData();
});

/// Audit logs
final auditLogsListProvider = FutureProvider<List<AuditLogEntry>>((ref) async {
  final api = ref.watch(adminApiClientProvider);
  ref.watch(adminAuthProvider.select((s) => s.session?.token));
  return api.fetchAuditLogs();
});
