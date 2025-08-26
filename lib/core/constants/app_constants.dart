class AppConstants {
  // App Information
  static const String appName = 'LATE';
  static const String appVersion = '1.0.0';

  // API Constants
  static const String baseUrl = 'https://api.intercitymob.com';
  static const int connectionTimeoutMs = 30000;
  static const int receiveTimeoutMs = 30000;

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String languageKey = 'language';
  static const String themeKey = 'theme';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxUsernameLength = 30;

  // Assets
  static const String imagesPath = 'assets/images/';
  static const String iconsPath = 'assets/icons/';
  static const String animationsPath = 'assets/animations/';
}
