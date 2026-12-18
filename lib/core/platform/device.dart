import 'package:flutter/services.dart';

/// Qurilmaning kichik imkoniyatlari (MainActivity.kt bilan juft).
/// Platforma qo'llamasa — jim turadi, ilova ishlashda davom etadi.
abstract final class Device {
  static const _channel = MethodChannel('uz.hidayat/device');

  /// O'qish paytida ekran o'chib qolmasligi.
  static Future<void> keepAwake(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepAwake', on);
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }

  /// Tizim "Ulashish" oynasi. Ochilmasa `false` (chaqiruvchi nusxalashni taklif qiladi).
  static Future<bool> share(String text) async {
    try {
      await _channel.invokeMethod<void>('share', text);
      return true;
    } on PlatformException catch (_) {
      return false;
    } on MissingPluginException catch (_) {
      return false;
    }
  }

  /// Magnit og'ishi: magnit shimol haqiqiy shimoldan necha gradus o'ngda.
  /// Hisoblab bo'lmasa `null`.
  static Future<double?> declination(double lat, double lon) async {
    try {
      return await _channel.invokeMethod<double>('declination', {
        'lat': lat,
        'lon': lon,
        'time': DateTime.now().millisecondsSinceEpoch,
      });
    } on PlatformException catch (_) {
      return null;
    } on MissingPluginException catch (_) {
      return null;
    }
  }

  /// Magnitometr aniqligi: 0 ishonchsiz, 1 past, 2 o'rta, 3 yuqori.
  static Stream<int> get magnetAccuracy =>
      const EventChannel('uz.hidayat/magnet_accuracy')
          .receiveBroadcastStream()
          .map((v) => v as int);

  /// Matnni almashish buferiga nusxalash.
  static Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
