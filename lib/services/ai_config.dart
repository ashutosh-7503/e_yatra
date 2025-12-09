class AIConfig {
  // Replace with your actual Google AI API key
  static const String googleAIApiKey =
      'AIzaSyBrN-iYdyp1LGCRIMpSlTjDkELhZE8cUfs';

  // Check if API key is configured
  static bool get isConfigured => googleAIApiKey != 'YOUR_GOOGLE_AI_API_KEY';

  // Get API key
  static String get apiKey {
    if (!isConfigured) {
      throw Exception(
        'Google AI API key not configured. Please set it in ai_config.dart',
      );
    }
    return googleAIApiKey;
  }
}
