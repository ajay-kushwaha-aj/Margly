/// Environment & runtime feature flags passed via `--dart-define` or `.env`.
/// Defaults to safe Mock Mode (NH-48 pilot dataset) when live keys are omitted.
class MarglyEnvConfig {
  final bool useMockData;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String googleMapsApiKey;
  final String razorpayKeyId;
  final String sentryDsn;

  const MarglyEnvConfig({
    this.useMockData = true,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
    this.googleMapsApiKey = '',
    this.razorpayKeyId = '',
    this.sentryDsn = '',
  });

  factory MarglyEnvConfig.fromDartDefine() {
    const url = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
    const pubKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY', defaultValue: '');
    const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
    final effectiveKey = pubKey.isNotEmpty ? pubKey : anonKey;
    const mockFlag = bool.fromEnvironment('USE_MOCK_DATA', defaultValue: true);
    return MarglyEnvConfig(
      useMockData: mockFlag || url.isEmpty || effectiveKey.isEmpty,
      supabaseUrl: url,
      supabaseAnonKey: effectiveKey,
      googleMapsApiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: ''),
      razorpayKeyId: const String.fromEnvironment('RAZORPAY_KEY_ID', defaultValue: ''),
      sentryDsn: const String.fromEnvironment('SENTRY_DSN', defaultValue: ''),
    );
  }

  bool get hasLiveSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  bool get hasGoogleMaps => googleMapsApiKey.isNotEmpty;
  bool get hasRazorpay => razorpayKeyId.isNotEmpty;
  bool get hasSentry => sentryDsn.isNotEmpty;
}
