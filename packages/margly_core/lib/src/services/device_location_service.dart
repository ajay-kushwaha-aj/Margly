import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class MarglyLocationResult {
  final double lat;
  final double lng;
  final String? address;
  final String? error;

  const MarglyLocationResult({
    required this.lat,
    required this.lng,
    this.address,
    this.error,
  });

  bool get hasCoords => error == null && lat != 0 && lng != 0;

  String get formattedCoords =>
      '${lat.toStringAsFixed(4)}°${lat >= 0 ? 'N' : 'S'}, ${lng.toStringAsFixed(4)}°${lng >= 0 ? 'E' : 'W'}';
}

/// Fetches real device GPS coordinates + reverse-geocoded street/highway label
/// using `geolocator` and `geocoding`.
abstract final class MarglyDeviceLocation {
  static Future<MarglyLocationResult> fetchCurrentLocation({
    bool isHi = true,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return MarglyLocationResult(
          lat: 0,
          lng: 0,
          error: isHi
              ? 'कृपया फ़ोन की GPS / Location सर्विस चालू करें।'
              : 'Please turn ON your phone GPS / Location service.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return MarglyLocationResult(
            lat: 0,
            lng: 0,
            error: isHi
                ? 'लाइव लोकेशन पाने के लिए लोकेशन अनुमति दें।'
                : 'Location permission denied. Please allow it to fetch GPS.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return MarglyLocationResult(
          lat: 0,
          lng: 0,
          error: isHi
              ? 'लोकेशन अनुमति स्थायी रूप से बंद है। फ़ोन Settings से चालू करें।'
              : 'Location permission permanently denied. Enable it in Settings.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );

      String? label;
      try {
        final placemarks = await Geocoding().placemarkFromCoordinates(
          pos.latitude,
          pos.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final parts = <String>[
            if ((p.street ?? '').trim().isNotEmpty) p.street!.trim(),
            if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
            if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
            if ((p.administrativeArea ?? '').trim().isNotEmpty)
              p.administrativeArea!.trim(),
          ];
          if (parts.isNotEmpty) {
            label = parts.take(3).join(', ');
          }
        }
      } catch (_) {
        // Reverse-geocoding can fail offline; coordinates are still valid.
      }

      return MarglyLocationResult(
        lat: pos.latitude,
        lng: pos.longitude,
        address: label,
      );
    } on MissingPluginException {
      return const MarglyLocationResult(
        lat: 0,
        lng: 0,
        error: 'GPS plugin unavailable in this environment.',
      );
    } catch (e) {
      return MarglyLocationResult(
        lat: 0,
        lng: 0,
        error: isHi
            ? 'GPS लोकेशन नहीं मिल सकी: $e'
            : 'Could not fetch GPS location: $e',
      );
    }
  }
}
