import 'package:url_launcher/url_launcher.dart';

abstract final class ExternalLauncher {
  static Future<bool> callPhone(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: clean);
    return launchUrl(uri);
  }

  static Future<bool> callNhaiHelpline() => callPhone('1033');

  static Future<bool> openWhatsApp({
    required String phone,
    required String message,
  }) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final normalized = digits.length == 10 ? '91$digits' : digits;
    final uri = Uri.parse(
      'https://wa.me/$normalized?text=${Uri.encodeComponent(message)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Launches free Google Maps turn-by-turn navigation (zero Navigation SDK cost!).
  static Future<bool> openGoogleMapsDirections({
    required double destLat,
    required double destLng,
  }) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$destLat,$destLng&travelmode=driving',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static String googleMapsLocationLink(double lat, double lng) {
    return 'https://maps.google.com/?q=$lat,$lng';
  }
}
