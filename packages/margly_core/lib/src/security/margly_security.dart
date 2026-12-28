import 'dart:math' as math;

import '../models/models.dart';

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
/// Default matches server rules: max 3 attempts per 15 min window;
/// 5 failed attempts trigger a 30-minute lockout.
class OtpRateLimiter {
  final int maxAttempts;
  final Duration cooldown;
  final int windowMaxAttempts;
  final Duration windowDuration;
  int _attempts = 0;
  DateTime? _lockedUntil;
  final List<DateTime> _windowHits = [];

  OtpRateLimiter({
    this.maxAttempts = 5,
    this.cooldown = const Duration(minutes: 30),
    this.windowMaxAttempts = 3,
    this.windowDuration = const Duration(minutes: 15),
  });

  /// Strict preset aligned with backend OTP policy (3/15m, 5 fails -> 30m lock).
  factory OtpRateLimiter.strict() => OtpRateLimiter(
        maxAttempts: 5,
        cooldown: const Duration(minutes: 30),
        windowMaxAttempts: 3,
        windowDuration: const Duration(minutes: 15),
      );

  bool canAttemptWindow(DateTime now) {
    if (isLocked(now)) return false;
    _windowHits.removeWhere((t) => now.difference(t) > windowDuration);
    return _windowHits.length < windowMaxAttempts;
  }

  void recordWindowHit(DateTime now) {
    _windowHits.removeWhere((t) => now.difference(t) > windowDuration);
    _windowHits.add(now);
  }

  bool isLocked(DateTime now) {
    if (_lockedUntil == null) return false;
    if (now.isAfter(_lockedUntil!)) {
      _lockedUntil = null;
      _attempts = 0;
      _windowHits.clear();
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
    recordWindowHit(now);
    if (_attempts >= maxAttempts) {
      _lockedUntil = now.add(cooldown);
      return true;
    }
    return false;
  }

  void reset() {
    _attempts = 0;
    _lockedUntil = null;
    _windowHits.clear();
  }
}

/// Anti-spam cancellation fraud shield.
/// Flags a driver after > 3 cancellations in 24 hours and enforces cooldown +
/// advance inspection fee requirement.
class CancellationFraudShield {
  final int maxCancelsIn24h;
  final Duration cooldownDuration;
  final List<DateTime> _cancellations = [];
  DateTime? _cooldownUntil;

  CancellationFraudShield({
    this.maxCancelsIn24h = 3,
    this.cooldownDuration = const Duration(minutes: 30),
  });

  int recentCount(DateTime now) {
    _cancellations.removeWhere((t) => now.difference(t) > const Duration(hours: 24));
    return _cancellations.length;
  }

  bool isFlagged(DateTime now) => recentCount(now) > maxCancelsIn24h;

  bool requiresAdvanceFee(DateTime now) => isFlagged(now);

  bool isInCooldown(DateTime now) {
    if (_cooldownUntil == null) return false;
    if (now.isAfter(_cooldownUntil!)) {
      _cooldownUntil = null;
      return false;
    }
    return true;
  }

  Duration remainingCooldown(DateTime now) {
    if (!isInCooldown(now)) return Duration.zero;
    return _cooldownUntil!.difference(now);
  }

  /// Records a cancellation; returns true if user just became flagged.
  bool recordCancellation(DateTime now) {
    _cancellations.add(now);
    if (recentCount(now) > maxCancelsIn24h) {
      _cooldownUntil = now.add(cooldownDuration);
      return true;
    }
    return false;
  }
}

/// Call-masking privacy guard: real numbers are only visible while a job is
/// actively assigned/in-progress; hidden immediately once completed/cancelled.
abstract final class CallMaskingGuard {
  static const Set<JobStatus> _activeStatuses = {
    JobStatus.accepted,
    JobStatus.arrived,
    JobStatus.quoteSubmitted,
    JobStatus.quoteApproved,
  };

  static bool shouldRevealPhone(JobStatus status) => _activeStatuses.contains(status);

  static String displayPhone(String rawPhone, JobStatus status) {
    return shouldRevealPhone(status) ? rawPhone : MarglySecurity.maskPhone(rawPhone);
  }
}

/// Smart GPS upload throttling for battery & highway bandwidth savings.
/// Emits a location update only when >= 10 seconds elapsed OR >= 50 meters moved.
class GpsThrottlePolicy {
  final Duration minInterval;
  final double minDistanceMeters;
  DateTime? _lastSentAt;
  double? _lastLat;
  double? _lastLng;

  GpsThrottlePolicy({
    this.minInterval = const Duration(seconds: 10),
    this.minDistanceMeters = 50.0,
  });

  bool shouldEmit({
    required double lat,
    required double lng,
    required DateTime now,
  }) {
    if (_lastSentAt == null || _lastLat == null || _lastLng == null) {
      _mark(lat, lng, now);
      return true;
    }
    final elapsed = now.difference(_lastSentAt!);
    final movedMeters = _haversineMeters(_lastLat!, _lastLng!, lat, lng);
    if (elapsed >= minInterval || movedMeters >= minDistanceMeters) {
      _mark(lat, lng, now);
      return true;
    }
    return false;
  }

  void _mark(double lat, double lng, DateTime now) {
    _lastLat = lat;
    _lastLng = lng;
    _lastSentAt = now;
  }

  static double _haversineMeters(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLng = (lng2 - lng1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }
}

/// Client-side upload compression & safety policy for low-2G highway networks.
abstract final class ImageCompressionSpec {
  static const int maxWidthPx = 1080;
  static const int jpegQuality = 70;
  static const int maxBytes = 200 * 1024; // < 200 KB target
  static const int hardMaxBytes = 5 * 1024 * 1024; // 5 MB server cap
  static const Set<String> allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'pdf',
    'm4a',
    'aac',
    'ogg',
  };

  static bool isAllowedUpload({
    required String fileName,
    required int byteLength,
  }) {
    final ext = fileName.split('.').last.toLowerCase();
    return allowedExtensions.contains(ext) &&
        byteLength > 0 &&
        byteLength <= hardMaxBytes;
  }

  static bool needsCompression(int byteLength) => byteLength > maxBytes;
}
