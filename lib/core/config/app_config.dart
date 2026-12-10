class AppConfig {
  AppConfig._();
  static const String appName = 'AFCON PAMOJA 2027';
  static const String appVersion = '0.1.0';

  // Web/Chrome + Windows: localhost. Android emulator: 10.0.2.2
  static const String apiBaseUrl = 'https://afcon-pamoja-backend.onrender.com/api/v1';

  static const int apiTimeoutSeconds = 30;

  static const Map<String, String> languageNames = {
    'sw': 'Kiswahili',
    'en': 'English',
  };

  static const Map<String, Map<String, String>> countries = {
    'TZ': {'name': 'Tanzania', 'flag': '🇹🇿', 'currency': 'TZS'},
    'KE': {'name': 'Kenya', 'flag': '🇰🇪', 'currency': 'KES'},
    'UG': {'name': 'Uganda', 'flag': '🇺🇬', 'currency': 'UGX'},
  };
}
