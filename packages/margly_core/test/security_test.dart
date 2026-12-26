import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  group('MarglySecurity validators & masking', () {
    test('normalizes valid Indian phones and rejects invalid ones', () {
      expect(MarglySecurity.normalizeIndianPhone('98765 43210'), '+919876543210');
      expect(MarglySecurity.normalizeIndianPhone('+919876543210'), '+919876543210');
      expect(MarglySecurity.normalizeIndianPhone('1234567890'), isNull);
    });

    test('validates truck registration format', () {
      expect(MarglySecurity.isValidTruckRegistration('HR55AB1234'), true);
      expect(MarglySecurity.isValidTruckRegistration('rj14 gc 8890'), true);
      expect(MarglySecurity.isValidTruckRegistration('INVALID'), false);
    });

    test('masks Aadhaar and redacts bearer tokens, phones & OTPs from logs', () {
      expect(MarglySecurity.maskAadhaar('123456784821'), 'XXXX-XXXX-4821');
      final cleaned = MarglySecurity.redactForLogs(
        'Authorization: Bearer eyJhbGci.secret.sig phone=+919876543210 otp=4821 aadhaar=1234 5678 9012',
      );
      expect(cleaned.contains('eyJhbGci'), false);
      expect(cleaned.contains('9876543210'), false);
      expect(cleaned.contains('4821'), false);
      expect(cleaned.contains('1234 5678 9012'), false);
    });

    test('sanitizes control characters and caps maxLength', () {
      expect(MarglySecurity.sanitizeText('NH-48\nKM\x00122', maxLength: 20), 'NH-48 KM 122');
      expect(MarglySecurity.sanitizeText('a' * 50, maxLength: 10).length, 10);
    });
  });

  group('OtpRateLimiter', () {
    test('locks out after maxAttempts and unlocks after cooldown', () {
      final limiter = OtpRateLimiter(maxAttempts: 3, cooldown: const Duration(minutes: 5));
      final t0 = DateTime.utc(2026, 12, 27, 10, 0);

      expect(limiter.recordFailure(t0), false);
      expect(limiter.recordFailure(t0), false);
      expect(limiter.recordFailure(t0), true);
      expect(limiter.isLocked(t0.add(const Duration(minutes: 2))), true);
      expect(limiter.isLocked(t0.add(const Duration(minutes: 6))), false);
    });
  });
}
