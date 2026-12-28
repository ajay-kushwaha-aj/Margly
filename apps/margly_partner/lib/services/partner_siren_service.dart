import 'package:flutter/services.dart';

/// Native Android alarm-stream SOS siren + vibration controller.
/// Uses `MethodChannel('in.margly.partner/siren')` playing `res/raw/margly_sos_siren.wav`
/// with `USAGE_ALARM` so incoming highway SOS alerts ring loudly even over low media volume.
/// Safely no-ops on Web, desktop, and widget tests where the Android channel is absent.
abstract final class PartnerSirenService {
  static const MethodChannel _channel = MethodChannel('in.margly.partner/siren');

  static Future<void> start() async {
    try {
      await _channel.invokeMethod<bool>('startSiren');
    } on MissingPluginException {
      // No-op on non-Android platforms & widget tests
    } on PlatformException {
      // Ignore safely if device blocks audio focus
    }
  }

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<bool>('stopSiren');
    } on MissingPluginException {
      // No-op on non-Android platforms & widget tests
    } on PlatformException {
      // Ignore safely
    }
  }
}
