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

  /// Matnni almashish buferiga nusxalash.
  static Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
