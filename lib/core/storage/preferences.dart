import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const _kLang = 'language';
  static const _kCountry = 'country';
  static const _kOnboarded = 'onboarded';

  static Future<void> setLanguage(String v) async =>
      (await SharedPreferences.getInstance()).setString(_kLang, v);
  static Future<String?> getLanguage() async =>
      (await SharedPreferences.getInstance()).getString(_kLang);

  static Future<void> setCountry(String v) async =>
      (await SharedPreferences.getInstance()).setString(_kCountry, v);
  static Future<String?> getCountry() async =>
      (await SharedPreferences.getInstance()).getString(_kCountry);

  static Future<void> setOnboarded(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kOnboarded, v);
  static Future<bool> isOnboarded() async =>
      (await SharedPreferences.getInstance()).getBool(_kOnboarded) ?? false;
}
