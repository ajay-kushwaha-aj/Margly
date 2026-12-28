import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Snapshot of device & location integrity checks.
class DeviceIntegrityReport {
  final bool isRootedOrJailbroken;
  final bool isMockLocationEnabled;
  final bool isDeveloperMode;

  const DeviceIntegrityReport({
    this.isRootedOrJailbroken = false,
    this.isMockLocationEnabled = false,
    this.isDeveloperMode = false,
  });

  bool get isCompromised => isRootedOrJailbroken || isMockLocationEnabled;
}

/// Anti-tampering & Fake GPS detection service backed by native platform
/// channel `in.margly.app/device_integrity`.
class MarglyDeviceIntegrityService {
  static const MethodChannel _channel =
      MethodChannel('in.margly.app/device_integrity');

  static bool get _supportsNative =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Runs lightweight root/jailbreak + mock-location checks.
  static Future<DeviceIntegrityReport> checkIntegrity() async {
    if (!_supportsNative) return const DeviceIntegrityReport();
    try {
      final raw =
          await _channel.invokeMapMethod<String, dynamic>('checkIntegrity');
      if (raw == null) return const DeviceIntegrityReport();
      return DeviceIntegrityReport(
        isRootedOrJailbroken: raw['isRooted'] == true,
        isMockLocationEnabled: raw['isMockLocation'] == true,
        isDeveloperMode: raw['isDeveloperMode'] == true,
      );
    } on MissingPluginException {
      return const DeviceIntegrityReport();
    } on PlatformException {
      return const DeviceIntegrityReport();
    }
  }

  /// Validates a GPS fix (compatible with `geolocator`'s `position.isMocked`).
  static bool isFakeGpsFix({required bool isMocked, double? speedMps}) {
    if (isMocked) return true;
    // Physically impossible highway jump filter (> 180 km/h ~ 50 m/s)
    if (speedMps != null && speedMps > 50.0) return true;
    return false;
  }
}
