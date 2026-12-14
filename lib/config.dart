/// All keys are passed at build time with --dart-define.
/// Nothing secret is ever written into the repository.
///
///   flutter run \
///     --dart-define=AI_API_KEY=your_key \
///     --dart-define=AI_MODEL=the-model-name-from-your-provider-dashboard \
///     --dart-define=RAZORPAY_KEY_ID=rzp_test_xxxxxxxx
///
/// Leave AI_API_KEY empty to run the app fully offline: the roadmap and the
/// mentor then use the built-in local generator in services/local_fallback.dart.
class AppConfig {
  static const String aiBaseUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'https://api.sarvam.ai/v1/chat/completions',
  );
  static const String aiApiKey = String.fromEnvironment('AI_API_KEY');
  static const String aiModel = String.fromEnvironment('AI_MODEL');

  static const String razorpayKeyId = String.fromEnvironment('RAZORPAY_KEY_ID');

  static bool get aiEnabled => aiApiKey.isNotEmpty && aiModel.isNotEmpty;
  static bool get paymentsEnabled => razorpayKeyId.isNotEmpty;

  static const String proPriceLabel = '₹199 / month';
}
