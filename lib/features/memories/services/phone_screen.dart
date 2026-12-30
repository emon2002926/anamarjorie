import 'package:flutter/services.dart';

/// A phone that locks itself stops recording and sending, and that can take
/// minutes. Answered by MainActivity.kt / AppDelegate.swift.
abstract final class PhoneScreen {
  static const _phone = MethodChannel('anamarjorie/screen');

  static Future<void> keepOn(bool on) async {
    try {
      await _phone.invokeMethod<void>('keepOn', on);
    } catch (_) {
      // Everything works without it.
    }
  }
}
