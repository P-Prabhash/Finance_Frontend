import 'environment.dart';

class AppConfig {
  static const String appName = 'Finance Tracker';
  static const String appTagline = 'Track • Plan • Save';
  static const String appVersion = '1.0.0';

  static String get apiBaseUrl => Environment.baseUrl;
  static String get socketBaseUrl => Environment.socketUrl;

  static const int connectTimeoutMs = 60000;
  static const int sendTimeoutMs = 30000;
  static const int receiveTimeoutMs = 90000;
}
