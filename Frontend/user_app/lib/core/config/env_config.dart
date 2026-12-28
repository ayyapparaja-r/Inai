/// Environment configuration injected via --dart-define.
class EnvConfig {
  EnvConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://18.118.10.21:8090',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'ws://18.118.10.21:8090/ws/chat',
  );

  static const bool enableOfflineDemoFallback = bool.fromEnvironment(
    'DEMO_FALLBACK',
    defaultValue: true,
  );
}
