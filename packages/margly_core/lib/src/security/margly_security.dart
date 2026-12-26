/// Mobile security, validation, PII masking, log redaction, and OTP rate limiting.
abstract final class MarglySecurity {
  static final RegExp _indianPhone = RegExp(r'^(?:\+91|91|0)?([6-9]\d{9})$');
  static final RegExp _truckReg = RegExp(r'^[A-Z]{2}\d{1,2}[A-Z]{0,3}\d{4}$');
  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  /// Returns normalized `+91XXXXXXXXXX` or `null` if invalid.
  static String? normalizeIndianPhone(String raw) {
    final clean = raw.replaceAll(RegExp(r'[\s-]'), '');
    final m = _indianPhone.firstMatch(clean);
    return m == null ? null : '+91${m.group(1)}';
  }

  static bool isValidOtp(String otp, {int length = 4}) {
    final trimmed = otp.trim();
    return trimmed.length == length && _digitsOnly.hasMatch(trimmed);
  }

  static bool isValidTruckRegistration(String raw) {
    return _truckReg.hasMatch(raw.replaceAll(RegExp(r'[\s-]'), '').toUpperCase());
  }

  /// Strips control chars and bounds free-text length to prevent injection / bloat.
  static String sanitizeText(String raw, {int maxLength = 200}) {
    final stripped = raw.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').trim();
    return stripped.length > maxLength ? stripped.substring(0, maxLength) : stripped;
  }

  static String maskPhone(String phone) {
    final clean = phone.replaceAll(' ', '');
    if (clean.length < 6) return '******';
    return '${clean.substring(0, 3)}****${clean.substring(clean.length - 4)}';
  }

  static String maskAadhaar(String aadhaar) {
    final digits = aadhaar.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return 'XXXX-XXXX-XXXX';
    return 'XXXX-XXXX-${digits.substring(digits.length - 4)}';
  }

  /// Redacts sensitive tokens, Aadhaar numbers, phone numbers, and OTPs before logging/Sentry.
  static String redactForLogs(String message) {
    return message
        .replaceAll(RegExp(r'Bearer\s+[A-Za-z0-9._-]+', caseSensitive: false), 'Bearer [REDACTED]')
        .replaceAll(RegExp(r'\+91\d{10}'), '+91**********')
        .replaceAll(RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}\b'), 'XXXX-XXXX-XXXX')
        .replaceAll(RegExp(r'(otp[=:\s]+)\d{4,6}', caseSensitive: false), r'$1[REDACTED]');
  }
}

/// Client-side brute-force protection for OTP verification & resend requests.
class OtpRateLimiter {
  final int maxAttempts;
  final Duration cooldown;
  int _attempts = 0;
  DateTime? _lockedUntil;

  OtpRateLimiter({
    this.maxAttempts = 5,
    this.cooldown = const Duration(minutes: 5),
  });

  bool isLocked(DateTime now) {
    if (_lockedUntil == null) return false;
    if (now.isAfter(_lockedUntil!)) {
      _lockedUntil = null;
      _attempts = 0;
      return false;
    }
    return true;
  }

  Duration remainingLock(DateTime now) {
    if (!isLocked(now)) return Duration.zero;
    return _lockedUntil!.difference(now);
  }

  /// Records a failed attempt; returns true if the limiter has just locked out.
  bool recordFailure(DateTime now) {
    _attempts += 1;
    if (_attempts >= maxAttempts) {
      _lockedUntil = now.add(cooldown);
      return true;
    }
    return false;
  }

  void reset() {
    _attempts = 0;
    _lockedUntil = null;
  }
}
