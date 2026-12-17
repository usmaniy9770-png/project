import 'package:shared_preferences/shared_preferences.dart';

/// Ilova bo'ylab bitta SharedPreferences nusxasi.
abstract final class AppPrefs {
  static SharedPreferences? _p;

  static Future<SharedPreferences> get instance async =>
      _p ??= await SharedPreferences.getInstance();
}
