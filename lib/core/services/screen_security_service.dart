import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Manages per-screen screenshot and screen-recording protection.
///
/// Uses a native MethodChannel to toggle Android `FLAG_SECURE`.
/// Reference-counted so nested protected routes don't unlock prematurely.
class ScreenSecurityService {
  ScreenSecurityService._();

  static const MethodChannel _channel = MethodChannel(
    'com.learning.mayiliragu/screen_security',
  );

  static int _activeLocks = 0;

  static Future<void> enable() async {
    if (kIsWeb || !Platform.isAndroid) return;
    _activeLocks++;
    if (_activeLocks == 1) {
      await _setSecure(true);
    }
  }

  static Future<void> disable() async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (_activeLocks == 0) return;
    _activeLocks--;
    if (_activeLocks == 0) {
      await _setSecure(false);
    }
  }

  static Future<void> _setSecure(bool enabled) async {
    try {
      await _channel.invokeMethod<bool>('setSecure', {'enabled': enabled});
    } catch (e) {
      debugPrint('[ScreenSecurityService] Failed to set secure=$enabled: $e');
    }
  }
}
