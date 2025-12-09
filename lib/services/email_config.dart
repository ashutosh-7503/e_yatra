/// Configuration class for Email Service
/// In production, use environment variables or secure storage
class EmailConfig {
  // Mailjet API Configuration
  static const String mailjetApiKey = 'c2fcd4fea732d00bbb0209edd0bbb2ba';
  static const String mailjetSecretKey = 'd902e6466d927639bc89b7485b3fc98a';

  // Default sender information
  static const String defaultSenderEmail = 'ashutoshdwivedi540@gmail.com';
  static const String defaultSenderName = 'E-Yatra';

  // Emergency contact settings
  static const String emergencySenderName = 'E-Yatra Emergency System';
  static const String safetySenderName = 'E-Yatra Safety System';

  // Email templates configuration
  static const bool useHtmlTemplates = true;
  static const int emailTimeout = 30; // seconds

  /// Get API key from environment or return default
  static String getApiKey() {
    // In production, retrieve from secure storage or environment variables
    // return Platform.environment['MAILJET_API_KEY'] ?? mailjetApiKey;
    return mailjetApiKey;
  }

  /// Get secret key from environment or return default
  static String getSecretKey() {
    // In production, retrieve from secure storage or environment variables
    // return Platform.environment['MAILJET_SECRET_KEY'] ?? mailjetSecretKey;
    return mailjetSecretKey;
  }

  /// Validate email configuration
  static bool isConfigured() {
    return getApiKey() == 'c2fcd4fea732d00bbb0209edd0bbb2ba' &&
        getSecretKey() == 'd902e6466d927639bc89b7485b3fc98a';
  }
}
