class Env {
  static const String tokenApiBaseUrl = String.fromEnvironment(
    'TOKEN_API_BASE_URL',
    defaultValue: '',
  );

  static const String livekitUrl = String.fromEnvironment(
    'LIVEKIT_URL',
    defaultValue: '',
  );
}
